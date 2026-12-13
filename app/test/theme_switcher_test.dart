import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:vela/features/tarot/presentation/tarot_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vela/core/theme/theme_controller.dart';
import 'package:vela/core/widgets/vela_chrome.dart';
import 'package:vela/features/tarot/presentation/widgets/tarot_card_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunar/lunar.dart';
import 'package:vela/core/theme/vela_assets.dart';
import 'package:vela/core/theme/vela_theme_visuals.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/core/theme/vela_theme.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/explore/explore_page.dart';
import 'package:vela/l10n/app_localizations.dart';

import 'onboarding_test_support.dart';

void main() {
  for (final style in VelaThemeStyle.values) {
    testWidgets('light ${style.name} keeps global chrome on Explore', (
      t,
    ) async {
      final dir = isolatedDirectory();
      final prefs = await openPreferences(dir);
      await prefs.setString('vela.theme_mode', ThemeMode.light.name);
      await prefs.setString('vela.theme_style', style.name);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      final tab = find.byType(CupertinoTabBar);
      final shellOverlay = find.ancestor(
        of: tab,
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );

      Future<void> selectTab(String label) async {
        await t.tap(find.descendant(of: tab, matching: find.text(label)));
        await t.pumpAndSettle();
      }

      void expectShellOverlay(SystemUiOverlayStyle style) {
        expect(
          t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(shellOverlay).value,
          style,
        );
      }

      void expectPalette(ColorScheme colors) {
        final bar = t.widget<CupertinoTabBar>(tab);
        expect(bar.backgroundColor, colors.surface);
        expect(bar.activeColor, colors.primary);
        expect(bar.inactiveColor, colors.onSurfaceVariant);
        expect(
          bar.border?.top,
          BorderSide(color: colors.outlineVariant, width: .5),
        );
      }

      expectPalette(VelaTheme.lightFor(style).colorScheme);
      expect(
        t
            .widget<Image>(
              find.descendant(
                of: tab,
                matching: imageWithAsset(VelaAssets.iconStarburst()),
              ),
            )
            .color,
        VelaTheme.lightFor(style).colorScheme.primary,
      );
      await selectTab('Record');
      final l = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l.moonRhythmHeading), findsOneWidget);
      final phase = 1 + (Lunar.fromDate(DateTime.now()).getDay() - 1) * 7 ~/ 30;
      for (var i = 1; i <= 7; i++) {
        final moon = imageWithAsset(VelaAssets.moonPhase(i));
        final opacity = t.widget<Opacity>(
          find.ancestor(of: moon, matching: find.byType(Opacity)).first,
        );
        expect(opacity.opacity, i == phase ? 1 : .42);
      }
      if (style == VelaThemeStyle.wishGarden) {
        expectOriginalImage(t, VelaAssets.gardenIcQuill, 1);
        expectOriginalImage(t, VelaAssets.gardenIcCompass, .58);
      }
      if (style == VelaThemeStyle.starryArchive) {
        expect(
          t
              .widget<Image>(imageWithAsset(VelaAssets.iconQuill()))
              .colorBlendMode,
          BlendMode.srcIn,
        );
      }
      await selectTab('Explore');
      expect(find.byType(ExplorePage), findsOneWidget);
      if (style == VelaThemeStyle.starryArchive) {
        expect(imageWithAsset(VelaAssets.starryIcCompass), findsNothing);
      }
      expectPalette(VelaTheme.lightFor(style).colorScheme);
      expectShellOverlay(SystemUiOverlayStyle.dark);
      final overlay = find.ancestor(
        of: find.byType(ExplorePage),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(
        t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(overlay).value,
        SystemUiOverlayStyle.dark,
      );
      for (final label in ['Home', 'Record', 'Review']) {
        await selectTab('Explore');
        await selectTab(label);
        expectPalette(VelaTheme.lightFor(style).colorScheme);
        expectShellOverlay(SystemUiOverlayStyle.dark);
      }
    });
  }
  for (final style in VelaThemeStyle.values) {
    testWidgets(
      'dark ${style.name} marks the selected destination on all four tabs',
      (t) async {
        final dir = isolatedDirectory(), prefs = await openPreferences(dir);
        await prefs.setString('vela.theme_mode', ThemeMode.dark.name);
        await prefs.setString('vela.theme_style', style.name);
        await ProfileRepository(prefs).save(beijingProfile());
        await pumpVela(t, prefs, journalDirectory: dir);
        final bar = find.byType(CupertinoTabBar);
        for (final (index, label) in [
          'Home',
          'Record',
          'Review',
          'Explore',
        ].indexed) {
          await selectVelaTab(t, label);
          final colors = VelaTheme.darkFor(style).colorScheme;
          final widget = t.widget<CupertinoTabBar>(bar);
          expect(widget.currentIndex, index);
          expect(widget.backgroundColor, colors.surface);
          expect(widget.activeColor, colors.primary);
          expect(widget.inactiveColor, colors.onSurfaceVariant);
          expect(
            t
                .widget<Image>(
                  find.descendant(
                    of: bar,
                    matching: imageWithAsset(
                      VelaAssets.iconStarburst(night: true),
                    ),
                  ),
                )
                .color,
            index == 0 ? colors.primary : colors.onSurfaceVariant,
          );
        }
      },
    );
  }
  testWidgets(
    'Explore keeps its question and revealed cards through every theme and appearance',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      await selectVelaTab(t, 'Explore');
      await t.enterText(find.byType(TextField).first, 'Which step can I take?');
      final cards = find.byType(TarotCardWidget);
      await t.ensureVisible(cards.first);
      await t.tap(cards.first);
      await t.pumpAndSettle();
      final draw = t.widget<TarotCardWidget>(cards.first).draw;
      final controller = ProviderScope.containerOf(
        t.element(find.byType(ExplorePage)),
      ).read(velaThemeProvider.notifier);
      for (final style in VelaThemeStyle.values) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await controller.setStyle(style);
          await controller.setMode(mode);
          await t.pumpAndSettle();
          final current = t.widget<TarotCardWidget>(cards.first);
          expect(current.draw.card.id, draw.card.id);
          expect(current.draw.reversed, draw.reversed);
          expect(current.revealed, isTrue);
          expect(
            t.widget<TextField>(find.byType(TextField).first).controller!.text,
            'Which step can I take?',
          );
          expect(
            Theme.of(t.element(cards.first)).brightness,
            mode == ThemeMode.light ? Brightness.light : Brightness.dark,
          );
          if (mode == ThemeMode.dark) {
            expect(
              Theme.of(t.element(cards.first)).colorScheme,
              VelaTheme.nightFor(style).colorScheme,
            );
          }
          final global = mode == ThemeMode.light
              ? VelaTheme.lightFor(style)
              : VelaTheme.darkFor(style);
          expect(
            Theme.of(t.element(find.byType(VelaPrimaryButton).last))
                .colorScheme,
            global.colorScheme,
          );
          expect(
            t
                .widget<VelaPrimaryButton>(find.byType(VelaPrimaryButton).last)
                .onPressed,
            isNotNull,
          );
        }
      }
    },
  );

  testWidgets(
    'partially revealed three-card spread survives theme and appearance switches',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      await selectVelaTab(t, 'Explore');
      await t.enterText(
        find.byType(TextField).first,
        'Which direction matters?',
      );
      await t.tap(find.text('Three cards'));
      await t.pumpAndSettle();
      final cards = find.byType(TarotCardWidget);
      await t.ensureVisible(cards.at(1));
      await t.pumpAndSettle();
      await t.tap(cards.at(1));
      await t.pumpAndSettle();
      final original = t
          .widgetList<TarotCardWidget>(cards)
          .map((w) => w.draw)
          .toList();
      final controller = ProviderScope.containerOf(t.element(cards.first))
          .read(velaThemeProvider.notifier);
      for (final style in VelaThemeStyle.values) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await controller.setStyle(style);
          await controller.setMode(mode);
          await t.pumpAndSettle();
          final current = t.widgetList<TarotCardWidget>(cards).toList();
          expect(current.length, 3);
          for (var i = 0; i < 3; i++) {
            expect(current[i].draw.card.id, original[i].card.id);
            expect(current[i].draw.reversed, original[i].reversed);
            expect(current[i].revealed, i == 1);
          }
          expect(
            t.widget<TextField>(find.byType(TextField).first).controller!.text,
            'Which direction matters?',
          );
          expect(
            t
                .widget<VelaPrimaryButton>(find.byType(VelaPrimaryButton).last)
                .onPressed,
            isNull,
          );
        }
      }
      await t.ensureVisible(find.text('Reveal all'));
      await t.pumpAndSettle();
      await t.tap(find.text('Reveal all'));
      await t.pumpAndSettle();
      expect(
        t.widgetList<TarotCardWidget>(cards).every((w) => w.revealed),
        isTrue,
      );
      expect(
        t
            .widget<VelaPrimaryButton>(find.byType(VelaPrimaryButton).last)
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('Chinese spread controls share one row at 390px in every theme', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final dir = isolatedDirectory(), prefs = await openPreferences(dir);
    await ProfileRepository(prefs).save(beijingProfile());
    await pumpVela(t, prefs, locale: 'zh', journalDirectory: dir);
    await selectVelaTab(t, '探索');
    final controller = ProviderScope.containerOf(
      t.element(find.byType(ExplorePage)),
    ).read(velaThemeProvider.notifier);
    final l = lookupAppLocalizations(const Locale('zh'));
    for (final style in VelaThemeStyle.values) {
      await controller.setStyle(style);
      await t.pumpAndSettle();
      final one = t.getCenter(find.text(l.singleSpread)).dy;
      expect(t.getCenter(find.text(l.threeSpread)).dy, closeTo(one, 1));
      expect(t.getCenter(find.text(l.shuffleCards)).dy, closeTo(one, 1));
    }
  });

  for (final style in VelaThemeStyle.values) {
    testWidgets(
      'Explore ${style.name} fits 320px at 200% in both appearances',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(320, 844);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final dir = isolatedDirectory(), prefs = await openPreferences(dir);
        await prefs.setString('vela.theme_style', style.name);
        await ProfileRepository(prefs).save(beijingProfile());
        await pumpVela(t, prefs, journalDirectory: dir);
        await selectVelaTab(t, 'Explore');
        final controller = ProviderScope.containerOf(
          t.element(find.byType(ExplorePage)),
        ).read(velaThemeProvider.notifier);
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await controller.setMode(mode);
          await t.pumpAndSettle();
          final button = find.byType(VelaPrimaryButton).last;
          expect(t.widget<VelaPrimaryButton>(button).onPressed, isNull);
          expect(
            t
                .widget<FilledButton>(
                  find.descendant(
                    of: button,
                    matching: find.byType(FilledButton),
                  ),
                )
                .onPressed,
            isNull,
          );
          await t.ensureVisible(find.text('Three cards'));
          await t.pumpAndSettle();
          await t.tap(find.text('Three cards'));
          await t.pumpAndSettle();
          expect(find.byType(TarotCardWidget), findsNWidgets(3));
          final l = lookupAppLocalizations(const Locale('en'));
          for (final label in [l.singleSpread, l.threeSpread]) {
            expectLabelFits(t, find.text(label));
          }
          await t.ensureVisible(find.text(l.revealAll));
          await t.pumpAndSettle();
          await t.tap(find.text(l.revealAll));
          await t.pumpAndSettle();
          for (var i = 0; i < 3; i++) {
            final label = find.descendant(
              of: find.byType(ChoiceChip),
              matching: find.text(slotLabel(l, i)),
            );
            expectLabelFits(t, label);
          }
          await t.ensureVisible(
            find.text(
              lookupAppLocalizations(const Locale('en')).tomorrowActions,
            ),
          );
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          await t.ensureVisible(
            find.text(lookupAppLocalizations(const Locale('en')).singleSpread),
          );
          await t.pumpAndSettle();
          await t.tap(
            find.text(lookupAppLocalizations(const Locale('en')).singleSpread),
          );
          await t.pumpAndSettle();
        }
      },
    );
  }
  testWidgets('Starry Archive uses original gold on a dark Today page', (
    t,
  ) async {
    final dir = isolatedDirectory();
    final prefs = await openPreferences(dir);
    await prefs.setString(
      'vela.theme_style',
      VelaThemeStyle.starryArchive.name,
    );
    await prefs.setString('vela.theme_mode', ThemeMode.dark.name);
    await ProfileRepository(prefs).save(beijingProfile());
    await pumpVela(t, prefs, journalDirectory: dir);
    await selectVelaTab(t, 'Record');
    expectOriginalImage(t, VelaAssets.starryIcQuill, 1);
    expectOriginalImage(t, VelaAssets.starryIcCompass, .52);
    expectOriginalImage(t, VelaAssets.starryIcProfile, 1);
    expect(imageWithAsset(VelaAssets.starryArchMoonHeader), findsOneWidget);
  });

  testWidgets('switches visual theme and appearance mode in profile settings', (
    tester,
  ) async {
    final directory = isolatedDirectory();
    final prefs = await openPreferences(directory);
    await ProfileRepository(prefs).save(beijingProfile());
    await pumpVela(tester, prefs, locale: 'zh', journalDirectory: directory);

    final l = lookupAppLocalizations(const Locale('zh'));
    await tester.tap(find.byTooltip(l.openProfile));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(l.themeSection),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l.themeSection), findsOneWidget);
    expect(find.text(l.themeStyleCeladon), findsOneWidget);
    expect(find.text(l.themeStylePineInk), findsOneWidget);
    expect(find.text(l.themeStyleStarry), findsOneWidget);

    await tester.ensureVisible(find.text(l.themeStylePineInk));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.themeStylePineInk));
    await tester.pumpAndSettle();
    expect(prefs.getString('vela.theme_style'), VelaThemeStyle.pineInk.name);

    for (final label in [
      l.themeStyleCeladon,
      l.themeStylePineInk,
      l.themeStyleStarry,
    ]) {
      final chip = find.widgetWithText(ChoiceChip, label);
      final widget = tester.widget<ChoiceChip>(chip);
      final check = find.descendant(
        of: chip,
        matching: find.byIcon(Icons.check),
      );
      expect(widget.showCheckmark, isFalse);
      expect(widget.selected, label == l.themeStylePineInk);
      if (widget.selected) {
        expect(check, findsOneWidget);
        expect(
          tester.getRect(check).left,
          greaterThan(tester.getRect(find.text(label)).right),
        );
        final dots = find.descendant(
          of: chip,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).shape == BoxShape.circle,
          ),
        );
        expect(dots, findsNWidgets(2));
        expect(
          tester.getRect(dots.last).right,
          lessThan(tester.getRect(find.text(label)).left),
        );
      } else {
        expect(check, findsNothing);
      }
    }

    for (final (style, label) in [
      (VelaThemeStyle.moonlightManuscript, l.themeStyleMoonlight),
      (VelaThemeStyle.starryArchive, l.themeStyleStarry),
      (VelaThemeStyle.wishGarden, l.themeStyleGarden),
      (VelaThemeStyle.lunarLensAir, l.themeStyleLunarAir),
      (VelaThemeStyle.celadonPaper, l.themeStyleCeladon),
      (VelaThemeStyle.pineInk, l.themeStylePineInk),
    ]) {
      final name = find.text(label);
      await tester.ensureVisible(name);
      await tester.pumpAndSettle();
      await tester.tap(name);
      await tester.pumpAndSettle();
      expect(VelaThemeVisuals.of(tester.element(name)).style, style);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
            .selected,
        isTrue,
      );
      await prefs.reload();
      expect(prefs.getString('vela.theme_style'), style.name);
    }

    await tester.ensureVisible(find.text(l.themeModeDark));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.themeModeDark));
    await tester.pumpAndSettle();
    expect(prefs.getString('vela.theme_mode'), ThemeMode.dark.name);
  });
  for (final style in VelaThemeStyle.values) {
    testWidgets('${style.name} Today and profile fit 320px at 200%', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 740);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final dir = isolatedDirectory();
      final prefs = await openPreferences(dir);
      await prefs.setString('vela.theme_style', style.name);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      final l = lookupAppLocalizations(const Locale('en'));
      await t.scrollUntilVisible(
        find.text(l.visionHeading),
        210,
        scrollable: find.byType(Scrollable).first,
      );
      expect(t.takeException(), isNull);
      await t.scrollUntilVisible(
        find.byTooltip(l.openProfile),
        -210,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(l.openProfile).hitTestable());
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text(l.themeModeDark),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(l.themeStyleLunarAir), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}

Finder imageWithAsset(String path) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName == path,
);

void expectOriginalImage(WidgetTester tester, String path, double opacity) {
  final finder = imageWithAsset(path);
  final image = tester.widget<Image>(finder);
  expect(image.color, isNull);
  expect(image.colorBlendMode, isNull);
  expect(
    tester
        .widget<Opacity>(
          find.ancestor(of: finder, matching: find.byType(Opacity)).first,
        )
        .opacity,
    opacity,
  );
}

void expectLabelFits(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(paragraph.didExceedMaxLines, isFalse);
  final length = paragraph.text.toPlainText().length;
  final last = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: length - 1, extentOffset: length),
  );
  expect(last, isNotEmpty);
  expect(last.last.bottom, lessThanOrEqualTo(paragraph.size.height + .1));
}
