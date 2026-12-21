import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../l10n/app_localizations.dart';
import '../journal/domain/crisis_detector.dart';
import '../onboarding/presentation/onboarding_controller.dart';
import 'arc_controller.dart';
import 'arc_labels.dart';
import 'arc_models.dart';

class ArcNewPage extends ConsumerStatefulWidget {
  const ArcNewPage({super.key});
  @override
  ConsumerState<ArcNewPage> createState() => _ArcNewPageState();
}

class _ArcNewPageState extends ConsumerState<ArcNewPage> {
  late final TextEditingController topic, input, background;
  final inputFocus = FocusNode();
  bool sending = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final active = ref.read(arcStateProvider).active,
        draft = ref.read(arcStateProvider.notifier).draft;
    final first = draft?['step'] == 1 ? draft : null;
    final reserved = active?.step == 0 ? active : null;
    topic = TextEditingController(text: reserved?.topic ?? first?['topic']);
    input = TextEditingController(text: first?['userInput']);
    background = TextEditingController(
      text: reserved != null
          ? (reserved.selfContext ?? '')
          : first?['selfContext'],
    );
    unawaited(ref.read(velaAnalyticsProvider).arcTouchpointOpened(1, null));
  }

  @override
  void dispose() {
    inputFocus.dispose();
    topic.dispose();
    input.dispose();
    background.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (sending) return;
    final l = AppLocalizations.of(context);
    if ([topic.text, input.text, background.text].any(CrisisDetector.detect)) {
      context.replace('/crisis-support');
      return;
    }
    if (topic.text.trim().isEmpty || input.text.trim().isEmpty) {
      setState(() => error = l.arcRequired);
      return;
    }
    if (topic.text.trim().runes.length > 500 ||
        background.text.trim().runes.length > 1000 ||
        input.text.trim().runes.length > 2000) {
      setState(() => error = l.arcInvalid);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      sending = true;
      error = null;
    });
    try {
      final zone = await ref.read(arcTimeZoneProvider.future);
      if (!mounted) return;
      final controller = ref.read(arcStateProvider.notifier),
          active = ref.read(arcStateProvider).active,
          reserved = active?.step == 0 ? active : null;
      final body = controller.prepare(
        step: 1,
        arcId: reserved?.id,
        fields: {
          'topic': reserved?.topic ?? topic.text.trim(),
          'userInput': input.text.trim(),
          'selfContext': reserved != null
              ? (reserved.selfContext ?? '')
              : background.text.trim(),
          'timeZoneId': reserved?.timeZoneId ?? zone,
          'locale': l.localeName,
        },
      );
      final id = await controller.submit(body);
      if (mounted) context.replace('/arc/$id');
    } catch (e) {
      if (mounted) setState(() => error = arcErrorLabel(l, e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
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
    if (yes != true || !mounted) return;
    setState(() {
      sending = true;
      error = null;
    });
    try {
      await ref.read(arcStateProvider.notifier).closeOrRate(arc);
      if (mounted) {
        topic.clear();
        background.clear();
      }
    } catch (e) {
      if (mounted) setState(() => error = arcErrorLabel(l, e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(arcStateProvider, (_, next) {
      final reserved = next.active?.step == 0 ? next.active : null;
      if (reserved != null) {
        if (topic.text != reserved.topic) topic.text = reserved.topic;
        final savedContext = reserved.selfContext ?? '';
        if (background.text != savedContext) background.text = savedContext;
      }
    });
    final active = ref.watch(arcStateProvider).active;
    final reserved = active?.step == 0 ? active : null;
    final answers = ref.watch(userProfileProvider)?.realityAnswers;
    final suggestion = const ['drain', 'focus', 'change']
        .map((key) => answers?[key]?.trim())
        .whereType<String>()
        .where((answer) => answer.isNotEmpty)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(l.arcNew)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reserved == null && suggestion != null)
                ValueListenableBuilder(
                  valueListenable: topic,
                  builder: (context, value, _) {
                    if (value.text.isNotEmpty) return const SizedBox.shrink();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.arcUseProfile),
                      subtitle: Text(
                        suggestion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: sending
                          ? null
                          : () {
                              topic.text = suggestion;
                              if (suggestion.runes.length <= 500) {
                                inputFocus.requestFocus();
                              }
                              unawaited(
                                ref
                                    .read(velaAnalyticsProvider)
                                    .arcProfileUsed(),
                              );
                            },
                    );
                  },
                ),
              for (final (control, label, limit, locked) in [
                (topic, l.arcTopic, 500, reserved != null),
                (input, l.arcInput, 2000, false),
                (background, l.arcContext, 1000, reserved != null),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label),
                      Semantics(
                        label: label,
                        child: TextField(
                          controller: control,
                          focusNode: control == input ? inputFocus : null,
                          enabled: !sending && !locked,
                          minLines: 2,
                          maxLines: 5,
                          maxLength: limit,
                        ),
                      ),
                    ],
                  ),
                ),
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              FilledButton(
                onPressed: sending ? null : send,
                child: Text(
                  sending
                      ? l.arcSending
                      : error == null
                      ? l.arcSend
                      : l.retryJournal,
                ),
              ),
              if (reserved != null)
                TextButton(
                  onPressed: sending ? null : () => shelve(reserved),
                  child: Text(l.arcShelve),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
