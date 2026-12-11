import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/vela_supabase.dart';
import '../journal/data/journal_repository.dart';
import 'arc_models.dart';

final arcRepositoryProvider = Provider(
  (ref) => ArcRepository(
    ref.watch(journalDirectoryProvider),
    ref.watch(velaSupabaseProvider),
  ),
);
typedef ArcRow = Map<String, dynamic>;

class ArcFailure implements Exception {
  const ArcFailure(this.code, [this.nextEligibleAt]);
  final String code;
  final DateTime? nextEligibleAt;
  @override
  String toString() => 'ArcFailure($code)';
}

class ArcRepository {
  ArcRepository(this.directory, [this.client])
    : owner = client?.auth.currentUser!.id;
  final Directory directory;
  final SupabaseClient? client;
  final String? owner;
  bool get current => owner == client?.auth.currentUser?.id;
  static final _pending = <String, Future<void>>{};
  static const tables = ['reflection_arcs', 'arc_touchpoints'];
  static File _cacheFile(Directory directory, String table, String? owner) =>
      File.fromUri(
        directory.uri.resolve(
          owner == null ? '$table.json' : '$table.$owner.json',
        ),
      );
  File _file(String table) => _cacheFile(directory, table, owner);
  static Future<void> finishPendingWrites(
    Directory directory,
    String? owner,
  ) async {
    await _pending[_cacheFile(directory, tables.first, owner).path];
  }

  List<ArcRow> cached(String table) {
    final file = _file(table);
    if (!file.existsSync()) return [];
    return (jsonDecode(file.readAsStringSync()) as List).cast<ArcRow>();
  }

  Future<T> _serial<T>(Future<T> Function() operation) async {
    final key = _file(tables.first).path;
    final previous = _pending[key];
    final released = Completer<void>();
    _pending[key] = released.future;
    try {
      await previous;
      if (!current) throw const ArcFailure('account_changed');
      return await operation();
    } finally {
      released.complete();
      if (_pending[key] == released.future) _pending.remove(key);
    }
  }

  Future<void> _write(String table, List<ArcRow> rows) async {
    if (!current) throw const ArcFailure('account_changed');
    final file = _file(table), temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(rows), flush: true);
    await temp.rename(file.path);
  }

  Future<void> syncFromCloud() => _serial(() async {
    final cloud = client!;
    final result = <List<ArcRow>>[];
    for (final table in tables) {
      final rows = <ArcRow>[];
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
      for (final row in rows) {
        if (table == 'reflection_arcs') {
          ReflectionArc.fromRow(row);
        } else {
          ArcTouchpoint.fromRow(row);
        }
      }
      result.add(rows);
    }
    // Publish touchpoints before progress so an interrupted write never advances the UI past its evidence.
    await _write(tables.last, result.last);
    await _write(tables.first, result.first);
  });

  Future<ArcRow> _invoke(ArcRow body) async {
    if (client == null) throw const ArcFailure('offline');
    try {
      final response = await client!.functions.invoke(
        'arc-touchpoint',
        body: body,
      );
      final data = response.data;
      if (data is! ArcRow || !const {'ok', 'replay'}.contains(data['code'])) {
        throw const FormatException('Invalid Arc response');
      }
      return data;
    } on FunctionException catch (e) {
      if (e.status == 0) throw const ArcFailure('offline');
      final details = e.details;
      final code = details is Map ? details['code'] : null;
      final next = details is Map ? details['nextEligibleAt'] : null;
      throw ArcFailure(
        code is String ? code : 'http_${e.status}',
        next is String ? DateTime.parse(next) : null,
      );
    }
  }

  Future<({ReflectionArc arc, ArcTouchpoint point, bool replay})> submit(
    ArcRow body,
  ) => _serial(() async {
    final data = await _invoke(body),
        arc = data['arc'] as ArcRow,
        point = data['touchpoint'] as ArcRow;
    final parsed = ReflectionArc.fromRow(arc),
        turn = ArcTouchpoint.fromRow(point);
    if (arc['user_id'] != owner ||
        point['user_id'] != owner ||
        parsed.id != body['arcId'] ||
        turn.arcId != parsed.id ||
        turn.step != body['step']) {
      throw const FormatException('Mismatched Arc response');
    }
    for (final (table, row) in [(tables.last, point), (tables.first, arc)]) {
      await _write(table, [
        ...cached(table).where((r) => r['id'] != row['id']),
        row,
      ]);
    }
    return (arc: parsed, point: turn, replay: data['code'] == 'replay');
  });

  Future<void> update(
    String id, {
    ArcClosureFeedback? feedback,
    String? note,
  }) => _serial(() async {
    final shelving = feedback == null;
    await _invoke({
      'action': shelving ? 'shelve' : 'feedback',
      'arcId': id,
      if (!shelving) ...{'feedback': feedback.tag, 'note': note},
    });
    final rows = cached(tables.first);
    final row = rows.firstWhere((r) => r['id'] == id);
    if (shelving) {
      row['status'] = 'shelved';
      row['closed_at'] = DateTime.now().toUtc().toIso8601String();
    } else {
      row['closure_feedback'] = feedback.tag;
      row['closure_note'] = note;
    }
    await _write(tables.first, rows);
  });
}
