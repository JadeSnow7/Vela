import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/supabase/vela_supabase.dart';
import '../../journal/data/journal_repository.dart';
import '../../onboarding/domain/user_profile.dart';
import '../../bazi/bazi.dart';
import '../domain/tarot_reading.dart';

final tarotRepositoryProvider = Provider(
  (ref) => TarotRepository(
    ref.watch(journalDirectoryProvider),
    ref.watch(velaSupabaseProvider),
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
  TarotRepository(this.directory, [this.client]);
  final Directory directory;
  final SupabaseClient? client;
  String? get owner => client?.auth.currentUser!.id;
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
    if (!crisis) DeepReading.fromJson(data['reading']);
    return crisis;
  }

  Future<void> addAction(String text, {String? readingId}) => _serial(() async {
    final table = 'tomorrow_actions';
    if (readingId != null &&
        _read(table).any((r) => r['source_id'] == readingId)) {
      return;
    }
    // A reading has one suggested action; sharing its UUID makes concurrent adds idempotent across devices.
    final action = TomorrowAction(
      readingId ?? const Uuid().v4(),
      readingId,
      text,
      false,
      DateTime.now().toUtc(),
    );
    await client?.from(table).upsert({
      ...action.toJson(),
      'user_id': owner,
    }, ignoreDuplicates: true);
    _merge(table, action.toJson());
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
