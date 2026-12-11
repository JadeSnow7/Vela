import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/features/account/account_service.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/onboarding/domain/user_profile.dart';
import 'package:vela/features/tarot/data/tarot_repository.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../test/onboarding_test_support.dart';
import '../test/features/journal/journal_test.dart' show tap;
import 'live_http.dart';
import 'tarot_reading_test.dart' show waitFor;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useLiveHttp();
  testWidgets(
    'export merges cloud records, then confirmed deletion removes the signed-in account',
    (t) async {
      final dir = isolatedDirectory();
      late SupabaseClient client, admin;
      final prefs = (await t.runAsync(() => openPreferences(dir)))!;
      late String owner;
      bool deleted = false;
      await t.runAsync(() async {
        final result = await Process.run('supabase', [
          'status',
          '-o',
          'json',
        ], workingDirectory: '..');
        expect(result.exitCode, 0);
        final cfg = jsonDecode(result.stdout);
        final url = cfg['API_URL'] as String;
        expect(Uri.parse(url).host, isIn(['localhost', '127.0.0.1', '::1']));
        client = SupabaseClient(url, cfg['ANON_KEY']);
        admin = SupabaseClient(url, cfg['SERVICE_ROLE_KEY']);
        owner = (await client.auth.signInAnonymously()).user!.id;
        await ProfileRepository(prefs, client).save(beijingProfile());
        await TarotRepository(dir, client).addAction('Inspect the export');
        await client
            .from('tomorrow_actions')
            .update({'text': 'Cloud edit'})
            .eq('user_id', owner);
        await client.from('journal_entries').insert({
          'id': newJournalId(),
          'user_id': owner,
          'local_date_key': '2026-12-08',
          'content': 'Written on another device',
        });
        final freshDirectory = isolatedDirectory();
        final freshPreferences = await openPreferences(freshDirectory);
        final freshProfile = ProfileRepository(freshPreferences, client);
        final freshJournal = JournalRepository(freshDirectory, client);
        expect(freshProfile.load(), isNull);
        expect(freshJournal.loadAll(), isEmpty);
        await freshProfile.syncFromCloud();
        await freshJournal.syncFromCloud();
        expect(freshProfile.load()!.toJson(), beijingProfile().toJson());
        expect(
          freshJournal.loadAll().single.content,
          'Written on another device',
        );
        final signedOut = SupabaseClient(url, cfg['ANON_KEY']);
        try {
          await expectLater(
            AccountService(prefs, dir, signedOut).deleteAccount(),
            throwsA(
              isA<FunctionException>().having((e) => e.status, 'status', 401),
            ),
          );
        } finally {
          await signedOut.dispose();
        }
        expect(ProfileRepository(prefs, client).load(), isNotNull);
        expect(
          TarotRepository(dir, client).cachedActions().single['text'],
          'Inspect the export',
        );
        final journal = await client
            .from('journal_entries')
            .select('id')
            .single();
        final thread = await admin
            .from('followup_threads')
            .insert({
              'user_id': owner,
              'target_type': 'journal',
              'target_id': journal['id'],
              'grant_source': 'free_journal',
            })
            .select('id')
            .single();
        await admin.from('followup_messages').insert({
          'user_id': owner,
          'thread_id': thread['id'],
          'role': 'user',
          'turn_number': 1,
          'content': 'Which records did I save?',
        });
        await admin.from('weekly_reports').insert({
          'user_id': owner,
          'week_start_date': '2026-12-02',
          'week_end_date': '2026-12-08',
          'summary': 'Reviewed my entries',
          'next_week_action': 'Save an export',
        });
        await freshProfile.save(
          UserProfile.fromJson({
            ...freshProfile.load()!.toJson(),
            'birthHour': null,
            'birthMinute': null,
          }),
        );
        final export = await AccountService(prefs, dir, client).exportData();
        final data = jsonDecode(await export.file.readAsString());
        expect(data['cloud_included'], true);
        expect(data['profile'], containsPair('birth_hour', null));
        expect(data['profile'], containsPair('birth_minute', null));
        expect(data['weekly_reports'].single['summary'], 'Reviewed my entries');
        expect(data['followup_threads'].single['id'], thread['id']);
        expect(data['followup_messages'].single['thread_id'], thread['id']);
        expect(data['tomorrow_actions'].single['text'], 'Cloud edit');
        expect(
          data['journal_entries'].single['content'],
          'Written on another device',
        );
      });
      addTearDown(() async {
        try {
          if (!deleted &&
              (await admin.auth.admin.listUsers()).any((u) => u.id == owner)) {
            await admin.auth.admin.deleteUser(owner);
          }
        } finally {
          await client.dispose();
          await admin.dispose();
        }
      });
      final l = lookupAppLocalizations(const Locale('en'));
      await pumpVela(t, prefs, journalDirectory: dir, client: client);
      await tap(t, find.byTooltip(l.openProfile));
      await tap(t, find.text(l.deleteAccount));
      expect(find.text(l.deleteConfirmBody), findsOneWidget);
      expect(client.auth.currentUser!.id, owner);
      await t.tap(find.text(l.deletePermanently));
      await waitFor(
        t,
        () =>
            find.text(l.birthHeading).evaluate().isNotEmpty ||
            find.text(l.accountDeleteFailed).evaluate().isNotEmpty,
      );
      expect(find.text(l.birthHeading), findsOneWidget);
      expect(client.auth.currentSession, isNull);
      expect(prefs.getKeys(), isEmpty);
      await t.runAsync(() async {
        await expectLater(
          admin.auth.admin.getUserById(owner),
          throwsA(
            isA<AuthException>().having((e) => e.statusCode, 'status', '404'),
          ),
        );
        deleted = true;
        expect(
          await admin.from('user_profiles').select().eq('user_id', owner),
          isEmpty,
        );
        expect(
          await admin.from('tomorrow_actions').select().eq('user_id', owner),
          isEmpty,
        );
      });
      expect(t.takeException(), isNull);
    },
  );
}
