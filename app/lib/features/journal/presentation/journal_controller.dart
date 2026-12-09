import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/vela_analytics.dart';
import '../../../core/supabase/vela_supabase.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/data/profile_repository.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../data/journal_repository.dart';
import '../data/morning_reminder_service.dart';
import '../data/speech_dictation_service.dart';
import '../data/supabase_journal_feedback.dart';
import '../domain/crisis_detector.dart';
import '../domain/journal_entry.dart';
import '../domain/journal_feedback_service.dart';
import '../domain/journal_mood.dart';

final journalFeedbackProvider = Provider<JournalFeedbackService>((ref) {
  final client = ref.watch(velaSupabaseProvider);
  return client == null
      ? LocalJournalFeedbackService()
      : SupabaseJournalFeedbackService(client);
});
final dictationProvider = Provider((ref) => SpeechDictationService());
final journalProvider =
    NotifierProvider<JournalController, AsyncValue<List<JournalEntry>>>(
      JournalController.new,
    );

class JournalController extends Notifier<AsyncValue<List<JournalEntry>>> {
  @override
  AsyncValue<List<JournalEntry>> build() {
    final repo = ref.watch(journalRepositoryProvider);
    try {
      return AsyncData(repo.loadAll());
    } catch (error, stack) {
      return AsyncError(error, stack);
    }
  }

  Future<JournalEntry> saveEntry({
    required String entryId,
    required String content,
    required List<JournalMood> moods,
    required Locale locale,
    bool usedVoice = false,
  }) async {
    if (content.trim().isEmpty) {
      throw const FormatException('Empty journal content');
    }
    final repository = ref.read(journalRepositoryProvider);
    final now = DateTime.now().toUtc();
    final crisis = CrisisDetector.detect(content);
    final feedback = crisis
        ? const JournalFeedback.crisis()
        : await ref
              .read(journalFeedbackProvider)
              .generate(
                entryId: entryId,
                content: content,
                moods: moods,
                profile: ref.read(userProfileProvider),
                locale: locale,
                nowUtc: now,
              );
    final entry = JournalEntry(
      id: entryId,
      localDateKey: journalDateKey(now.toLocal()),
      createdAtUtc: now,
      updatedAtUtc: now,
      content: content,
      moods: moods,
      crisisTriggered: feedback.crisisTriggered,
      affirmation: feedback.affirmation,
      microAction: feedback.microAction,
    );
    state = AsyncData(
      await repository.save(entry, memory: feedback.extractedMemory),
    );
    unawaited(
      ref
          .read(velaAnalyticsProvider)
          .journalSaved(moods.length, usedVoice, entry.crisisTriggered),
    );
    return entry;
  }

  Future<void> toggleMicroAction(String id) async {
    final entry = state.requireValue.firstWhere((e) => e.id == id);
    state = AsyncData(
      await ref
          .read(journalRepositoryProvider)
          .setMicroActionDone(id, !entry.microActionDone),
    );
  }
}

final _reminderService = Provider(
  (ref) => MorningReminderService(ref.watch(sharedPreferencesProvider)),
);
final morningReminderProvider =
    NotifierProvider<MorningReminderController, MorningReminderSettings>(
      MorningReminderController.new,
    );

class MorningReminderController extends Notifier<MorningReminderSettings> {
  @override
  MorningReminderSettings build() => ref.watch(_reminderService).load();

  Future<void> update(
    MorningReminderSettings settings,
    AppLocalizations l,
  ) async {
    await ref.read(_reminderService).update(settings, l);
    state = settings;
  }
}
