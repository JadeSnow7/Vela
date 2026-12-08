import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';
import '../journal/presentation/journal_controller.dart';
import '../tarot/data/tarot_repository.dart';
import '../tarot/domain/tarot_reading.dart';
import '../report/weekly_page.dart';
import '../journal/domain/journal_entry.dart';
import '../journal/presentation/widgets/entry_feedback.dart';

class PastPage extends ConsumerWidget {
  const PastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final journal = ref.watch(journalProvider);
    if (journal.hasError) {
      return const Scaffold(
        body: SafeArea(child: Center(child: JournalReadError())),
      );
    }
    final entries = journal.requireValue;
    final history = ref.watch(tarotHistoryProvider);
    if (history.hasError) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: TextButton(
              onPressed: () => ref.invalidate(tarotHistoryProvider),
              child: Text('${l.syncFailure} ${l.retryJournal}'),
            ),
          ),
        ),
      );
    }
    final items = <({DateTime at, String id, TarotReading? draw})>[
      for (final entry in entries)
        (at: entry.createdAtUtc, id: entry.id, draw: null),
      for (final draw in history.asData?.value ?? <TarotReading>[])
        (at: draw.created, id: draw.id, draw: draw),
    ]..sort((a, b) => b.at.compareTo(a.at));
    if (items.isEmpty && history.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final week = ReportWeek(DateTime.now());
    final overview = ref.watch(weekOverviewProvider(week.endKey));
    final draws = (history.value ?? [])
        .where(
          (r) =>
              !r.crisis && week.contains(journalDateKey(r.created.toLocal())),
        )
        .length;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 24,
          ),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.weekOverview, style: text.headlineLarge),
                  const SizedBox(height: 8),
                  if (overview.hasError)
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(weekOverviewProvider(week.endKey)),
                      child: Text('${l.syncFailure} ${l.retryJournal}'),
                    )
                  else if (history.isLoading || overview.isLoading)
                    const LinearProgressIndicator()
                  else ...[
                    Text(
                      l.weekCounts(overview.requireValue.days, draws),
                      style: text.titleLarge,
                    ),
                    if (overview.requireValue.summary case final summary?)
                      Text(
                        summary,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                  TextButton(
                    onPressed: () => context.push('/report/weekly'),
                    child: Text(l.viewWeekly),
                  ),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: EmptyState(l.pastEmpty),
                    ),
                ],
              );
            }
            final item = items[index - 1];
            if (item.draw case final draw?) {
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                leading: const Icon(Icons.style_outlined),
                title: Text(
                  draw.crisis
                      ? l.crisisHeading
                      : draw.cards.map((c) => c.card.name(l)).join(' · '),
                  style: text.titleLarge,
                ),
                subtitle: Text(
                  [
                    DateFormat.yMMMd(l.localeName)
                        .format(draw.created.toLocal()),
                    if (!draw.crisis && draw.question.isNotEmpty) draw.question,
                  ].join(' · '),
                ),
                onTap: () => context.push(
                  draw.crisis ? '/crisis-support' : '/tarot/reading/${draw.id}',
                ),
              );
            }
            final entry = entries.firstWhere((e) => e.id == item.id);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              onTap: () => context.push('/journal/${entry.id}'),
              title: Text(
                DateFormat.yMMMd(l.localeName)
                    .format(DateTime.parse(entry.localDateKey)),
                style: text.titleLarge,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.moods.isNotEmpty)
                    Text(
                      entry.moods.map((m) => l.journalMood(m.name)).join(' · '),
                      style: text.labelMedium,
                    ),
                  Text(
                    entry.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
