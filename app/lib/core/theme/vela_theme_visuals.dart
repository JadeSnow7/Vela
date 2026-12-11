import 'package:material_ui/material_ui.dart';

import 'vela_assets.dart';
import 'vela_theme.dart';

enum VelaIconKind { home, quill, journal, compass, profile }

enum VelaIconStyle { monochrome, brushedGold, watercolor }

enum VelaButtonStyle {
  classic,
  manuscript,
  archivalPill,
  gardenPill,
  glassPill,
}

enum VelaCardStyle { classic, manuscript, archival, scrapbook, glass }

enum VelaBackdropStyle {
  paperMountain,
  moonlightBotanical,
  starryArch,
  gardenGreenhouse,
  lunarAir,
}

@immutable
class VelaThemeVisuals extends ThemeExtension<VelaThemeVisuals> {
  const VelaThemeVisuals._(
    this.style, {
    this.iconStyle = VelaIconStyle.monochrome,
    this.buttonStyle = VelaButtonStyle.classic,
    this.cardStyle = VelaCardStyle.classic,
    this.backdropStyle = VelaBackdropStyle.paperMountain,
    this.miniCardAsset = VelaAssets.bgCardTarotBack,
    this.pageGradient,
    this.accentRibbon,
  });

  final VelaThemeStyle style;
  final VelaIconStyle iconStyle;
  final VelaButtonStyle buttonStyle;
  final VelaCardStyle cardStyle;
  final VelaBackdropStyle backdropStyle;
  final String miniCardAsset;
  final List<Color>? pageGradient;
  final Color? accentRibbon;
  bool get useVineDivider => style == VelaThemeStyle.wishGarden;

  static VelaThemeVisuals of(BuildContext context) =>
      Theme.of(context).extension<VelaThemeVisuals>()!;

  factory VelaThemeVisuals.forStyle(
    VelaThemeStyle style,
    Brightness brightness,
  ) {
    final dark = brightness == Brightness.dark;
    return switch (style) {
      VelaThemeStyle.celadonPaper ||
      VelaThemeStyle.pineInk => VelaThemeVisuals._(style),
      VelaThemeStyle.moonlightManuscript => VelaThemeVisuals._(
        style,
        buttonStyle: VelaButtonStyle.manuscript,
        cardStyle: VelaCardStyle.manuscript,
        backdropStyle: VelaBackdropStyle.moonlightBotanical,
        miniCardAsset: VelaAssets.moonlightMiniCard,
        accentRibbon: const Color(0xFFC1B396),
      ),
      VelaThemeStyle.starryArchive => VelaThemeVisuals._(
        style,
        iconStyle: dark ? VelaIconStyle.brushedGold : VelaIconStyle.monochrome,
        buttonStyle: VelaButtonStyle.archivalPill,
        cardStyle: VelaCardStyle.archival,
        backdropStyle: VelaBackdropStyle.starryArch,
        miniCardAsset: VelaAssets.starryMiniCard,
        accentRibbon: dark ? const Color(0xFFAF9461) : const Color(0xFF765E36),
      ),
      VelaThemeStyle.wishGarden => VelaThemeVisuals._(
        style,
        iconStyle: VelaIconStyle.watercolor,
        buttonStyle: VelaButtonStyle.gardenPill,
        cardStyle: VelaCardStyle.scrapbook,
        backdropStyle: VelaBackdropStyle.gardenGreenhouse,
        miniCardAsset: VelaAssets.gardenMiniCard,
        accentRibbon: const Color(0xFFE3AFAB),
      ),
      VelaThemeStyle.lunarLensAir => VelaThemeVisuals._(
        style,
        buttonStyle: VelaButtonStyle.glassPill,
        cardStyle: VelaCardStyle.glass,
        backdropStyle: VelaBackdropStyle.lunarAir,
        miniCardAsset: VelaAssets.lunarAirMiniCard,
        pageGradient: dark
            ? const [Color(0xFF161C34), Color(0xFF0E1324)]
            : const [Color(0xFFEAEDFB), Color(0xFFD3D9F4)],
      ),
    };
  }

  @override
  VelaThemeVisuals copyWith({
    VelaIconStyle? iconStyle,
    VelaButtonStyle? buttonStyle,
    VelaCardStyle? cardStyle,
    VelaBackdropStyle? backdropStyle,
    String? miniCardAsset,
    List<Color>? pageGradient,
    Color? accentRibbon,
  }) => VelaThemeVisuals._(
    style,
    iconStyle: iconStyle ?? this.iconStyle,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    backdropStyle: backdropStyle ?? this.backdropStyle,
    miniCardAsset: miniCardAsset ?? this.miniCardAsset,
    pageGradient: pageGradient ?? this.pageGradient,
    accentRibbon: accentRibbon ?? this.accentRibbon,
  );

  // Switch the artwork and its matching materials together during a theme change.
  @override
  VelaThemeVisuals lerp(VelaThemeVisuals? other, double t) =>
      t < .5 || other == null ? this : other;
}
