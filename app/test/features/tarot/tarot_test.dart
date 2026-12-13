import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/core/theme/vela_assets.dart';
import 'package:vela/core/theme/vela_theme.dart';
import 'package:vela/core/theme/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/tarot/data/tarot_repository.dart';
import 'package:vela/features/tarot/domain/tarot_deck.dart';
import 'package:vela/features/tarot/presentation/widgets/tarot_card_widget.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../onboarding_test_support.dart';
import '../journal/journal_test.dart' show tap;

Future<Directory> openTable(WidgetTester t) async {
  final dir = isolatedDirectory(), prefs = await openPreferences(dir);
  await ProfileRepository(prefs).save(beijingProfile());
  await pumpVela(t, prefs, journalDirectory: dir);
  await tap(t, find.text('Explore'));
  return dir;
}

void main() {
  test('78 unique bilingual cards have distinct concise upright and reversed meanings', () {
    expect(tarotDeck.length, 78);
    expect(cardsById.length, 78);
    for (final lang in ['en', 'zh']) {
      final l = lookupAppLocalizations(Locale(lang));
      expect(tarotDeck.map((c) => c.name(l)).toSet().length, 78);
      for (final c in tarotDeck) {
        expect(c.name(l), isNotEmpty);
        expect(c.meaning(l, false), isNot(c.meaning(l, true)));
        for (final reversed in [false, true]) {
          final meaning = c.meaning(l, reversed);
          expect(meaning, isNotEmpty);
          expect(
            RegExp('[.!?。！？]+').allMatches(meaning).length,
            lessThanOrEqualTo(2),
          );
        }
      }
    }
  });
  test('painted front leaves the frame margins free of gold lines', () async {
    final recorder = ui.PictureRecorder();
    const TarotPainter(
      'wands_1',
      Color(0xffff0000),
    ).paint(Canvas(recorder), const Size(200, 300));
    final picture = recorder.endRecording();
    final image = await picture.toImage(200, 300);
    final pixels = (await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!;
    var strongestRed = 0;
    for (var y = 0; y < 300; y++) {
      for (var x = 0; x < 200; x++) {
        if (x >= 16 && x < 184 && y >= 14 && y < 286) continue;
        final offset = (y * 200 + x) * 4;
        strongestRed = math.max(
          strongestRed,
          pixels.getUint8(offset) - pixels.getUint8(offset + 2),
        );
      }
    }
    expect(strongestRed, 0);
    image.dispose();
    picture.dispose();
  });
  testWidgets('mountain mist stays at the foot of the draw table', (t) async {
    await openTable(t);
    final mist = find.image(const AssetImage(VelaAssets.bgTarotMountainMist));
    expect(mist, findsNothing);
    final controller = ProviderScope.containerOf(
      t.element(find.byType(TarotCardWidget).first),
    ).read(velaThemeProvider.notifier);
    await controller.setMode(ThemeMode.dark);
    await t.pumpAndSettle();
    final position = t.widget<Positioned>(
      find.ancestor(of: mist, matching: find.byType(Positioned)).first,
    );
    expect(position.bottom, 0);
    expect(position.top, isNull);
    expect(
      find.ancestor(of: mist, matching: find.byType(ShaderMask)),
      findsOneWidget,
    );
  });
  testWidgets('actual card backs remain symmetric in every theme', (t) async {
    await openTable(t);
    final cards = find.byType(TarotCardWidget);
    final controller = ProviderScope.containerOf(t.element(cards.first))
        .read(velaThemeProvider.notifier);
    for (final style in VelaThemeStyle.values) {
      await controller.setStyle(style);
      await t.pumpAndSettle();
      final painted = find.descendant(
        of: cards.first,
        matching: find.byType(CustomPaint),
      );
      final painter = t
          .widgetList<CustomPaint>(painted)
          .map((w) => w.painter)
          .whereType<TarotPainter>()
          .single;
      expect(painter.id, isNull);
      final colors = VelaTheme.darkColors(style);
      expect(painter.background, colors.surfaceContainer);
      expect(painter.brass, colors.primary);
      final edge = Color.alphaBlend(
        painter.brass.withValues(alpha: .9),
        painter.background,
      );
      final luminances = [
        edge.computeLuminance(),
        painter.background.computeLuminance(),
      ]..sort();
      expect(
        (luminances.last + .05) / (luminances.first + .05),
        greaterThanOrEqualTo(3),
      );
      final meanDifference = await t.runAsync(() async {
        final rec = ui.PictureRecorder();
        painter.paint(Canvas(rec), const Size(200, 300));
        final picture = rec.endRecording();
        final img = await picture.toImage(200, 300);
        final pixels = (await img.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        var total = 0;
        for (var i = 0; i < 200 * 300; i++) {
          for (var channel = 0; channel < 3; channel++) {
            total +=
                (pixels.getUint8(i * 4 + channel) -
                        pixels.getUint8((200 * 300 - i - 1) * 4 + channel))
                    .abs();
          }
        }
        img.dispose();
        picture.dispose();
        return total / (200 * 300 * 3);
      });
      expect(meanDifference, lessThan(1.0));
    }
  });
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'draw, reveal, read, shuffle and persist at width $width and 200%',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 844);
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final dir = await openTable(t);
        final cards = find.byType(TarotCardWidget);
        await tap(t, cards.first);
        expect((await TarotRepository(dir).history()).single.cards.length, 1);
        await t.drag(find.byType(CustomScrollView), const Offset(0, 1100));
        await t.pumpAndSettle();
        await tap(t, find.text('Three cards'));
        await tap(t, cards.at(1));
        expect(t.widget<TarotCardWidget>(cards.at(1)).revealed, true);
        expect(t.widget<TarotCardWidget>(cards.first).revealed, false);
        await tap(t, find.text('Reveal all'));
        expect(
          t.widgetList<TarotCardWidget>(cards).every((c) => c.revealed),
          true,
        );
        await tap(t, find.text('Read all three with my journal'));
        expect(
          find.text('Connect to the cloud service to read with your journal.'),
          findsOneWidget,
        );
        expect(find.text('Retry'), findsOneWidget);
        await t.pageBack();
        await t.pumpAndSettle();
        await t.drag(find.byType(CustomScrollView), const Offset(0, 1400));
        await t.pumpAndSettle();
        await tap(t, find.text('Shuffle again'));
        expect(
          t.widgetList<TarotCardWidget>(cards).every((c) => !c.revealed),
          true,
        );
        await tap(t, find.text('Review'));
        expect((await TarotRepository(dir).history()).length, 2);
        expect(t.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'reduced motion reveals immediately and high risk opens support',
    (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await openTable(t);
      final card = find.byType(TarotCardWidget);
      final back = find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter is TarotPainter &&
              (w.painter! as TarotPainter).id == null,
        ),
      );
      expect(back, findsOneWidget);
      await t.tap(card);
      await t.pump();
      expect(back, findsNothing);
      expect(
        find.descendant(
          of: card,
          matching: find.image(const AssetImage(VelaAssets.bgCardTarotFrame)),
        ),
        findsOneWidget,
      );
      final transforms = t.widgetList<Transform>(
        find.descendant(of: card, matching: find.byType(Transform)),
      );
      expect(
        transforms.first.transform.entry(0, 0),
        closeTo(math.cos(0), 1e-8),
      );
      await tap(t, find.text('Shuffle again'));
      await t.enterText(find.byType(TextField).first, 'I want to kill myself');
      await tap(t, card);
      expect(find.text('Read with my journal'), findsNothing);
      expect(
        find.text(lookupAppLocalizations(const Locale('en')).crisisHeading),
        findsOneWidget,
      );
      expect(find.text('Unlock readings'), findsNothing);
    },
  );
}
