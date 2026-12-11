import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/core/theme/vela_theme.dart';
import 'package:vela/core/widgets/vela_chrome.dart';

double contrast(Color a, Color b) {
  final [hi, lo] = [a.computeLuminance(), b.computeLuminance()]
    ..sort((x, y) => y.compareTo(x));
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final style in VelaThemeStyle.values) {
    final themes = {
      '${style.name}.light': VelaTheme.lightFor(style),
      '${style.name}.dark': VelaTheme.darkFor(style),
      '${style.name}.night': VelaTheme.nightFor(style),
    };

    for (final MapEntry(key: name, value: theme) in themes.entries) {
      final c = theme.colorScheme;
      test('$name: text pairs meet 4.5:1', () {
        expect(contrast(c.primary, c.surface), greaterThanOrEqualTo(4.5));
        expect(contrast(c.onSurface, c.surface), greaterThanOrEqualTo(4.5));
        expect(
          contrast(c.onSurfaceVariant, c.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.onSurface, c.surfaceContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.onSurfaceVariant, c.surfaceContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.onSecondaryContainer, c.secondaryContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
        expect(contrast(c.error, c.surface), greaterThanOrEqualTo(4.5));
      });

      test('$name: control outline meets 3:1', () {
        expect(
          contrast(c.outline, c.surfaceContainer),
          greaterThanOrEqualTo(3),
        );
        expect(contrast(c.outline, c.surface), greaterThanOrEqualTo(3));
      });
    }
  }
  testWidgets('large date stays readable over the dark botanical artwork', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 740);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final theme = VelaTheme.darkFor(VelaThemeStyle.moonlightManuscript);
    final boundaryKey = GlobalKey();
    await t.pumpWidget(
      MaterialApp(
        theme: theme,
        home: RepaintBoundary(
          key: boundaryKey,
          child: const VelaPageBackdrop(showHeader: true),
        ),
      ),
    );
    final context = t.element(find.byType(VelaPageBackdrop));
    final assets = t
        .widgetList<Image>(find.byType(Image))
        .map((image) => image.image)
        .toList();
    await t.runAsync(
      () => Future.wait(assets.map((p) => precacheImage(p, context))),
    );
    await t.pumpAndSettle();
    final boundary = t.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final minimum = await t.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final rgba = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        var minimum = double.infinity;
        // Below the two-line-height date, a long month and weekday may span the width.
        for (var y = 152; y < 212; y++) {
          for (var x = 16; x < 304; x++) {
            final offset = (y * image.width + x) * 4;
            final paper = Color.fromARGB(
              255,
              rgba.getUint8(offset),
              rgba.getUint8(offset + 1),
              rgba.getUint8(offset + 2),
            );
            minimum = math.min(
              minimum,
              contrast(theme.colorScheme.onSurfaceVariant, paper),
            );
          }
        }
        return minimum;
      } finally {
        image.dispose();
      }
    });
    expect(minimum, greaterThanOrEqualTo(4.5));
  });
}
