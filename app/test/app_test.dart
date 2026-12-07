import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/app.dart';

Future<void> pumpApp(WidgetTester tester, Locale locale) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(const ProviderScope(child: VelaApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on Today and switches tabs', (tester) async {
    await pumpApp(tester, const Locale('en'));

    expect(
      find.text(DateTime.now().day.toString().padLeft(2, '0')),
      findsOneWidget,
    );

    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('Your entries will appear here.'), findsOneWidget);

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(
      find.text('When a decision weighs on you, draw a card here.'),
      findsOneWidget,
    );
  });

  testWidgets('shows Chinese tab labels for zh locale', (tester) async {
    await pumpApp(tester, const Locale('zh'));

    expect(find.text('往日'), findsOneWidget);
    expect(find.text('今日'), findsOneWidget);
    expect(find.text('明日'), findsOneWidget);
  });
}
