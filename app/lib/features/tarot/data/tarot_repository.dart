import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/analytics/vela_analytics.dart';
import '../../../core/supabase/vela_supabase.dart';
import '../../journal/data/journal_repository.dart';
import '../../onboarding/domain/user_profile.dart';
import '../../bazi/bazi.dart';
import '../domain/tarot_reading.dart';

final tarotRepositoryProvider = Provider(
  (ref) => TarotRepository(
    ref.watch(journalDirectoryProvider),
    ref.watch(velaSupabaseProvider),
    ref.watch(velaAnalyticsProvider),
  ),
);
final tarotHistoryProvider = FutureProvider(
  (ref) => ref.watch(tarotRepositoryProvider).history(),
);
final tarotActionsProvider = FutureProvider(
  (ref) => ref.watch(tarotRepositoryProvider).actions(),
);
final entitlementsProvider = FutureProvider(
  (ref) => ref.watch(tarotRepositoryProvider).entitlements(),
);

class TarotRepository {
  TarotRepository(this.directory, [this.client, this.analytics])
    : owner = client?.auth.currentUser!.id;
  final Directory directory;
  final VelaAnalytics? analytics;
  final SupabaseClient? client;
  final String? owner;
  File _file(String table) => File.fromUri(
    directory.uri.resolve(owner == null ? '$table.json' : '$table.$owner.json'),
  );
  Future<void> _pending = Future.value();
  Future<T> _serial<T>(Future<T> Function() run) async {
    final previous = _pending;
    final release = Completer<void>();
    _pending = release.future;
    try {
      await previous;
      return await run();
    } finally {
      release.complete();
    }
  }

  List<Map<String, dynamic>> _read(String table) {
    try {
      return (jsonDecode(_file(table).readAsStringSync()) as List)
          .cast<Map<String, dynamic>>();
    } on PathNotFoundException {
      return [];
    }
  }

  List<Map<String, dynamic>> cachedReadings() => _read('tarot_readings');
  List<Map<String, dynamic>> cachedActions() => _read('tomorrow_actions');

  void _write(String table, List<Map<String, dynamic>> rows) {
    final dest = _file(table);
    final temp = File('${dest.path}.tmp')
      ..writeAsStringSync(jsonEncode(rows), flush: true);
    temp.renameSync(dest.path);
  }

  void _merge(String table, Map<String, dynamic> row) {
    final rows = _read(table).where((r) => r['id'] != row['id']).toList()
      ..add(row);
    _write(table, rows);
  }

  Future<List<Map<String, dynamic>>> _load(String table) => _serial(() async {
    final cloud = client;
    if (cloud == null) return _read(table);
    final rows = <Map<String, dynamic>>[];
    // PostgREST caps page size. Never replace a complete cache with only its first page.
    for (var offset = 0; ; offset += 500) {
      final page = await cloud
          .from(table)
          .select()
          .eq('user_id', owner!)
          .order('id')
          .range(offset, offset + 499);
      rows.addAll(page);
      if (page.length < 500) break;
    }
    _write(table, rows);
    return rows;
  });
  Future<List<TarotReading>> history() async =>
      (await _load('tarot_readings')).map(TarotReading.fromJson).toList()
        ..sort((a, b) => b.created.compareTo(a.created));
  Future<List<TomorrowAction>> actions() async =>
      (await _load('tomorrow_actions')).map(TomorrowAction.fromJson).toList()
        ..sort((a, b) => b.created.compareTo(a.created));
  Future<void> saveDraw(TarotReading draw) => _serial(() async {
    final cloud = client;
    if (cloud != null) {
      await cloud.from('tarot_readings').upsert({
        ...draw.draft(),
        'user_id': owner,
      }, ignoreDuplicates: true);
    }
    _merge('tarot_readings', draw.toJson());
    unawaited(analytics?.tarotDrawn(draw.cards.length == 3));
  });
  Future<void> importLocalCache() async {
    final local = TarotRepository(directory);
    for (final row in local._read('tarot_readings')) {
      await client!.from('tarot_readings').upsert({
        ...TarotReading.fromJson(row).draft(),
        'user_id': owner,
      }, ignoreDuplicates: true);
    }
    for (final row in local._read('tomorrow_actions')) {
      await client!.from('tomorrow_actions').upsert({
        ...TomorrowAction.fromJson(row).toJson(),
        'user_id': owner,
      }, ignoreDuplicates: true);
    }
  }

  Future<ReadingEntitlements?> entitlements() async {
    final cloud = client;
    return cloud == null
        ? null
        : ReadingEntitlements.fromJson(await cloud.rpc('get_my_entitlements'));
  }

  Future<bool> generate(
    TarotReading draw,
    String locale,
    UserProfile? profile,
  ) async {
    final response = await client!.functions.invoke(
      'tarot-deep-reading',
      body: {
        'readingId': draw.id,
        'spreadType': draw.spread,
        'question': draw.question,
        'cards': draw.cards.map((c) => c.toJson()).toList(),
        'locale': locale,
        'flowMonthElement': BaziCalculator.flowMonthAt(DateTime.now().toUtc())
            .ganElement
            .name,
        if (profile != null) ...{
          'dayMasterElement': profile
              .calculateChart()
              .dayPillar
              .ganElement
              .name,
          'vision90Days': profile.vision90Days,
        },
      },
    );
    final data = response.data as Map<String, dynamic>;
    final crisis = data['crisisTriggered'] as bool;
    if (!crisis) {
      final reading = DeepReading.fromJson(data['reading']);
      unawaited(
        analytics?.deepReadingCompleted(
          draw.cards.length == 3,
          reading.citations.isNotEmpty,
        ),
      );
    }
    return crisis;
  }

  Future<void> addAction(
    String text, {
    String? readingId,
    String? sourceId,
    String? sourceType,
  }) => _serial(() async {
    final table = 'tomorrow_actions';
    final origin = sourceId ?? readingId;
    final type = sourceType ?? (origin == null ? 'manual' : 'tarot');
    final existing = origin == null
        ? null
        : _read(table)
              .where(
                (r) => r['source_id'] == origin && r['source_type'] == type,
              )
              .firstOrNull;
    if (existing != null) {
      if (type == 'weekly_report' && existing['text'] != text) {
        // Refreshing a report can change its suggestion. Replace the saved action only on an explicit tap.
        final updated = {
          ...existing,
          'text': text,
          'done': false,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        };
        if (client != null) {
          await client!
              .from(table)
              .update({
                'text': text,
                'done': false,
                'updated_at': updated['updated_at'],
              })
              .eq('id', existing['id'])
              .select('id')
              .single();
        }
        _merge(table, updated);
      }
      return;
    }
    // The source determines the ID so simultaneous adds on two devices agree.
    final action = TomorrowAction(
      readingId ??
          (origin == null ? const Uuid().v4() : const Uuid().v5(origin, type)),
      origin,
      text,
      false,
      DateTime.now().toUtc(),
      sourceType: type,
    );
    await client?.from(table).upsert({
      ...action.toJson(),
      'user_id': owner,
    }, ignoreDuplicates: true);
    _merge(table, action.toJson());
    unawaited(analytics?.tomorrowActionAdded(type));
  });
  Future<void> setDone(TomorrowAction action, bool done) => _serial(() async {
    const table = 'tomorrow_actions';
    await client
        ?.from(table)
        .update({
          'done': done,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('user_id', owner!)
        .eq('id', action.id)
        .select('id')
        .single();
    _merge(table, {...action.toJson(), 'done': done});
  });
}
