import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/vela_supabase.dart';
import '../journal/data/journal_repository.dart';
import '../journal/data/morning_reminder_service.dart';
import '../onboarding/data/profile_repository.dart';
import '../tarot/data/tarot_repository.dart';

final accountServiceProvider = Provider(
  (ref) => AccountService(
    ref.watch(sharedPreferencesProvider),
    ref.watch(journalDirectoryProvider),
    ref.watch(velaSupabaseProvider),
  ),
);

class AccountService {
  AccountService(this.prefs, this.directory, [this.client]);
  final SharedPreferences prefs;
  final Directory directory;
  final SupabaseClient? client;
  static const pendingCleanup = 'account.pendingLocalCleanup';

  Directory get _exports =>
      Directory.fromUri(directory.uri.resolve('vela-exports/'));

  Future<({File file, bool cloudIncluded})> exportData() async {
    final owner = client?.auth.currentUser!.id;
    final localTarot = TarotRepository(directory, client);
    var profile = ProfileRepository(prefs, client).load()?.toDatabaseRow();
    final rows = <String, List<Map<String, dynamic>>>{
      'journal_entries': JournalRepository(
        directory,
        client,
      ).loadAll().map((e) => e.toDatabaseRow(owner)).toList(),
      'tarot_readings': localTarot.cachedReadings(),
      'tomorrow_actions': localTarot.cachedActions(),
      'followup_threads': [],
      'followup_messages': [],
      'weekly_reports': [],
    };
    var cloudIncluded = false;
    if (owner != null) {
      try {
        final remoteProfile = await client!
            .from('user_profiles')
            .select()
            .eq('user_id', owner)
            .maybeSingle();
        for (final table in rows.keys.toList()) {
          final merged = {
            for (final row in rows[table]!) row['id'] as String: row,
          };
          for (var offset = 0; ; offset += 500) {
            final page = await client!
                .from(table)
                .select()
                .eq('user_id', owner)
                .order('id')
                .range(offset, offset + 499);
            for (final row in page) {
              merged[row['id'] as String] = row;
            }
            if (page.length < 500) break;
          }
          rows[table] = merged.values.toList();
        }
        if (remoteProfile != null) {
          profile = remoteProfile.cast<String, Object>();
        }
        cloudIncluded = true;
      } on SocketException {
        cloudIncluded = false;
      } on TimeoutException {
        cloudIncluded = false;
      }
    }
    final data = {
      'version': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'cloud_included': cloudIncluded,
      'profile': profile,
      ...rows,
    };
    await _exports.create(recursive: true);
    final staging = await _exports.createTemp('share-');
    final file = File.fromUri(staging.uri.resolve('vela-data.json'));
    try {
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
        flush: true,
      );
      return (file: file, cloudIncluded: cloudIncluded);
    } catch (_) {
      await staging.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> deleteAccount() async {
    final cloud = client;
    if (cloud != null && prefs.getBool(pendingCleanup) != true) {
      final result = await cloud.functions.invoke(
        'delete-account',
        body: {'confirm': true},
      );
      if (result.status != 200 ||
          result.data is! Map ||
          result.data['deleted'] != true) {
        throw StateError('Account deletion was not confirmed');
      }
      if (!await prefs.setBool(pendingCleanup, true)) {
        throw StateError('Could not persist deletion confirmation');
      }
    }
    if (cloud?.auth.currentSession != null) {
      await cloud!.auth.signOut(scope: SignOutScope.local);
    }
    await MorningReminderService(prefs).cancelForDeletion();
    final cacheName = RegExp(
      r'^(journal_entries|tarot_readings|tomorrow_actions|weekly_reports|followup_threads|followup_messages)(\.[0-9a-fA-F-]+)?\.json(\.tmp)?$',
    );
    for (final file in directory.listSync()) {
      if (file is File && cacheName.hasMatch(file.uri.pathSegments.last)) {
        await file.delete();
      }
    }
    if (await _exports.exists()) await _exports.delete(recursive: true);
    if (!await prefs.clear()) {
      throw StateError('Could not clear local preferences');
    }
  }
}
