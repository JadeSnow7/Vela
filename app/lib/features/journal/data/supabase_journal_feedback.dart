import 'dart:ui';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../bazi/bazi.dart';
import '../../onboarding/domain/user_profile.dart';
import '../domain/journal_feedback_service.dart';
import '../domain/journal_mood.dart';

class SupabaseJournalFeedbackService implements JournalFeedbackService {
  SupabaseJournalFeedbackService(this.client);
  final SupabaseClient client;

  @override
  Future<JournalFeedback> generate({
    required String entryId,
    required String content,
    required List<JournalMood> moods,
    required UserProfile? profile,
    required Locale locale,
    required DateTime nowUtc,
  }) async {
    final language = locale.languageCode;
    final response = await client.functions.invoke(
      'journal-feedback',
      body: {
        'entryId': entryId,
        'content': content,
        'locale': language,
        'moods': moods.map((m) => m.name).toList(),
        'dayElement': BaziCalculator.flowDayOn(nowUtc.toLocal())
            .ganElement
            .name,
        if (profile != null) 'vision90Days': profile.vision90Days,
      },
    );
    return parseResponse(response.data, language);
  }

  static JournalFeedback parseResponse(Object? value, String language) {
    if (value case {
      'crisisTriggered': true,
      'affirmation': null,
      'microAction': null,
      'extractedMemory': null,
    }) {
      return const JournalFeedback.crisis();
    }
    if (value case {
      'crisisTriggered': false,
      'affirmation': String affirmation,
      'microAction': String action,
      'extractedMemory': {
        'events': List events,
        'people': List people,
        'emotions': List emotions,
        'summary': String summary,
      },
    }) {
      int length(String s) => language == 'zh'
          ? s.trim().runes.length
          : s.trim().split(RegExp(r'\s+')).length;
      if (affirmation.trim().isNotEmpty &&
          action.trim().isNotEmpty &&
          !RegExp(r'[.!?。！？]+\s*[^.!?。！？\s]').hasMatch(affirmation.trim()) &&
          length(affirmation) <= (language == 'zh' ? 30 : 20) &&
          length(action) <= (language == 'zh' ? 20 : 14) &&
          summary.trim().isNotEmpty &&
          [
            ...events,
            ...people,
            ...emotions,
          ].every((v) => v is String && v.trim().isNotEmpty)) {
        return JournalFeedback(affirmation.trim(), action.trim(), {
          'events': events.cast<String>(),
          'people': people.cast<String>(),
          'emotions': emotions.cast<String>(),
          'summary': summary.trim(),
        });
      }
    }
    throw const FormatException('Invalid journal-feedback response');
  }
}
