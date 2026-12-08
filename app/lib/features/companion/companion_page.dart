import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../core/supabase/vela_supabase.dart';
import '../../l10n/app_localizations.dart';
import '../journal/domain/crisis_detector.dart';

import 'suggested_action.dart';

typedef Target = ({String type, String id});
typedef Conversation = ({
  int left,
  bool locked,
  List<Map<String, dynamic>> messages,
});
Conversation conversation(Map<String, dynamic>? thread, List messages) => (
  left: thread == null
      ? 5
      : (thread['max_turns'] as int) - (thread['turns_used'] as int),
  locked: thread?['crisis_locked'] == true,
  messages: messages.cast<Map<String, dynamic>>(),
);
final _conversationProvider = FutureProvider.autoDispose
    .family<Conversation, Target>((ref, target) async {
      final cloud = ref.watch(velaSupabaseProvider);
      if (cloud == null) return conversation(null, []);
      final thread = await cloud
          .from('followup_threads')
          .select()
          .eq('target_type', target.type)
          .eq('target_id', target.id)
          .maybeSingle();
      final messages = thread == null
          ? []
          : await cloud
                .from('followup_messages')
                .select()
                .eq('thread_id', thread['id'])
                .order('turn_number', ascending: true)
                .order('role', ascending: false);
      return conversation(thread, messages);
    });

class CompanionPage extends ConsumerStatefulWidget {
  const CompanionPage(this.type, this.id, {super.key});
  final String type, id;
  @override
  ConsumerState<CompanionPage> createState() => _CompanionPageState();
}

class _CompanionPageState extends ConsumerState<CompanionPage> {
  final input = TextEditingController();
  bool sending = false;
  String? error;
  Target get target => (type: widget.type, id: widget.id);
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final l = AppLocalizations.of(context), message = input.text.trim();
    if (message.isEmpty || sending) return;
    if (CrisisDetector.detect(message)) {
      context.replace('/crisis-support');
      return;
    }
    final cloud = ref.read(velaSupabaseProvider);
    if (cloud == null) {
      return;
    }
    setState(() {
      sending = true;
      error = null;
    });
    try {
      final response = await cloud.functions.invoke(
        'followup-chat',
        body: {
          'targetType': widget.type,
          'targetId': widget.id,
          'locale': l.localeName,
          'message': message,
        },
      );
      if (!mounted) return;
      if (response.data['crisisTriggered'] == true) {
        context.replace('/crisis-support');
        return;
      }
      input.clear();
      ref.invalidate(_conversationProvider(target));
      unawaited(
        ref
            .read(velaAnalyticsProvider)
            .followupSent(
              widget.type == 'journal',
              response.data['thread']['turns_used'] as int,
            ),
      );
    } on FunctionException catch (e) {
      if (!mounted) return;
      final code = e.details is Map ? e.details['code'] : null;
      if (code == 'crisis_locked') {
        context.replace('/crisis-support');
        return;
      }
      if (e.status == 402) {
        context.push('/tarot/unlock', extra: 'followup');
        return;
      }
      if (code == 'turn_limit_reached') {
        ref.invalidate(_conversationProvider(target));
        return;
      }
      setState(
        () => error = switch (e.status) {
          429 => l.reflectionLimit,
          409 => l.reflectionInProgress,
          _ => l.syncFailure,
        },
      );
    } catch (_) {
      if (mounted) setState(() => error = l.syncFailure);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), t = Theme.of(context).textTheme;
    final state = ref.watch(_conversationProvider(target));
    return Scaffold(
      appBar: AppBar(title: Text(l.followHeading)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(l.followNotice, style: t.labelMedium),
            const SizedBox(height: 12),
            ...state.when(
              loading: () => [const LinearProgressIndicator()],
              error: (_, _) => [
                TextButton(
                  onPressed: () =>
                      ref.invalidate(_conversationProvider(target)),
                  child: Text('${l.syncFailure} ${l.retryJournal}'),
                ),
              ],
              data: (data) => [
                if (data.locked)
                  TextButton(
                    onPressed: () => context.replace('/crisis-support'),
                    child: Text(l.crisisHeading),
                  )
                else ...[
                  Text(l.turnsLeft(data.left), style: t.titleLarge),
                  const Divider(),
                  for (final m in data.messages)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m['role'] == 'user' ? l.yourMessage : l.aiMessage,
                            style: t.labelMedium,
                          ),
                          Text(m['content']),
                          if (m['suggested_action'] case final String action)
                            SuggestedAction('followup', m['id'], action),
                        ],
                      ),
                    ),
                  FollowupInput(
                    left: data.left,
                    cloud: ref.watch(velaSupabaseProvider) != null,
                    input: input,
                    sending: sending,
                    error: error,
                    send: send,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FollowupInput extends StatelessWidget {
  const FollowupInput({
    required this.left,
    required this.cloud,
    required this.input,
    required this.sending,
    required this.error,
    required this.send,
    super.key,
  });
  final int left;
  final bool cloud, sending;
  final TextEditingController input;
  final String? error;
  final VoidCallback send;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (left == 0) return Text(l.threadEnded);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!cloud) Text(l.cloudReflection),
        TextField(
          controller: input,
          minLines: 2,
          maxLines: 5,
          maxLength: 2000,
          enabled: !sending,
          decoration: InputDecoration(labelText: l.followInput),
        ),
        if (error != null) Text(error!),
        if (sending) const LinearProgressIndicator(),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: input,
          builder: (context, value, _) {
            final message = value.text.trim();
            final available =
                !sending &&
                message.isNotEmpty &&
                (cloud || CrisisDetector.detect(message));
            return FilledButton(
              onPressed: available ? send : null,
              child: Text(l.sendQuestion),
            );
          },
        ),
      ],
    );
  }
}
