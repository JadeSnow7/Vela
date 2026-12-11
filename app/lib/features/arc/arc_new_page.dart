import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../l10n/app_localizations.dart';
import '../journal/domain/crisis_detector.dart';
import 'arc_controller.dart';
import 'arc_labels.dart';

class ArcNewPage extends ConsumerStatefulWidget {
  const ArcNewPage({super.key});
  @override
  ConsumerState<ArcNewPage> createState() => _ArcNewPageState();
}

class _ArcNewPageState extends ConsumerState<ArcNewPage> {
  late final TextEditingController topic, input, background;
  bool sending = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final active = ref.read(arcStateProvider).active,
        draft = ref.read(arcStateProvider.notifier).draft;
    final first = draft?['step'] == 1 ? draft : null;
    topic = TextEditingController(text: first?['topic'] ?? active?.topic);
    input = TextEditingController(text: first?['userInput']);
    background = TextEditingController(
      text: first?['selfContext'] ?? active?.selfContext,
    );
    unawaited(ref.read(velaAnalyticsProvider).arcTouchpointOpened(1, null));
  }

  @override
  void dispose() {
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
          active = ref.read(arcStateProvider).active;
      final body = controller.prepare(
        step: 1,
        arcId: active?.step == 0 ? active!.id : null,
        fields: {
          'topic': topic.text.trim(),
          'userInput': input.text.trim(),
          'selfContext': background.text.trim(),
          'timeZoneId': active?.timeZoneId ?? zone,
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.arcNew)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (control, label, limit) in [
                (topic, l.arcTopic, 500),
                (input, l.arcInput, 2000),
                (background, l.arcContext, 1000),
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
                          enabled: !sending,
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
            ],
          ),
        ),
      ),
    );
  }
}
