import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/date_heading.dart';

import 'package:lunar/lunar.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/vela_assets.dart';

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
    final now = DateTime.now();
    final theme = Theme.of(context);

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
                        DateHeading(now),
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
                        if (profile != null)
                          VisionSection(profile.vision90Days),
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
