import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/vela_theme_visuals.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import 'explore_tool.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), theme = Theme.of(context);
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: VelaPageBackdrop(showHeader: false)),
          CustomScrollView(
            // Header artwork can extend under the input card, which stays on top.
            paintOrder: SliverPaintOrder.lastIsTop,
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 245,
                      child: VelaPageHeader(),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(inset, 24, inset, 24),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.tabExplore,
                                style: theme.textTheme.headlineLarge,
                              ),
                            ),
                            IconButton(
                              tooltip: l.openProfile,
                              onPressed: () => context.push('/profile-card'),
                              style: IconButton.styleFrom(
                                backgroundColor: theme.colorScheme.surface,
                              ),
                              icon: const VelaThemeIcon(
                                kind: VelaIconKind.profile,
                                active: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverLayoutBuilder(
                builder: (context, constraints) => SliverPadding(
                  padding: EdgeInsets.fromLTRB(inset, 0, inset, 24),
                  sliver: SliverToBoxAdapter(
                    child: ConstrainedBox(
                      // The measured header determines the first-screen boundary.
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.viewportMainAxisExtent -
                                    constraints.precedingScrollExtent -
                                    16)
                                .clamp(0, double.infinity),
                      ),
                      child: exploreTools.single.build(),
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
