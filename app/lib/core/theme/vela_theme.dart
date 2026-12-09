import 'package:material_ui/material_ui.dart';

import '../../features/bazi/bazi_models.dart';
import 'vela_theme_visuals.dart';

enum VelaThemeStyle {
  celadonPaper,
  pineInk,
  moonlightManuscript,
  starryArchive,
  wishGarden,
  lunarLensAir,
}

abstract final class VelaTheme {
  static const elementColors = {
    WuXing.wood: Color(0xFF6F8776),
    WuXing.fire: Color(0xFFB86B55),
    WuXing.earth: Color(0xFFA88E6D),
    WuXing.metal: Color(0xFFBFC5CC),
    WuXing.water: Color(0xFF4E677D),
  };

  // MARK: - Default (Celadon Paper / 静谧青玉)
  static final light = lightFor(VelaThemeStyle.celadonPaper);
  static final dark = darkFor(VelaThemeStyle.celadonPaper);
  static final night = nightFor(VelaThemeStyle.celadonPaper);

  static ThemeData lightFor(VelaThemeStyle style) =>
      _build(style, _lightColors(style));

  static ColorScheme _lightColors(VelaThemeStyle style) => switch (style) {
    VelaThemeStyle.celadonPaper => const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFF4F0E8),
      surfaceContainer: Color(0xFFEAE4D7),
      onSurface: Color(0xFF232824),
      onSurfaceVariant: Color(0xFF55605A),
      primary: Color(0xFF334D42),
      onPrimary: Color(0xFFF4F0E8),
      secondary: Color(0xFF334D42),
      onSecondary: Color(0xFFF4F0E8),
      secondaryContainer: Color(0xFFE0E7DF),
      onSecondaryContainer: Color(0xFF334D42),
      outline: Color(0xFF777C72),
      outlineVariant: Color(0xFFCACABF),
      error: Color(0xFF943E32),
      onError: Color(0xFFF4F0E8),
    ),
    VelaThemeStyle.pineInk => const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFFBF9F5),
      surfaceContainer: Color(0xFFF2EFE9),
      onSurface: Color(0xFF1C1D1B),
      onSurfaceVariant: Color(0xFF5A5B56),
      primary: Color(0xFF9E4735),
      onPrimary: Color(0xFFFBF9F5),
      secondary: Color(0xFF9E4735),
      onSecondary: Color(0xFFFBF9F5),
      secondaryContainer: Color(0xFFF2E2DD),
      onSecondaryContainer: Color(0xFF7A3223),
      outline: Color(0xFF7D7B74),
      outlineVariant: Color(0xFFD6D2C9),
      error: Color(0xFF943E32),
      onError: Color(0xFFFBF9F5),
    ),
    VelaThemeStyle.moonlightManuscript => const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFF6F1E7),
      surfaceContainer: Color(0xFFEDE6D8),
      onSurface: Color(0xFF252320),
      onSurfaceVariant: Color(0xFF59554E),
      primary: Color(0xFF475B4D),
      onPrimary: Color(0xFFF6F1E7),
      secondary: Color(0xFF475B4D),
      onSecondary: Color(0xFFF6F1E7),
      secondaryContainer: Color(0xFFE0E7DF),
      onSecondaryContainer: Color(0xFF2F4034),
      outline: Color(0xFF757168),
      outlineVariant: Color(0xFFCCC5B8),
      error: Color(0xFF943E32),
      onError: Color(0xFFF6F1E7),
    ),
    VelaThemeStyle.starryArchive => const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFF4EDE0),
      surfaceContainer: Color(0xFFEAE0CE),
      onSurface: Color(0xFF1A202E),
      onSurfaceVariant: Color(0xFF4D576C),
      primary: Color(0xFF24395C),
      onPrimary: Color(0xFFF4EDE0),
      secondary: Color(0xFF24395C),
      onSecondary: Color(0xFFF4EDE0),
      secondaryContainer: Color(0xFFDCE3F0),
      onSecondaryContainer: Color(0xFF1B2D4A),
      outline: Color(0xFF727A8A),
      outlineVariant: Color(0xFFC9C4B8),
      error: Color(0xFF943E32),
      onError: Color(0xFFF4EDE0),
    ),
    VelaThemeStyle.wishGarden => const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFFAF5EA),
      surfaceContainer: Color(0xFFF1E9DA),
      onSurface: Color(0xFF2A2721),
      onSurfaceVariant: Color(0xFF5A5449),
      primary: Color(0xFF4B6745),
      onPrimary: Color(0xFFFAF5EA),
      secondary: Color(0xFF4B6745),
      onSecondary: Color(0xFFFAF5EA),
      secondaryContainer: Color(0xFFE3ECDF),
      onSecondaryContainer: Color(0xFF2F462B),
      outline: Color(0xFF787366),
      outlineVariant: Color(0xFFD6CEBE),
      error: Color(0xFF943E32),
      onError: Color(0xFFFAF5EA),
    ),
    VelaThemeStyle.lunarLensAir => const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFE5E8F8),
      surfaceContainer: Color(0xFFEFF1FC),
      onSurface: Color(0xFF1F2840),
      onSurfaceVariant: Color(0xFF4A5676),
      primary: Color(0xFF3B4D73),
      onPrimary: Color(0xFFF5F7FF),
      secondary: Color(0xFF3B4D73),
      onSecondary: Color(0xFFF5F7FF),
      secondaryContainer: Color(0xFFD3DAF4),
      onSecondaryContainer: Color(0xFF1F2D4D),
      outline: Color(0xFF697593),
      outlineVariant: Color(0xFFC5CCE8),
      error: Color(0xFF943E32),
      onError: Color(0xFFF5F7FF),
    ),
  };

  static ThemeData darkFor(VelaThemeStyle style) =>
      _build(style, _darkColors(style));

  static ColorScheme _darkColors(VelaThemeStyle style) => switch (style) {
    VelaThemeStyle.celadonPaper => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF1A1C19),
      surfaceContainer: Color(0xFF242823),
      onSurface: Color(0xFFECE7DC),
      onSurfaceVariant: Color(0xFFA7AEA6),
      primary: Color(0xFF9DBCAA),
      onPrimary: Color(0xFF1A1C19),
      secondary: Color(0xFF9DBCAA),
      onSecondary: Color(0xFF1A1C19),
      secondaryContainer: Color(0xFF2C3B33),
      onSecondaryContainer: Color(0xFFCFE0D4),
      outline: Color(0xFF6F766D),
      outlineVariant: Color(0xFF343832),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF1A1C19),
    ),
    VelaThemeStyle.pineInk => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF191715),
      surfaceContainer: Color(0xFF24211E),
      onSurface: Color(0xFFF0EBE3),
      onSurfaceVariant: Color(0xFFB0A99F),
      primary: Color(0xFFE09786),
      onPrimary: Color(0xFF191715),
      secondary: Color(0xFFE09786),
      onSecondary: Color(0xFF191715),
      secondaryContainer: Color(0xFF3A2722),
      onSecondaryContainer: Color(0xFFF3CFC6),
      outline: Color(0xFF7A736A),
      outlineVariant: Color(0xFF36312C),
      error: Color(0xFFE8A092),
      onError: Color(0xFF191715),
    ),
    VelaThemeStyle.moonlightManuscript => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF191815),
      surfaceContainer: Color(0xFF23211C),
      onSurface: Color(0xFFEFEAE0),
      onSurfaceVariant: Color(0xFFAEA89C),
      primary: Color(0xFFA5BAA9),
      onPrimary: Color(0xFF191815),
      secondary: Color(0xFFA5BAA9),
      onSecondary: Color(0xFF191815),
      secondaryContainer: Color(0xFF2C382F),
      onSecondaryContainer: Color(0xFFDCE9DB),
      outline: Color(0xFF827E73),
      outlineVariant: Color(0xFF3B3A32),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF191815),
    ),
    VelaThemeStyle.starryArchive => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF0B132B),
      surfaceContainer: Color(0xFF141C38),
      onSurface: Color(0xFFEFEBE1),
      onSurfaceVariant: Color(0xFFA9B3C8),
      primary: Color(0xFFD6BC8B),
      onPrimary: Color(0xFF0B132B),
      secondary: Color(0xFFD6BC8B),
      onSecondary: Color(0xFF0B132B),
      secondaryContainer: Color(0xFF212E4D),
      onSecondaryContainer: Color(0xFFF0E3C6),
      outline: Color(0xFF74819B),
      outlineVariant: Color(0xFF2A344D),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF0B132B),
    ),
    VelaThemeStyle.wishGarden => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF171B15),
      surfaceContainer: Color(0xFF21271E),
      onSurface: Color(0xFFF0ECE2),
      onSurfaceVariant: Color(0xFFAAA79C),
      primary: Color(0xFFA4C29A),
      onPrimary: Color(0xFF171B15),
      secondary: Color(0xFFA4C29A),
      onSecondary: Color(0xFF171B15),
      secondaryContainer: Color(0xFF2B3827),
      onSecondaryContainer: Color(0xFFDBE8D5),
      outline: Color(0xFF828676),
      outlineVariant: Color(0xFF3B4035),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF171B15),
    ),
    VelaThemeStyle.lunarLensAir => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF12172A),
      surfaceContainer: Color(0xFF1B223B),
      onSurface: Color(0xFFEDF0FA),
      onSurfaceVariant: Color(0xFFA7B2CE),
      primary: Color(0xFFB8C7F5),
      onPrimary: Color(0xFF12172A),
      secondary: Color(0xFFB8C7F5),
      onSecondary: Color(0xFF12172A),
      secondaryContainer: Color(0xFF253052),
      onSecondaryContainer: Color(0xFFE2E9FF),
      outline: Color(0xFF8090B3),
      outlineVariant: Color(0xFF35405E),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF12172A),
    ),
  };

  static ThemeData nightFor(VelaThemeStyle style) =>
      _build(style, _nightColors(style));

  static ColorScheme _nightColors(VelaThemeStyle style) => switch (style) {
    VelaThemeStyle.celadonPaper => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF0C0E14),
      surfaceContainer: Color(0xFF141821),
      onSurface: Color(0xFFE6E4DC),
      onSurfaceVariant: Color(0xFFA8B0AB),
      primary: Color(0xFFD6BC8B),
      onPrimary: Color(0xFF0C0E14),
      secondary: Color(0xFFD6BC8B),
      onSecondary: Color(0xFF0C0E14),
      outline: Color(0xFF727B83),
      outlineVariant: Color(0xFF262B35),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF0C0E14),
    ),
    VelaThemeStyle.pineInk => const ColorScheme(
      brightness: Brightness.dark,
      surface: Color(0xFF141210),
      surfaceContainer: Color(0xFF1F1C19),
      onSurface: Color(0xFFEDE6DA),
      onSurfaceVariant: Color(0xFFB3ABA0),
      primary: Color(0xFFD4B483),
      onPrimary: Color(0xFF141210),
      secondary: Color(0xFFD4B483),
      onSecondary: Color(0xFF141210),
      outline: Color(0xFF7D756A),
      outlineVariant: Color(0xFF2E2924),
      error: Color(0xFFE39A8C),
      onError: Color(0xFF141210),
    ),
    VelaThemeStyle.moonlightManuscript => _nightFromDark(
      style,
      surface: const Color(0xFF101311),
      card: const Color(0xFF191E1B),
      primary: const Color(0xFFD4BC8B),
    ),
    VelaThemeStyle.starryArchive => _darkColors(style),
    VelaThemeStyle.wishGarden => _nightFromDark(
      style,
      surface: const Color(0xFF101612),
      card: const Color(0xFF18211B),
      primary: const Color(0xFFD6BE8E),
    ),
    VelaThemeStyle.lunarLensAir => _nightFromDark(
      style,
      surface: const Color(0xFF0D1224),
      card: const Color(0xFF161E38),
      primary: const Color(0xFFCBD7FA),
    ),
  };

  /// Preview swatch colors (paper surface, primary accent, night surface) for the theme picker.
  static ({Color paper, Color accent, Color night}) previewSwatches(
    VelaThemeStyle style,
  ) {
    final light = _lightColors(style);
    return (
      paper: light.surface,
      accent: light.primary,
      night: _nightColors(style).surface,
    );
  }

  static const serif = 'Baskerville';

  static ColorScheme _nightFromDark(
    VelaThemeStyle style, {
    required Color surface,
    required Color card,
    required Color primary,
  }) => _darkColors(style).copyWith(
    surface: surface,
    surfaceContainer: card,
    primary: primary,
    secondary: primary,
    onPrimary: surface,
    onSecondary: surface,
  );

  static ThemeData _build(VelaThemeStyle pack, ColorScheme colors) {
    TextStyle style(
      double size,
      double lineHeight, {
      FontWeight weight = FontWeight.w400,
      bool serif = false,
    }) => TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: colors.onSurface,
      fontFamily: serif ? VelaTheme.serif : null,
    );

    return ThemeData(
      colorScheme: colors,
      extensions: [VelaThemeVisuals.forStyle(pack, colors.brightness)],
      scaffoldBackgroundColor: colors.surface,
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: colors.surface),
      textTheme: TextTheme(
        displayMedium: style(56, 60, serif: true),
        headlineLarge: style(30, 40, serif: true),
        titleLarge: style(22, 32, serif: true),
        bodyLarge: style(17, 26),
        labelLarge: style(17, 26, weight: FontWeight.w500),
        labelMedium: style(14, 20).copyWith(
          color: colors.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
