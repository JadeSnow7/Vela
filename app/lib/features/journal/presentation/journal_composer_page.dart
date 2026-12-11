import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/speech_dictation_service.dart';
import '../domain/crisis_detector.dart';
import '../domain/journal_mood.dart';
import '../domain/journal_entry.dart';
import 'journal_controller.dart';
import 'widgets/listening_orb.dart';

class JournalComposerPage extends ConsumerStatefulWidget {
  const JournalComposerPage({super.key});
  @override
  ConsumerState<JournalComposerPage> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<JournalComposerPage> {
  final entryId = newJournalId();
  final body = TextEditingController();
  final moods = <JournalMood>{};
  late final speech = ref.read(dictationProvider);
  var voice = DictationState.idle;
  bool usedVoice = false;
  bool saving = false;
  String? saveIssue;

  bool get voiceActive =>
      voice == DictationState.starting ||
      voice == DictationState.listening ||
      voice == DictationState.finishing;

  @override
  void dispose() {
    if (voiceActive) unawaited(speech.cancel());
    body.dispose();
    super.dispose();
  }

  Future<void> dictate() async {
    final original = body.text;
    final selection = body.selection;
    final start = selection.isValid ? selection.start : original.length;
    final end = selection.isValid ? selection.end : original.length;
    final prefix = original.substring(0, start);
    final suffix = original.substring(end);
    final locale = Localizations.localeOf(context);
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    try {
      await speech.start(
        device.languageCode == locale.languageCode ? device : locale,
        (words) {
          if (!mounted) return;
          if (words.trim().isNotEmpty) usedVoice = true;
          final space =
              locale.languageCode == 'en' &&
                  RegExp(r'[A-Za-z0-9]$').hasMatch(prefix)
              ? ' '
              : '';
          final spoken = '$prefix$space$words';
          body.value = TextEditingValue(
            text: spoken + suffix,
            selection: TextSelection.collapsed(offset: spoken.length),
          );
        },
        (state) {
          if (mounted) setState(() => voice = state);
        },
      );
    } catch (_) {
      if (mounted) setState(() => voice = DictationState.unavailable);
    }
  }

  Future<void> stop() async {
    try {
      await speech.stop();
    } catch (_) {
      if (mounted) setState(() => voice = DictationState.unavailable);
    }
  }

  Future<void> save() async {
    final l = AppLocalizations.of(context);
    if (body.text.trim().isEmpty) {
      setState(() => saveIssue = l.emptyJournal);
      return;
    }
    setState(() {
      saving = true;
      saveIssue = null;
    });
    try {
      final entry = await ref
          .read(journalProvider.notifier)
          .saveEntry(
            entryId: entryId,
            content: body.text,
            moods: moods.toList(),
            usedVoice: usedVoice,
            locale: Localizations.localeOf(context),
          );
      if (mounted) {
        context.go(entry.crisisTriggered ? '/crisis-support' : '/journal');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          saving = false;
          saveIssue = error is FileSystemException
              ? l.journalStorageError
              : error is FormatException
              ? l.journalReadError
              : l.journalFeedbackError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final theme = Theme.of(context);
    final status = switch (voice) {
      DictationState.denied => l.speechPermission,
      DictationState.unavailable => l.speechUnavailable,
      DictationState.unsupportedLanguage => l.speechLanguage,
      DictationState.listening => l.listening,
      DictationState.starting => l.startingDictation,
      DictationState.finishing => l.finishingDictation,
      _ => null,
    };
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 12,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BackButton(
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/journal'),
              ),
            ),
            Text(
              DateFormat('dd', locale).format(now),
              style: theme.textTheme.displayMedium,
            ),
            Text(
              DateFormat.MMMM(locale).addPattern('EEEE', ' · ').format(now),
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: body,
              minLines: 4,
              maxLines: null,
              readOnly: saving || voiceActive,
              textAlign: TextAlign.start,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: l.journalHint,
                border: InputBorder.none,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed:
                    saving ||
                        voice == DictationState.starting ||
                        voice == DictationState.finishing
                    ? null
                    : voice == DictationState.listening
                    ? stop
                    : dictate,
                icon: Icon(
                  voice == DictationState.listening
                      ? Icons.stop
                      : Icons.mic_none,
                ),
                label: Text(voiceActive ? l.stopDictation : l.startDictation),
              ),
            ),
            if (voice == DictationState.listening || saving)
              const Align(
                alignment: Alignment.centerLeft,
                child: ListeningOrb(),
              ),
            if (status != null)
              Semantics(liveRegion: true, child: Text(status)),
            const SizedBox(height: 24),
            Text(l.journalMoodHeading, style: theme.textTheme.titleLarge),
            Text(l.journalOptional, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final mood in JournalMood.values)
                  FilterChip(
                    label: Text(l.journalMood(mood.name)),
                    selected: moods.contains(mood),
                    showCheckmark: false,
                    avatar: moods.contains(mood)
                        ? Icon(
                            Icons.check,
                            size: 18,
                            semanticLabel: l.selectedMood,
                          )
                        : null,
                    selectedColor: theme.colorScheme.secondaryContainer,
                    onSelected: saving
                        ? null
                        : (value) => setState(() {
                            if (value) {
                              moods.add(mood);
                            } else {
                              moods.remove(mood);
                            }
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (saveIssue != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  saveIssue!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
              if (CrisisDetector.detect(body.text))
                TextButton(
                  onPressed: () => context.push('/crisis-support'),
                  child: Text(l.openSupport),
                ),
            ],
            FilledButton(
              onPressed: saving || voiceActive ? null : save,
              child: Text(
                saving
                    ? l.savingEntry
                    : saveIssue != null
                    ? l.retryJournal
                    : l.saveEntry,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
