import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/core/theme/vela_theme.dart';

double contrast(Color a, Color b) {
  final [hi, lo] = [a.computeLuminance(), b.computeLuminance()]
    ..sort((x, y) => y.compareTo(x));
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final themes = {
    'light': VelaTheme.light,
    'dark': VelaTheme.dark,
    'night': VelaTheme.night,
  };

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    final c = theme.colorScheme;
    test('$name: text pairs meet 4.5:1', () {
      expect(contrast(c.onSurface, c.surface), greaterThanOrEqualTo(4.5));
      expect(
        contrast(c.onSurfaceVariant, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(c.onSurface, c.surfaceContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      expect(contrast(c.error, c.surface), greaterThanOrEqualTo(4.5));
    });

    test('$name: control outline meets 3:1', () {
      expect(contrast(c.outline, c.surface), greaterThanOrEqualTo(3));
    });
  }
}
