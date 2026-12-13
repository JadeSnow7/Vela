import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/core/theme/theme_controller.dart';
import 'package:vela/core/theme/vela_theme.dart';
import 'package:vela/core/widgets/vela_chrome.dart';
import 'package:vela/features/explore/explore_page.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/past/past_page.dart';
import 'package:vela/features/tarot/presentation/widgets/tarot_card_widget.dart';

import 'onboarding_test_support.dart';

void main() {
  testWidgets('Explore first screen ends at the divider with iOS safe areas', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(402, 874);
    t.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    final dir = isolatedDirectory(), prefs = await openPreferences(dir);
    await ProfileRepository(prefs).save(beijingProfile());
    await pumpVela(t, prefs, locale: 'zh', journalDirectory: dir);
    await selectVelaTab(t, '探索');
    expect(
      t
          .widget<CustomScrollView>(
            find.descendant(
              of: find.byType(ExplorePage),
              matching: find.byType(CustomScrollView),
            ),
          )
          .paintOrder,
      SliverPaintOrder.lastIsTop,
    );
    final controller = ProviderScope.containerOf(
      t.element(find.byType(ExplorePage)),
    ).read(velaThemeProvider.notifier);
    for (final size in [
      const Size(402, 874),
      const Size(390, 844),
      const Size(430, 932),
    ]) {
      t.view.physicalSize = size;
      for (final style in VelaThemeStyle.values) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await controller.setStyle(style);
          await controller.setMode(mode);
          await t.pumpAndSettle();
          for (final label in ['单张牌', '三张牌']) {
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            final viewportBottom = t
                .getTopLeft(find.byType(CupertinoTabBar))
                .dy;
            final divider = find.descendant(
              of: find.byType(ExplorePage),
              matching: find.byType(VelaThemeDivider),
            );
            expect(t.getBottomLeft(divider).dy, lessThan(viewportBottom));
            expect(
              t.getTopLeft(find.text('明日微行动')).dy,
              greaterThanOrEqualTo(viewportBottom),
            );
          }
          await t.ensureVisible(find.text('明日微行动'));
          await t.pumpAndSettle();
          await t.tap(find.text('明日微行动'));
          await t.pumpAndSettle();
          final field = find.byType(TextField).last;
          await t.ensureVisible(field);
          await t.enterText(field, '明早出门散步');
          expect(t.widget<TextField>(field).controller!.text, '明早出门散步');
          await t.tap(find.text('明日微行动'));
          await t.pumpAndSettle();
          final scrollable = find
              .descendant(
                of: find.byType(ExplorePage),
                matching: find.byType(Scrollable),
              )
              .first;
          t.state<ScrollableState>(scrollable).position.jumpTo(0);
          await t.pumpAndSettle();
        }
      }
    }
  });
  testWidgets(
    'Review shares the themed header and keeps it inside the scroll',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      await selectVelaTab(t, 'Review');
      final page = find.byType(PastPage);
      final backdrop = find.descendant(
        of: page,
        matching: find.byType(VelaPageHeader),
      );
      expect(t.widget<VelaPageHeader>(backdrop).opacity, .5);
      expect(
        find.ancestor(of: backdrop, matching: find.byType(Scrollable)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: page, matching: find.byType(VelaSurfaceCard)),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'light tables use soft theme surfaces and dark tables retain night colors',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      await selectVelaTab(t, 'Explore');
      final controller = ProviderScope.containerOf(
        t.element(find.byType(ExplorePage)),
      ).read(velaThemeProvider.notifier);
      for (final style in VelaThemeStyle.values) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await controller.setStyle(style);
          await controller.setMode(mode);
          await t.pumpAndSettle();
          final colors = Theme.of(t.element(find.byType(TarotCardWidget).first))
              .colorScheme;
          expect(
            colors.brightness,
            mode == ThemeMode.light ? Brightness.light : Brightness.dark,
          );
          if (mode == ThemeMode.light) {
            expect(colors.surface.computeLuminance(), greaterThan(.5));
            for (final foreground in [
              colors.onSurfaceVariant,
              colors.primary,
            ]) {
              final luminances = [
                colors.surface.computeLuminance(),
                foreground.computeLuminance(),
              ]..sort();
              expect(
                (luminances.last + .05) / (luminances.first + .05),
                greaterThanOrEqualTo(4.5),
              );
            }
          } else {
            expect(colors, VelaTheme.nightFor(style).colorScheme);
          }
        }
      }
    },
  );
}
