import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter/services.dart';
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
    testWidgets('light ${style.name} uses night chrome only on Explore', (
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
        expectOriginalImage(t, VelaAssets.starryIcCompass, 1);
        expectOriginalImage(t, VelaAssets.starryIcJournal, .52);
      }
      expectPalette(VelaTheme.nightFor(style).colorScheme);
      expectShellOverlay(SystemUiOverlayStyle.light);
      final overlay = find.descendant(
        of: find.byType(ExplorePage),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(
        t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(overlay).value,
        SystemUiOverlayStyle.light,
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
          final colors =
              (index == 3
                      ? VelaTheme.nightFor(style)
                      : VelaTheme.darkFor(style))
                  .colorScheme;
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
