import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/features/bazi/bazi.dart';
import 'package:vela/features/onboarding/data/birth_cities.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/onboarding/domain/bazi_profile_copy.dart';
import 'package:vela/features/onboarding/domain/user_profile.dart';
import 'package:vela/features/onboarding/presentation/widgets/chart_card_view.dart';
import 'package:vela/features/onboarding/presentation/widgets/chart_sheets.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../onboarding_test_support.dart';

Future<void> tapText(WidgetTester t, String value) async {
  final finder = find.text(value);
  if (finder.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      finder,
      240,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  test(
    'offline city search and every civil time zone calculate a real chart',
    () {
      expect(searchBirthCities('抚远').single.id, 'fuyuan');
      expect(searchBirthCities(' nEw yOrK ').single.id, 'new-york');
      expect(searchBirthCities('加拿大').map((c) => c.id), contains('toronto'));
      expect(searchBirthCities('jApAn').length, 2);
      expect(searchBirthCities('unknown city'), isEmpty);
      expect(birthCities.map((c) => c.id).toSet().length, birthCities.length);
      for (final c in birthCities) {
        final chart = BaziCalculator.calculate(
          BirthInput(
            year: 1995,
            month: 8,
            day: 15,
            hour: 10,
            minute: 30,
            timeZoneId: c.timeZoneId,
            longitude: c.longitude,
          ),
        );
        expect(
          chart.fiveElementCounts.values.reduce((a, b) => a + b),
          8,
          reason: c.id,
        );
      }
    },
  );

  test('all ten day stems and all five monthly relationships have distinct bilingual copy', () {
    final dates = [
      for (var month = 1; month <= 12; month++) DateTime.utc(2026, month, 16),
    ];
    final locales = [
      lookupAppLocalizations(const Locale('zh')),
      lookupAppLocalizations(const Locale('en')),
    ];
    // Columns follow the month element: wood, fire, earth, metal, water.
    const tones = {
      WuXing.wood: ['same', 'express', 'shape', 'pressure', 'support'],
      WuXing.fire: ['support', 'same', 'express', 'shape', 'pressure'],
      WuXing.earth: ['pressure', 'support', 'same', 'express', 'shape'],
      WuXing.metal: ['shape', 'pressure', 'support', 'same', 'express'],
      WuXing.water: ['express', 'shape', 'pressure', 'support', 'same'],
    };
    final stems = <String>{};
    for (var day = 1; day <= 10; day++) {
      final chart = BaziCalculator.calculate(
        BirthInput(
          year: 1995,
          month: 8,
          day: day,
          hour: 10,
          minute: 30,
          timeZoneId: 'Asia/Shanghai',
          longitude: 116.4074,
        ),
      );
      stems.add(chart.dayMaster);
      final monthly = <String>{};
      for (final date in dates) {
        final copy = BaziProfileCopy.forChart(chart, date);
        final month = BaziCalculator.flowMonthAt(date).zhiElement;
        expect(copy.monthToneId, tones[chart.dayMasterElement]![month.index]);
        monthly.add(copy.monthToneId);
        expect(copy.keywordIds.length, 3);
        for (final l in locales) {
          final words = copy.keywordIds.map(l.chartKeyword);
          expect(words.toSet().length, 3);
          for (final value in [...words, l.monthTone(copy.monthToneId)]) {
            expect(value.trim(), isNotEmpty);
            expect(value, isNot('—'));
          }
        }
      }
      expect(monthly, {'same', 'express', 'shape', 'pressure', 'support'});
    }
    expect(stems.length, 10);
  });

  test(
    'profile JSON survives opening a fresh disk store and clearing it',
    () async {
      final directory = isolatedDirectory();
      final p = beijingProfile();
      final writer = ProfileRepository(await openPreferences(directory));
      await writer.save(p);
      final reader = ProfileRepository(await openPreferences(directory));
      final read = reader.load()!;
      expect(read.toJson(), p.toJson());
      expect(read.calculateChart().hourPillar!.ganZhi, '丁巳');
      await reader.clear();
      expect(
        ProfileRepository(await openPreferences(directory)).load(),
        isNull,
      );
    },
  );

  testWidgets(
    'known time can be cleared, shared as date only and edited again',
    (t) async {
      final prefs = await openPreferences(isolatedDirectory());
      final repository = ProfileRepository(prefs);
      await repository.save(beijingProfile());
      await pumpVela(t, prefs);
      await t.tap(find.byTooltip('View my card'));
      await t.pumpAndSettle();
      await tapText(t, 'Edit profile');
      const unknown = 'I’m unsure of my birth time';
      await tapText(t, unknown);
      await tapText(t, unknown);
      expect(
        t
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
            .onPressed,
        isNull,
      );
      await tapText(t, unknown);
      await tapText(t, 'Continue');
      await tapText(t, 'Continue');
      await tapText(t, 'Create my card');
      await tapText(t, 'View details');
      expect(find.text('Three pillars'), findsOneWidget);
      expect(find.text('Hour'), findsNothing);
      expect(find.text('True solar time'), findsNothing);
      expect(
        find.text('Calculated by birth date without a specific birth time.'),
        findsOneWidget,
      );
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();
      await tapText(t, 'Save changes');
      final profile = repository.load()!;
      expect(profile.hasBirthTime, isFalse);
      final row = profile.toDatabaseRow();
      expect(
        row.containsKey('birth_hour') && row.containsKey('birth_minute'),
        isTrue,
      );
      expect(UserProfile.fromDatabaseRow(row).toJson(), profile.toJson());
      expect(
        () => UserProfile.fromDatabaseRow({...row, 'birth_minute': 30}),
        throwsArgumentError,
      );
      expect(
        () => UserProfile.fromJson({
          ...profile.toJson(),
          'birthHour': 24,
          'birthMinute': 0,
        }),
        throwsArgumentError,
      );
      await t.tap(find.byTooltip('View my card'));
      await t.pumpAndSettle();
      await tapText(t, 'Edit profile');
      expect(
        t
            .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, unknown),
            )
            .value,
        isTrue,
      );
      expect(find.text('Choose birth time'), findsNothing);
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [AppLocalizations.delegate],
          home: Scaffold(
            body: ChartCardText(
              profile: profile,
              chart: profile.calculateChart(),
              month: DateTime.utc(2026, 12),
              includeBirthDetails: true,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Beijing · 8/15/1995'), findsOneWidget);
    },
  );

  testWidgets('four steps, private preview, details, reload and edit', (
    t,
  ) async {
    final dir = isolatedDirectory();
    final prefs = await openPreferences(dir);
    await pumpVela(t, prefs);
    await tapText(t, 'Choose birth date');
    await tapText(t, 'Confirm');
    await tapText(t, 'Choose birth time');
    await tapText(t, 'Confirm');
    await tapText(t, 'Choose birth city');
    await t.enterText(find.byType(TextField), 'New York');
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListTile, 'New York'));
    await t.pumpAndSettle();
    await tapText(t, 'Continue');
    await t.enterText(
      find.byKey(const ValueKey('focus')),
      'Private reflection',
    );
    await tapText(t, 'Continue');
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await t.enterText(find.byType(TextField), 'Finish my sketchbook');
    await t.pump();
    await tapText(t, 'Create my card');
    expect(find.byType(ChartCardView), findsOneWidget);
    expect(ProfileRepository(prefs).load(), isNull);
    await tapText(t, 'Share card');
    final sheet = find.byType(ChartSharePreviewSheet);
    final card = find.descendant(
      of: sheet,
      matching: find.byType(ChartCardView),
    );
    expect(t.widget<ChartCardView>(card).includeBirthDetails, isFalse);
    for (final privateValue in [
      'New York',
      '12:00',
      '2000',
      'Private reflection',
    ]) {
      expect(
        find.descendant(of: sheet, matching: find.textContaining(privateValue)),
        findsNothing,
      );
    }
    expect(
      find.descendant(of: sheet, matching: find.text('Finish my sketchbook')),
      findsOneWidget,
    );
    final boundary = t.renderObject<RenderRepaintBoundary>(
      find.ancestor(of: card, matching: find.byType(RepaintBoundary)).first,
    );
    await t.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 3);
      try {
        expect(image.width / image.height, closeTo(.75, .002));
        expect(image.width, closeTo(boundary.size.width * 3, 1));
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        expect(bytes!.buffer.asUint8List().take(8), [
          137,
          80,
          78,
          71,
          13,
          10,
          26,
          10,
        ]);
      } finally {
        image.dispose();
      }
    });
    await t.tap(find.byType(CloseButton));
    await t.pumpAndSettle();
    await tapText(t, 'View details');
    expect(find.text('Four pillars'), findsOneWidget);
    for (final label in [
      'Year',
      'Month',
      'Day',
      'Hour',
      'True solar time',
      'Date correction',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await t.tap(find.byType(CloseButton));
    await t.pumpAndSettle();
    await tapText(t, 'Go to home');
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Finish my sketchbook'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    final fresh = await openPreferences(dir);
    final saved = ProfileRepository(fresh).load()!;
    expect(saved.realityAnswers, {'focus': 'Private reflection'});
    expect(saved.birthCityId, 'new-york');
    await pumpVela(t, fresh);
    expect(find.text('Home'), findsOneWidget);
    await t.tap(find.byTooltip('View my card'));
    await t.pumpAndSettle();
    await tapText(t, 'Edit profile');
    expect(find.text('New York'), findsOneWidget);
    expect(
      find.text('AI-assisted content for personal reflection only.'),
      findsNothing,
    );
    await tapText(t, 'Continue');
    expect(find.text('Private reflection'), findsOneWidget);
    await tapText(t, 'Continue');
    expect(find.text('Finish my sketchbook'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Draw a portrait');
    await t.pump();
    await tapText(t, 'Create my card');
    await tapText(t, 'Save changes');
    expect(find.text('Draw a portrait'), findsOneWidget);
    expect(
      ProfileRepository(await openPreferences(dir)).load()!.createdAtUtc,
      saved.createdAtUtc,
    );
  });

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'paper, chart and share preview at width $width and scale $scale',
        (t) async {
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = Size(width, 740);
          t.platformDispatcher.textScaleFactorTestValue = scale;
          t.platformDispatcher.platformBrightnessTestValue = width == 320
              ? Brightness.dark
              : Brightness.light;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
          final prefs = await openPreferences(isolatedDirectory());
          await ProfileRepository(prefs).save(beijingProfile());
          await pumpVela(t, prefs);
          await t.tap(find.byTooltip('View my card'));
          await t.pumpAndSettle();
          await tapText(t, 'Edit profile');
          await tapText(t, 'Choose birth date');
          await tapText(t, 'Confirm');
          await tapText(t, 'Choose birth time');
          await tapText(t, 'Confirm');
          await tapText(t, 'Choose birth city');
          await t.enterText(find.byType(TextField), 'Tokyo');
          await t.pumpAndSettle();
          await t.tap(find.widgetWithText(ListTile, 'Tokyo'));
          await t.pumpAndSettle();
          await tapText(t, 'Continue');
          await tapText(t, 'Continue');
          await tapText(t, 'Create my card');
          await tapText(t, 'Share card');
          await t.ensureVisible(find.text('Share image'));
          await t.pumpAndSettle();
          expect(find.text('Share image').hitTestable(), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}
