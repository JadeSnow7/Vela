import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';
import '../journal/presentation/journal_controller.dart';
import '../tarot/data/tarot_repository.dart';
import '../tarot/domain/tarot_reading.dart';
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
    if (items.isEmpty) return Scaffold(body: EmptyState(l.pastEmpty));
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 24,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final item = items[index];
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
