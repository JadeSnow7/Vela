import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/theme/vela_assets.dart';
import '../../core/theme/vela_theme.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';

class ThemeSettingsSection extends ConsumerWidget {
  const ThemeSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final themeState = ref.watch(velaThemeProvider);
    final controller = ref.read(velaThemeProvider.notifier);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    String styleLabel(VelaThemeStyle style) => switch (style) {
      VelaThemeStyle.celadonPaper => l.themeStyleCeladon,
      VelaThemeStyle.pineInk => l.themeStylePineInk,
      VelaThemeStyle.moonlightManuscript => l.themeStyleMoonlight,
      VelaThemeStyle.wishGarden => l.themeStyleGarden,
      VelaThemeStyle.lunarLensAir => l.themeStyleLunarAir,
      VelaThemeStyle.starryArchive => l.themeStyleStarry,
    };

    String modeLabel(ThemeMode mode) => switch (mode) {
      ThemeMode.system => l.themeModeSystem,
      ThemeMode.light => l.themeModeLight,
      ThemeMode.dark => l.themeModeDark,
    };

    return VelaSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                VelaAssets.iconStarburst(
                  night: colors.brightness == Brightness.dark,
                ),
                width: 20,
                height: 20,
                color: colors.primary,
                colorBlendMode: BlendMode.srcIn,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(l.themeSection, style: text.titleLarge)),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.themeStyleLabel, style: text.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final style in VelaThemeStyle.values)
                _ThemeStyleChip(
                  label: styleLabel(style),
                  selected: themeState.style == style,
                  swatches: VelaTheme.previewSwatches(style),
                  onSelected: () => controller.setStyle(style),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.themeModeLabel, style: text.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in const [
                ThemeMode.system,
                ThemeMode.light,
                ThemeMode.dark,
              ])
                ChoiceChip(
                  label: Text(modeLabel(mode)),
                  selected: themeState.mode == mode,
                  onSelected: (_) => controller.setMode(mode),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeStyleChip extends StatelessWidget {
  const _ThemeStyleChip({
    required this.label,
    required this.selected,
    required this.swatches,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ({Color paper, Color accent, Color night}) swatches;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: colors.secondaryContainer,
      side: BorderSide(color: selected ? colors.primary : colors.outline),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SwatchDot(swatches.paper, border: colors.outlineVariant),
          _SwatchDot(swatches.accent, border: colors.outlineVariant),
          const SizedBox(width: 6),
          Flexible(child: Text(label)),
          if (selected) ...[
            const SizedBox(width: 8),
            Icon(Icons.check, size: 16, color: colors.onSecondaryContainer),
          ],
        ],
      ),
    );
  }
}

class _SwatchDot extends StatelessWidget {
  const _SwatchDot(this.color, {required this.border});

  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    margin: const EdgeInsets.only(right: 2),
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: border, width: 0.6),
    ),
  );
}
