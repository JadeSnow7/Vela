import 'package:flutter_test/flutter_test.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';

import 'onboarding_test_support.dart';

Future<void> pumpApp(WidgetTester tester, String locale) async {
  final directory = isolatedDirectory();
  final prefs = await openPreferences(directory);
  await ProfileRepository(prefs).save(beijingProfile());
  await pumpVela(tester, prefs, locale: locale, journalDirectory: directory);
}

void main() {
  testWidgets('opens on Home and switches tabs', (tester) async {
    await pumpApp(tester, 'en');

    expect(
      find.text(DateTime.now().day.toString().padLeft(2, '0')),
      findsOneWidget,
    );

    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Your entries will appear here.'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Shuffle again'), findsOneWidget);
  });

  testWidgets('shows Chinese tab labels for zh locale', (tester) async {
    await pumpApp(tester, 'zh');

    expect(find.text('首页'), findsOneWidget);
    expect(find.text('回顾'), findsOneWidget);
    expect(find.text('记录'), findsOneWidget);
    expect(find.text('探索'), findsOneWidget);
  });
  testWidgets('new installation opens onboarding', (tester) async {
    await pumpVela(tester, await openPreferences(isolatedDirectory()));
    expect(find.text('Your birth details'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });
}
