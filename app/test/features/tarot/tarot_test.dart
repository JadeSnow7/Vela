import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
  await tap(t, find.text('Tomorrow'));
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
  test('rendered card back has 180 degree rotational symmetry', () async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    const TarotPainter(
      null,
      Color(0xffd6bc8b),
    ).paint(canvas, const Size(200, 300));
    final picture = rec.endRecording();
    final img = await picture.toImage(200, 300);
    final pixels = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    var total = 0;
    for (var i = 0; i < 200 * 300; i++) {
      total +=
          (pixels.getUint8(i * 4) - pixels.getUint8((200 * 300 - i - 1) * 4))
              .abs();
    }
    expect(total / (200 * 300), lessThan(1.0));
    img.dispose();
    picture.dispose();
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
        await t.drag(find.byType(ListView), const Offset(0, 1100));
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
        await t.drag(find.byType(ListView), const Offset(0, 1400));
        await t.pumpAndSettle();
        await tap(t, find.text('Shuffle again'));
        expect(
          t.widgetList<TarotCardWidget>(cards).every((c) => !c.revealed),
          true,
        );
        await tap(t, find.text('Past'));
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
      await t.tap(card);
      await t.pump();
      final painted = t.widget<CustomPaint>(
        find.descendant(
          of: card,
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is TarotPainter,
          ),
        ),
      );
      expect((painted.painter as TarotPainter).id, isNotNull);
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
