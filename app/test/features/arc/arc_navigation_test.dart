import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/tarot/presentation/widgets/tarot_card_widget.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../onboarding_test_support.dart';
import '../journal/journal_test.dart' show tap;

void main() {
  testWidgets(
    'four branches preserve the revealed tarot card and its question',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      await ProfileRepository(prefs).save(beijingProfile());
      await pumpVela(t, prefs, journalDirectory: dir);
      final l = lookupAppLocalizations(const Locale('en'));
      final bar = find.byType(CupertinoTabBar);
      expect(t.widget<CupertinoTabBar>(bar).items.map((i) => i.label), [
        l.tabHome,
        l.tabRecord,
        l.tabReview,
        l.tabExplore,
      ]);
      expect(t.widget<CupertinoTabBar>(bar).currentIndex, 0);
      await selectVelaTab(t, l.tabExplore);
      const question = 'What can I notice on my next walk?';
      await t.enterText(find.byType(TextField).first, question);
      await tap(t, find.byType(TarotCardWidget).first);
      final original = t.widget<TarotCardWidget>(
        find.byType(TarotCardWidget).first,
      );
      expect(original.revealed, true);
      for (final (index, label) in [
        l.tabRecord,
        l.tabReview,
        l.tabHome,
        l.tabExplore,
      ].indexed) {
        await selectVelaTab(t, label);
        expect(
          t.widget<CupertinoTabBar>(bar).currentIndex,
          [1, 2, 0, 3][index],
        );
      }
      final restored = t.widget<TarotCardWidget>(
        find.byType(TarotCardWidget).first,
      );
      expect(restored.revealed, true);
      expect(restored.draw.card.id, original.draw.card.id);
      expect(
        t.widget<TextField>(find.byType(TextField).first).controller!.text,
        question,
      );
    },
  );
}
