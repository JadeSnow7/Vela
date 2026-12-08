import 'dart:ui';

import '../../../l10n/app_localizations.dart';
import '../../bazi/bazi.dart';
import '../../onboarding/domain/user_profile.dart';
import 'journal_mood.dart';

class JournalFeedback {
  const JournalFeedback(this.affirmation, this.microAction);
  final String affirmation, microAction;
}

abstract interface class JournalFeedbackService {
  Future<JournalFeedback> generate({
    required String content,
    required List<JournalMood> moods,
    required UserProfile? profile,
    required Locale locale,
    required DateTime nowUtc,
  });
}

class LocalJournalFeedbackService implements JournalFeedbackService {
  @override
  Future<JournalFeedback> generate({
    required String content,
    required List<JournalMood> moods,
    required UserProfile? profile,
    required Locale locale,
    required DateTime nowUtc,
  }) async {
    final l = lookupAppLocalizations(locale);
    final element = BaziCalculator.flowDayOn(nowUtc.toLocal()).ganElement;
    return JournalFeedback(
      l.journalAffirmation(moods.firstOrNull?.name ?? 'balanced'),
      l.journalAction(element.name),
    );
  }
}
