import 'package:material_ui/material_ui.dart';

import '../../features/bazi/bazi_models.dart';

abstract final class VelaTheme {
  static const elementColors = {
    WuXing.wood: Color(0xFF6F8776),
    WuXing.fire: Color(0xFFB86B55),
    WuXing.earth: Color(0xFFA88E6D),
    WuXing.metal: Color(0xFFBFC5CC),
    WuXing.water: Color(0xFF4E677D),
  };
  static final light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      surface: Color(0xFFF4F0E8),
      surfaceContainer: Color(0xFFE0E7DF),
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
  );

  static final dark = _build(
    const ColorScheme(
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
  );

  static final night = _build(
    const ColorScheme(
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
  );

  static const serif = 'Baskerville';

  static ThemeData _build(ColorScheme colors) {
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
