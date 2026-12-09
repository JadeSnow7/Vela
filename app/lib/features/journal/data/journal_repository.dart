import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/vela_supabase.dart';
import '../domain/journal_entry.dart';

final journalDirectoryProvider = Provider<Directory>(
  (ref) => throw StateError(
    'Initialize the journal directory before starting Vela.',
  ),
);
final journalRepositoryProvider = Provider(
  (ref) => JournalRepository(
    ref.watch(journalDirectoryProvider),
    ref.watch(velaSupabaseProvider),
  ),
);

class JournalRepository {
  JournalRepository(Directory directory, [this.client])
    : _owner = client?.auth.currentUser!.id,
      _file = File.fromUri(
        directory.uri.resolve(
          client == null
              ? 'journal_entries.json'
              : 'journal_entries.${client.auth.currentUser!.id}.json',
        ),
      );

  final File _file;
  final String? _owner;
  final SupabaseClient? client;
  Future<void> _pending = Future.value();

  Future<void> importLocalCache(Directory directory) async {
    final legacy = JournalRepository(directory).loadAll();
    if (legacy.isEmpty) return;
    final owner = _owner;
    String key(JournalEntry entry) =>
        owner == null ? entry.id : remoteJournalId(entry.id, owner);
    await _update((entries) async {
      final scoped = {for (final entry in entries) key(entry): entry};
      for (final entry in legacy) {
        final id = key(entry);
        final selected = scoped.putIfAbsent(id, () {
          entries.add(entry);
          return entry;
        });
        await _sync(selected, ignoreDuplicates: true);
      }
    });
  }

  Future<void> syncFromCloud() async {
    final cloud = client!;
    await _update((entries) async {
      entries.clear();
      for (var offset = 0; ; offset += 500) {
        final page = await cloud
            .from('journal_entries')
            .select(
              'id,local_date_key,created_at,updated_at,content,moods,crisis_triggered,affirmation,micro_action,micro_action_done',
            )
            .eq('user_id', _owner!)
            .order('id')
            .range(offset, offset + 499);
        entries.addAll(page.map(JournalEntry.fromDatabaseRow));
        if (page.length < 500) break;
      }
    });
  }

  List<JournalEntry> loadAll() {
    final String contents;
    try {
      contents = _file.readAsStringSync();
    } on PathNotFoundException {
      return const [];
    }
    final raw = jsonDecode(contents);
    if (raw is! List) {
      throw const FormatException('Expected a journal entry list');
    }
    final entries = raw.map(JournalEntry.fromJson).toList()
      ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
    if (entries.map((e) => e.id).toSet().length != entries.length) {
      throw const FormatException('Duplicate journal IDs');
    }
    return List.unmodifiable(entries);
  }

  Future<List<JournalEntry>> save(
    JournalEntry entry, {
    Map<String, Object>? memory,
  }) => _update((entries) async {
    await _sync(entry, memory: memory);
    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) {
      entries.add(entry);
    } else {
      entries[index] = entry;
    }
  });

  Future<List<JournalEntry>> setMicroActionDone(String id, bool done) =>
      _update((entries) async {
        final index = entries.indexWhere((entry) => entry.id == id);
        if (index < 0 || entries[index].microAction == null) {
          throw StateError('No such journal action');
        }
        entries[index] = entries[index].withActionDone(done);
        final cloud = client;
        if (cloud == null) return;
        final entry = entries[index];
        final owner = _owner!;
        final updated = await cloud
            .from('journal_entries')
            .update({
              'micro_action_done': done,
              'updated_at': entry.updatedAtUtc.toIso8601String(),
            })
            .eq('user_id', owner)
            .eq('id', remoteJournalId(id, owner))
            .select('id');
        // A journal inherited from local-only mode may have no cloud row yet.
        if (updated.isEmpty) await _sync(entry);
      });

  Future<void> _sync(
    JournalEntry entry, {
    Map<String, Object>? memory,
    bool ignoreDuplicates = false,
  }) async {
    final cloud = client;
    if (cloud == null) return;
    final userId = _owner!;
    await cloud.from('journal_entries').upsert({
      ...entry.toDatabaseRow(userId),
      'user_id': userId,
      if (memory != null || entry.crisisTriggered) 'extracted_memory': memory,
    }, ignoreDuplicates: ignoreDuplicates);
  }

  Future<List<JournalEntry>> _update(
    Future<void> Function(List<JournalEntry>) change,
  ) async {
    // Serialise read/modify/rename. A failed operation releases the next writer
    // while its error is delivered to the original caller.
    final previous = _pending;
    final released = Completer<void>();
    _pending = released.future;
    try {
      await previous;
      final entries = loadAll().toList();
      await change(entries);
      entries.sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
      final temp = File('${_file.path}.tmp');
      await temp.writeAsString(jsonEncode(entries), flush: true);
      await temp.rename(_file.path);
      return List.unmodifiable(entries);
    } finally {
      released.complete();
    }
  }
}
