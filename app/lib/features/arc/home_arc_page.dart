import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/date_heading.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/presentation/onboarding_controller.dart';
import 'arc_controller.dart';
import 'arc_labels.dart';

class HomeArcPage extends ConsumerWidget {
  const HomeArcPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arcStateProvider),
        arc = state.active,
        l = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider),
        text = Theme.of(context).textTheme;
    final question = state.turns[arc?.id]?.lastOrNull?.payload?.question;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VelaPageBackdrop(showHeader: true),
          SafeArea(
            child: RefreshIndicator(
              onRefresh: ref.read(arcStateProvider.notifier).refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
                  32,
                  MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
                  24,
                ),
                children: [
                  DateHeading(DateTime.now()),
                  const SizedBox(height: 24),
                  VelaSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.issue != null) ...[
                          Text(
                            arcErrorLabel(l, state.issue),
                            style: text.labelMedium,
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (arc == null) ...[
                          if (state.issue != 'cache') ...[
                            Text(l.arcIntro, style: text.titleLarge),
                            const SizedBox(height: 16),
                            VelaPrimaryButton(
                              label: l.arcStart,
                              onPressed: () => context.push('/arc/new'),
                            ),
                          ],
                        ] else ...[
                          Text(arc.topic, style: text.titleLarge),
                          Text(
                            '${arc.step + 1} / 4 · ${arcStepLabel(l, arc.step + 1)}',
                            style: text.labelMedium,
                          ),
                          if (state.waiting)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                arcWaitLabel(l, arc, state.eligibleAt!),
                              ),
                            ),
                          if (question != null) ...[
                            const SizedBox(height: 12),
                            Text(l.arcPrevious, style: text.labelMedium),
                            Text(question),
                          ],
                          const SizedBox(height: 16),
                          if (state.waiting) ...[
                            OutlinedButton(
                              onPressed: () => context.push('/arc/${arc.id}'),
                              child: Text(l.arcView),
                            ),
                            TextButton(
                              onPressed: () => context.push('/journal/new'),
                              child: Text(l.arcJournal),
                            ),
                          ] else
                            VelaPrimaryButton(
                              label: l.arcContinue,
                              onPressed: () => context.push('/arc/${arc.id}'),
                            ),
                        ],
                        if (state.issue == 'sync' || state.issue == 'cache')
                          TextButton(
                            onPressed: ref
                                .read(arcStateProvider.notifier)
                                .refresh,
                            child: Text(l.retryJournal),
                          ),
                      ],
                    ),
                  ),
                  if (profile != null) VisionSection(profile.vision90Days),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
