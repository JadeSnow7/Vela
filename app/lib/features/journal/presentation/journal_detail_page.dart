import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/supabase/vela_supabase.dart';
import '../domain/journal_entry.dart';
import '../../../l10n/app_localizations.dart';
import 'journal_controller.dart';
import 'widgets/entry_feedback.dart';

// A citation can outlive the local cache or refer to an entry written on another device.
final _cloudOriginal = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, id) async {
      final cloud = ref.watch(velaSupabaseProvider);
      if (cloud == null) return null;
      return cloud
          .from('journal_entries')
          .select('local_date_key,content,crisis_triggered')
          .eq('user_id', cloud.auth.currentUser!.id)
          .eq('id', id)
          .maybeSingle();
    });

class JournalDetailPage extends ConsumerWidget {
  const JournalDetailPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(journalProvider);
    final owner = ref.watch(velaSupabaseProvider)?.auth.currentUser?.id;
    final entry = entries.asData?.value
        .where(
          (e) =>
              e.id == id ||
              (owner != null && remoteJournalId(e.id, owner) == id),
        )
        .firstOrNull;
    final original = entry == null ? ref.watch(_cloudOriginal(id)) : null;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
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
                    context.canPop() ? context.pop() : context.go('/review'),
              ),
            ),
            if (entries.hasError)
              const JournalReadError()
            else if (entry == null && original!.isLoading)
              const LinearProgressIndicator()
            else if (entry == null && original!.hasError)
              TextButton(
                onPressed: () => ref.invalidate(_cloudOriginal(id)),
                child: Text('${l.syncFailure} ${l.retryJournal}'),
              )
            else if (entry == null) ...[
              if (original!.asData?.value case final row?) ...[
                Text(
                  DateFormat.yMMMd(l.localeName)
                      .format(DateTime.parse(row['local_date_key'])),
                  style: text.headlineLarge,
                ),
                const SizedBox(height: 24),
                SelectableText(row['content'], style: text.bodyLarge),
                if (row['crisis_triggered'] == false) _follow(context, id),
              ] else
                Text(l.missingEntry),
            ] else ...[
              Text(
                DateFormat.yMMMd(l.localeName)
                    .format(DateTime.parse(entry.localDateKey)),
                style: text.headlineLarge,
              ),
              if (entry.moods.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 12,
                    children: [
                      for (final mood in entry.moods)
                        Text(l.journalMood(mood.name), style: text.labelMedium),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              SelectableText(entry.content, style: text.bodyLarge),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              EntryFeedback(entry),
              if (!entry.crisisTriggered)
                _follow(
                  context,
                  owner == null ? id : remoteJournalId(entry.id, owner),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _follow(BuildContext context, String target) => OutlinedButton(
    onPressed: () => context.push('/companion/journal/$target'),
    child: Text(AppLocalizations.of(context).followUp),
  );
}
