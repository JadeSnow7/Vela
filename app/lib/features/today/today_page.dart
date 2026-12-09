import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lunar/lunar.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../core/theme/vela_assets.dart';
import '../../core/theme/vela_theme.dart';
import '../../core/theme/vela_theme_visuals.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import '../journal/domain/journal_entry.dart';
import '../journal/presentation/journal_controller.dart';
import '../journal/presentation/widgets/entry_feedback.dart';
import '../onboarding/presentation/onboarding_controller.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final visuals = VelaThemeVisuals.of(context);
    final text = theme.textTheme;
    final l = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider);
    final journal = ref.watch(journalProvider);
    final entry = journal.asData?.value
        .where((e) => e.localDateKey == journalDateKey(now))
        .firstOrNull;
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: VelaPageBackdrop(showHeader: true),
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 32, inset, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat('dd', locale).format(now),
                                style: text.displayMedium,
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
                        const SizedBox(height: 4),
                        Text(
                          DateFormat.MMMM(locale)
                              .addPattern('EEEE', ' · ')
                              .format(now),
                          style: text.labelMedium,
                        ),
                        const SizedBox(height: 24),
                        VelaSurfaceCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (journal.hasError)
                                const JournalReadError()
                              else if (entry == null) ...[
                                Text(l.journalPrompt, style: text.bodyLarge),
                                const SizedBox(height: 12),
                                VelaPrimaryButton(
                                  label: l.writeEntry,
                                  onPressed: () => context.push('/journal/new'),
                                ),
                              ] else ...[
                                EntryFeedback(entry, key: ValueKey(entry.id)),
                                TextButton(
                                  onPressed: () =>
                                      context.push('/journal/${entry.id}'),
                                  child: Text(l.viewEntry),
                                ),
                                OutlinedButton(
                                  onPressed: () => context.push('/journal/new'),
                                  child: Text(l.writeAnother),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _MoonRhythm(now: now),
                        if (entry?.crisisTriggered != true) ...[
                          const SizedBox(height: 20),
                          _InsightCard(
                            onTap: () {
                              unawaited(
                                ref
                                    .read(velaAnalyticsProvider)
                                    .todayInsightOpened(),
                              );
                              context.go('/tomorrow');
                            },
                          ),
                        ],
                        if (profile != null) ...[
                          const SizedBox(height: 28),
                          Center(
                            child: visuals.useVineDivider
                                ? Image.asset(
                                    VelaAssets.gardenDividerVine,
                                    height: 22,
                                    excludeFromSemantics: true,
                                  )
                                : Image.asset(
                                    dark
                                        ? VelaAssets.dividerNightGold
                                        : VelaAssets.dividerPaperOrnate,
                                    height: 16,
                                    color: colors.primary.withValues(
                                      alpha: 0.55,
                                    ),
                                    colorBlendMode: BlendMode.srcIn,
                                    excludeFromSemantics: true,
                                  ),
                          ),
                          const SizedBox(height: 12),
                          Text(l.visionHeading, style: text.labelMedium),
                          const SizedBox(height: 8),
                          Text(profile.vision90Days, style: text.titleLarge),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoonRhythm extends StatelessWidget {
  const _MoonRhythm({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final day = Lunar.fromDate(now).getDay();
    final phase = 1 + ((day - 1) * 7 ~/ 30);
    return Semantics(
      label: l.moonRhythmHeading,
      value: l.moonRhythmPosition(phase),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.moonRhythmHeading, style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 1; i <= 7; i++)
                Expanded(
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      padding: const EdgeInsets.all(4),
                      decoration: i == phase
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.surface,
                              border: Border.all(color: c.primary, width: 2),
                            )
                          : null,
                      child: Opacity(
                        opacity: i == phase ? 1 : .42,
                        child: Image.asset(
                          VelaAssets.moonPhase(
                            i,
                            night: c.brightness == Brightness.dark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = VelaThemeVisuals.of(context);
    final garden = visuals.style == VelaThemeStyle.wishGarden;
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Semantics(
      button: true,
      child: VelaSurfaceCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: garden
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 72,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: c.shadow.withValues(alpha: .18),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Image.asset(
                visuals.miniCardAsset,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.todayInsightTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    l.todayInsightSubtitle,
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Column(
              children: [
                if (garden)
                  Image.asset(
                    VelaAssets.gardenWishCloud,
                    width: 36,
                    height: 32,
                    excludeFromSemantics: true,
                  ),
                Icon(Icons.chevron_right, color: c.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
