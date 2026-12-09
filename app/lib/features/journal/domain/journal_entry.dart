import 'package:uuid/uuid.dart';

import 'journal_mood.dart';

String newJournalId() => const Uuid().v4();

// Old timestamp IDs remain valid local routes. Map them consistently when syncing.
String remoteJournalId(String id, String userId) =>
    Uuid.isValidUUID(fromString: id) ? id : const Uuid().v5(userId, id);

String journalDateKey(DateTime date) => date.toIso8601String().substring(0, 10);

class JournalEntry {
  JournalEntry({
    required this.id,
    required this.localDateKey,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.content,
    required List<JournalMood> moods,
    required this.crisisTriggered,
    required this.affirmation,
    required this.microAction,
    this.microActionDone = false,
  }) : moods = List.unmodifiable(moods);

  final String id, localDateKey, content;
  final DateTime createdAtUtc, updatedAtUtc;
  final List<JournalMood> moods;
  final bool crisisTriggered, microActionDone;
  final String? affirmation, microAction;

  JournalEntry withActionDone(bool done) => JournalEntry(
    id: id,
    localDateKey: localDateKey,
    createdAtUtc: createdAtUtc,
    updatedAtUtc: DateTime.now().toUtc(),
    content: content,
    moods: moods,
    crisisTriggered: crisisTriggered,
    affirmation: affirmation,
    microAction: microAction,
    microActionDone: done,
  );

  Map<String, Object?> toDatabaseRow(String? owner) => {
    'id': owner == null ? id : remoteJournalId(id, owner),
    'local_date_key': localDateKey,
    'content': content,
    'moods': moods.map((m) => m.name).toList(),
    'crisis_triggered': crisisTriggered,
    'affirmation': affirmation,
    'micro_action': microAction,
    'micro_action_done': microActionDone,
    'created_at': createdAtUtc.toIso8601String(),
    'updated_at': updatedAtUtc.toIso8601String(),
  };

  Map<String, Object?> toJson() => {
    'id': id,
    'localDateKey': localDateKey,
    'createdAtUtc': createdAtUtc.toIso8601String(),
    'updatedAtUtc': updatedAtUtc.toIso8601String(),
    'content': content,
    'moods': moods.map((m) => m.name).toList(),
    'crisisTriggered': crisisTriggered,
    'affirmation': affirmation,
    'microAction': microAction,
    'microActionDone': microActionDone,
  };

  factory JournalEntry.fromDatabaseRow(Map<String, dynamic> row) =>
      JournalEntry.fromJson({
        'id': row['id'],
        'localDateKey': row['local_date_key'],
        'createdAtUtc': row['created_at'],
        'updatedAtUtc': row['updated_at'],
        'content': row['content'],
        'moods': row['moods'],
        'crisisTriggered': row['crisis_triggered'],
        'affirmation': row['affirmation'],
        'microAction': row['micro_action'],
        'microActionDone': row['micro_action_done'],
      });

  factory JournalEntry.fromJson(Object? raw) {
    if (raw case {
      'id': String id,
      'localDateKey': String key,
      'createdAtUtc': String created,
      'updatedAtUtc': String updated,
      'content': String content,
      'moods': List items,
      'crisisTriggered': bool crisis,
      'affirmation': final affirmation,
      'microAction': final action,
      'microActionDone': bool done,
    }) {
      final day = DateTime.tryParse('${key}T12:00:00Z');
      final start = DateTime.tryParse(created);
      final end = DateTime.tryParse(updated);
      if (id.trim().isEmpty ||
          content.trim().isEmpty ||
          day == null ||
          journalDateKey(day) != key ||
          start == null ||
          !start.isUtc ||
          end == null ||
          !end.isUtc ||
          (crisis || affirmation == null && action == null
              ? affirmation != null || action != null || done
              : affirmation is! String ||
                    affirmation.trim().isEmpty ||
                    action is! String ||
                    action.trim().isEmpty)) {
        throw const FormatException('Invalid journal entry values');
      }
      final moods = <JournalMood>[];
      for (final item in items) {
        final mood = JournalMood.values
            .where((m) => m.name == item)
            .firstOrNull;
        if (mood == null || moods.contains(mood)) {
          throw const FormatException('Invalid journal mood');
        }
        moods.add(mood);
      }
      return JournalEntry(
        id: id,
        localDateKey: key,
        createdAtUtc: start,
        updatedAtUtc: end,
        content: content,
        moods: moods,
        crisisTriggered: crisis,
        affirmation: affirmation as String?,
        microAction: action as String?,
        microActionDone: done,
      );
    }
    throw const FormatException('Invalid journal entry fields');
  }
}
