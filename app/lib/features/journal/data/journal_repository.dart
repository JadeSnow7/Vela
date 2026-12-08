import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/journal_entry.dart';

final journalDirectoryProvider = Provider<Directory>(
  (ref) => throw StateError(
    'Initialize the journal directory before starting Vela.',
  ),
);
final journalRepositoryProvider = Provider(
  (ref) => JournalRepository(ref.watch(journalDirectoryProvider)),
);

class JournalRepository {
  JournalRepository(Directory directory)
    : _file = File.fromUri(directory.uri.resolve('journal_entries.json'));

  final File _file;
  Future<void> _pending = Future.value();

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

  Future<List<JournalEntry>> save(JournalEntry entry) => _update((entries) {
    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) {
      entries.add(entry);
    } else {
      entries[index] = entry;
    }
  });

  Future<List<JournalEntry>> setMicroActionDone(String id, bool done) =>
      _update((entries) {
        final index = entries.indexWhere((entry) => entry.id == id);
        if (index < 0 || entries[index].microAction == null) {
          throw StateError('No such journal action');
        }
        entries[index] = entries[index].withActionDone(done);
      });

  Future<List<JournalEntry>> _update(
    void Function(List<JournalEntry>) change,
  ) async {
    // Serialise read/modify/rename. A failed operation releases the next writer
    // while its error is delivered to the original caller.
    final previous = _pending;
    final released = Completer<void>();
    _pending = released.future;
    try {
      await previous;
      final entries = loadAll().toList();
      change(entries);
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
