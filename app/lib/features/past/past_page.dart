import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/vela_assets.dart';
import '../../core/theme/vela_theme_visuals.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import '../journal/domain/journal_entry.dart';
import '../journal/presentation/journal_controller.dart';
import '../journal/presentation/widgets/entry_feedback.dart';
import '../report/weekly_page.dart';
import '../arc/arc_controller.dart';
import '../arc/arc_labels.dart';
import '../arc/arc_models.dart';
import '../tarot/data/tarot_repository.dart';
import '../tarot/domain/tarot_reading.dart';

class PastPage extends ConsumerWidget {
  const PastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        const VelaPageBackdrop(showHeader: false),
        _content(context, ref),
      ],
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final arcs = ref.watch(arcStateProvider);
    final journal = ref.watch(journalProvider);
    if (journal.hasError) {
      return const SafeArea(child: Center(child: JournalReadError()));
    }
    final entries = journal.requireValue;
    final history = ref.watch(tarotHistoryProvider);
    if (history.hasError) {
      return SafeArea(
        child: Center(
          child: TextButton(
            onPressed: () => ref.invalidate(tarotHistoryProvider),
            child: Text('${l.syncFailure} ${l.retryJournal}'),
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
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }
    final week = ReportWeek(DateTime.now());
    final overview = ref.watch(weekOverviewProvider(week.endKey));
    final draws = (history.value ?? [])
        .where(
          (r) =>
              !r.crisis && week.contains(journalDateKey(r.created.toLocal())),
        )
        .length;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final text = theme.textTheme;
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              const Positioned.fill(child: VelaPageHeader(opacity: .5)),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(inset, 24, inset, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.weekOverview,
                              style: text.headlineLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: l.openProfile,
                            onPressed: () => context.push('/profile-card'),
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surface,
                            ),
                            icon: const VelaThemeIcon(
                              kind: VelaIconKind.profile,
                              active: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      VelaSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (overview.hasError)
                              TextButton(
                                onPressed: () => ref.invalidate(
                                  weekOverviewProvider(week.endKey),
                                ),
                                child: Text(
                                  '${l.syncFailure} ${l.retryJournal}',
                                ),
                              )
                            else if (history.isLoading || overview.isLoading)
                              const LinearProgressIndicator()
                            else ...[
                              Text(
                                l.weekCounts(overview.requireValue.days, draws),
                                style: text.titleLarge,
                              ),
                              if (overview.requireValue.summary
                                  case final summary?)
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (arcs.archive.isNotEmpty ||
                          arcs.issue == 'cache' ||
                          arcs.issue == 'sync') ...[
                        Text(l.arcArchive, style: text.titleLarge),
                        if (arcs.issue == 'cache' || arcs.issue == 'sync')
                          TextButton(
                            onPressed: ref
                                .read(arcStateProvider.notifier)
                                .refresh,
                            child: Text(
                              '${arcErrorLabel(l, arcs.issue)} ${l.retryJournal}',
                            ),
                          ),
                        for (final arc in arcs.archive)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(arc.topic),
                            subtitle: Text(
                              '${arc.status == ArcStatus.completed ? l.arcCompleted : l.arcShelved} · ${DateFormat.yMMMd(l.localeName).format(arc.closedAt!.toLocal())}',
                            ),
                            onTap: () => context.push('/arc/${arc.id}'),
                          ),
                      ],
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: EmptyState(l.pastEmpty),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(inset, 0, inset, 24),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final item = items[index];
              if (item.draw case final draw?) {
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: Image.asset(
                    VelaAssets.iconMoon(night: dark),
                    width: 24,
                    height: 24,
                    color: colors.primary,
                    colorBlendMode: BlendMode.srcIn,
                    excludeFromSemantics: true,
                  ),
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
                      if (!draw.crisis && draw.question.isNotEmpty)
                        draw.question,
                    ].join(' · '),
                  ),
                  onTap: () => context.push(
                    draw.crisis
                        ? '/crisis-support'
                        : '/tarot/reading/${draw.id}',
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
                        entry.moods
                            .map((m) => l.journalMood(m.name))
                            .join(' · '),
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
      ],
    );
  }
}
