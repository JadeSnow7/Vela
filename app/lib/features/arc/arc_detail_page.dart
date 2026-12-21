import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import '../companion/suggested_action.dart';
import '../journal/domain/crisis_detector.dart';
import 'arc_controller.dart';
import 'arc_labels.dart';
import 'arc_models.dart';
import 'arc_reminder_section.dart';
import 'arc_repository.dart';
import 'evidence_quote_card.dart';

class ArcDetailPage extends ConsumerStatefulWidget {
  const ArcDetailPage(this.id, {super.key});
  final String id;
  @override
  ConsumerState<ArcDetailPage> createState() => _ArcDetailState();
}

class _ArcDetailState extends ConsumerState<ArcDetailPage> {
  final input = TextEditingController(), note = TextEditingController();
  ArcClosureFeedback? selected;
  bool busy = false, skipped = false;
  int? openedStep;
  String? error;
  @override
  void initState() {
    super.initState();
    final draft = ref.read(arcStateProvider.notifier).draft,
        arc = ref.read(arcStateProvider).active;
    if (draft?['arcId'] == widget.id &&
        draft?['step'] == (arc?.step ?? 0) + 1) {
      input.text = draft!['userInput'];
    }
  }

  @override
  void dispose() {
    input.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> perform(Future<void> Function() operation) async {
    if (busy) return;
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await operation();
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is ArcFailure && e.code == 'cooldown'
              ? null
              : arcErrorLabel(l, e),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit(ReflectionArc arc) async {
    if (CrisisDetector.detect(input.text)) {
      context.replace('/crisis-support');
      return;
    }
    final l = AppLocalizations.of(context);
    if (input.text.trim().runes.length > 2000) {
      setState(() => error = l.arcInvalid);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final controller = ref.read(arcStateProvider.notifier);
    final body = controller.prepare(
      step: arc.step + 1,
      arcId: arc.id,
      fields: {'userInput': input.text.trim(), 'locale': l.localeName},
    );
    await perform(() async {
      await controller.submit(body);
      if (mounted) input.clear();
    });
  }

  Future<void> shelve(ReflectionArc arc) async {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(l.arcShelveAsk),
        content: Text(l.arcShelveNote),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.arcKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.arcShelve),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await perform(() => ref.read(arcStateProvider.notifier).closeOrRate(arc));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arcStateProvider),
        l = AppLocalizations.of(context),
        text = Theme.of(context).textTheme;
    final arc = state.arcs.where((a) => a.id == widget.id).firstOrNull;
    ref.listen(arcStateProvider.select((s) => s.active?.step), (
      previous,
      next,
    ) {
      if (previous != next) input.clear();
    });
    final turns = state.turns[widget.id] ?? [];
    final unlocked = arc?.status == ArcStatus.active && !state.waiting;
    if (unlocked && arc != null && arc.step > 0 && openedStep != arc.step + 1) {
      openedStep = arc.step + 1;
      unawaited(
        ref
            .read(velaAnalyticsProvider)
            .arcTouchpointOpened(
              arc.step + 1,
              arc.daysSincePrev(DateTime.now()),
            ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            if (state.issue != null)
              Text(arcErrorLabel(l, state.issue), style: text.labelMedium),
            if (arc == null) ...[
              Text(l.arcMissing),
              TextButton(
                onPressed: ref.read(arcStateProvider.notifier).refresh,
                child: Text(l.retryJournal),
              ),
            ] else if (arc.status == ArcStatus.crisisLocked) ...[
              Text(l.arcCare, style: text.titleLarge),
              FilledButton(
                onPressed: () => context.push('/crisis-support'),
                child: Text(l.openSupport),
              ),
            ] else ...[
              Text(arc.topic, style: text.headlineLarge),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: arc.step / 4,
                semanticsLabel: '${arc.step} / 4',
              ),
              Text('${arc.step} / 4', style: text.labelMedium),
              for (final point in turns)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _TurnCard(point),
                ),
              if (arc.status == ArcStatus.active) ...[
                if (arc.step > 0 && state.eligibleAt != null)
                  ArcReminderSection(
                    key: ValueKey((arc.id, arc.step)),
                    arc: arc,
                    eligibleAt: state.eligibleAt!,
                  ),
                if (state.waiting)
                  Text(
                    arcWaitLabel(l, arc, state.eligibleAt!),
                    style: text.titleMedium,
                  )
                else if (arc.step == 0)
                  FilledButton(
                    onPressed: () => context.replace('/arc/new'),
                    child: Text(l.arcContinue),
                  )
                else ...[
                  Text(
                    [
                      l.arcPromptTwo,
                      l.arcPromptThree,
                      l.arcPromptFour,
                    ][arc.step - 1],
                    style: text.titleLarge,
                  ),
                  TextField(
                    decoration: InputDecoration(hintText: l.arcResponse),
                    controller: input,
                    enabled: !busy,
                    minLines: 2,
                    maxLines: 6,
                    maxLength: 2000,
                    onChanged: (_) => setState(() {}),
                  ),
                  FilledButton(
                    onPressed: busy || input.text.trim().isEmpty
                        ? null
                        : () => submit(arc),
                    child: Text(
                      busy
                          ? l.arcSending
                          : error == null
                          ? l.arcSend
                          : l.retryJournal,
                    ),
                  ),
                ],
                TextButton(
                  onPressed: busy ? null : () => shelve(arc),
                  child: Text(l.arcShelve),
                ),
              ] else if (arc.status == ArcStatus.completed) ...[
                Text(l.arcCompleted, style: text.titleLarge),
                if (arc.feedback case final feedback?)
                  Text(arcFeedbackLabel(l, feedback))
                else if (!skipped) ...[
                  Text(l.arcFeedback),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final choice in ArcClosureFeedback.values)
                        ChoiceChip(
                          label: Text(arcFeedbackLabel(l, choice)),
                          selected: selected == choice,
                          onSelected: busy
                              ? null
                              : (_) => setState(() => selected = choice),
                        ),
                    ],
                  ),
                  Text(l.arcNote),
                  TextField(
                    controller: note,
                    enabled: !busy,
                    maxLength: 500,
                    maxLines: 3,
                  ),
                  FilledButton(
                    onPressed: busy || selected == null
                        ? null
                        : () => perform(
                            () => ref
                                .read(arcStateProvider.notifier)
                                .closeOrRate(
                                  arc,
                                  feedback: selected,
                                  note: note.text.trim(),
                                ),
                          ),
                    child: Text(l.arcSaveFeedback),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() => skipped = true),
                    child: Text(l.arcSkip),
                  ),
                ],
              ] else
                Text(l.arcShelved, style: text.titleLarge),
            ],
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}

class _TurnCard extends StatelessWidget {
  const _TurnCard(this.point);
  final ArcTouchpoint point;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        text = Theme.of(context).textTheme,
        payload = point.payload;
    return VelaSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${point.step} / 4 · ${arcStepLabel(l, point.step)}',
            style: text.titleLarge,
          ),
          const SizedBox(height: 12),
          Text(point.userInput),
          if (payload != null) ...[
            const Divider(),
            if (payload.limitedContext && payload.limitedContextNote != null)
              Text(payload.limitedContextNote!, style: text.labelMedium),
            Text(payload.reflection),
            for (final citation in payload.citations)
              EvidenceQuoteCard(citation),
            if (payload.question case final question?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(question, style: text.titleMedium),
              ),
            if (payload.suggestedAction case final action?)
              SuggestedAction('arc_step', point.id, action),
          ],
        ],
      ),
    );
  }
}
