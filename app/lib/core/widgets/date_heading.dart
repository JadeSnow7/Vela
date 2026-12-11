import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../theme/vela_assets.dart';
import '../theme/vela_theme_visuals.dart';
import 'vela_chrome.dart';

class DateHeading extends StatelessWidget {
  const DateHeading(this.now, {super.key});
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        locale = l.localeName,
        theme = Theme.of(context),
        colors = theme.colorScheme,
        text = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
              style: IconButton.styleFrom(backgroundColor: colors.surface),
              icon: const VelaThemeIcon(
                kind: VelaIconKind.profile,
                active: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat.MMMM(locale).addPattern('EEEE', ' · ').format(now),
          style: text.labelMedium,
        ),
      ],
    );
  }
}

class VisionSection extends StatelessWidget {
  const VisionSection(this.vision, {super.key});
  final String vision;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        theme = Theme.of(context),
        colors = theme.colorScheme,
        text = theme.textTheme,
        visuals = VelaThemeVisuals.of(context);
    final dark = colors.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  color: colors.primary.withValues(alpha: 0.55),
                  colorBlendMode: BlendMode.srcIn,
                  excludeFromSemantics: true,
                ),
        ),
        const SizedBox(height: 12),
        Text(l.visionHeading, style: text.labelMedium),
        const SizedBox(height: 8),
        Text(vision, style: text.titleLarge),
      ],
    );
  }
}
