import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/theme/vela_assets.dart';
import '../../core/theme/vela_theme.dart';
import '../../core/theme/vela_theme_visuals.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import 'explore_tool.dart';

class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(velaThemeProvider);
    return Theme(
      data: VelaTheme.nightFor(themeState.style),
      child: Builder(
        builder: (context) {
          final l = AppLocalizations.of(context),
              theme = Theme.of(context),
              text = theme.textTheme;

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.72,
                        child: Image.asset(
                          VelaAssets.bgTarotDeepSpace,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 220,
                    child: IgnorePointer(
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            Color(0x52ffffff),
                          ],
                          stops: [0, .38, .8],
                        ).createShader,
                        child: Image.asset(
                          VelaAssets.bgTarotMountainMist,
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomCenter,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width < 360
                            ? 16
                            : 24,
                        vertical: 12,
                      ),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.tabExplore,
                                style: text.headlineLarge,
                              ),
                            ),
                            IconButton(
                              tooltip: l.openProfile,
                              onPressed: () => context.push('/profile-card'),
                              icon: const VelaThemeIcon(
                                kind: VelaIconKind.profile,
                                active: true,
                              ),
                            ),
                          ],
                        ),
                        exploreTools.single.build(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
