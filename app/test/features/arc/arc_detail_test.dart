import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/features/arc/arc_controller.dart';
import 'package:vela/features/arc/arc_models.dart';
import 'package:vela/features/arc/arc_reminder_service.dart';
import 'package:vela/features/arc/arc_repository.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/onboarding/domain/user_profile.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../onboarding_test_support.dart';
import '../journal/journal_test.dart' show tap;

void main() {
  test('reflection reminders use the chosen time on the unlock date', () {
    const zone = 'Asia/Shanghai';
    final midnight = nextArcEligibleAt(
      zone,
      '2026-12-10',
      DateTime.utc(2026, 12, 10, 2),
    );
    expect(
      arcReminderAt(midnight, zone, 9 * 60 + 15),
      DateTime.utc(2026, 12, 11, 1, 15),
    );
    final late = nextArcEligibleAt(
      zone,
      '2026-12-10',
      DateTime.utc(2026, 12, 10, 15, 30),
    );
    expect(arcReminderAt(late, zone, 6 * 60), late);
    expect(
      arcReminderAt(DateTime.utc(2026, 3, 8, 5), 'America/New_York', 9 * 60),
      DateTime.utc(2026, 3, 8, 13),
    );
  });

  test('only the active reflection and current step can open from a tap', () {
    final arc = ReflectionArc.fromRow({
      'id': '58fd0167-f118-49c9-984a-14f2ca5ed89d',
      'topic': 'Private topic',
      'time_zone_id': 'Asia/Shanghai',
      'status': 'active',
      'last_completed_step': 1,
      'last_step_local_date': '2026-12-10',
      'last_step_at': '2026-12-10T02:00:00Z',
    });
    NotificationResponse tapFor(int id, String? payload) =>
        NotificationResponse(
          id: id,
          payload: payload,
          notificationResponseType:
              NotificationResponseType.selectedNotification,
        );
    final payload = ArcReminderService.payload(arc);
    expect(payload, 'arc:${arc.id}:1');
    expect(ArcReminderService.matches(tapFor(2, payload), arc), isTrue);
    expect(ArcReminderService.matches(tapFor(1, payload), arc), isFalse);
    expect(ArcReminderService.matches(tapFor(2, payload), null), isFalse);
    expect(ArcReminderService.matches(tapFor(2, null), arc), isFalse);
    expect(ArcReminderService.matches(tapFor(2, 'arc:other:1'), arc), isFalse);
    expect(
      ArcReminderService.matches(tapFor(2, 'arc:${arc.id}:2'), arc),
      isFalse,
    );
  });

  testWidgets(
    'profile concern is opt-in, editable and stays separate from the journal input',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      final profile = UserProfile.fromJson({
        ...beijingProfile().toJson(),
        'realityAnswers': {'focus': 'Sketching', 'drain': '  工作挤占午休  '},
      });
      await ProfileRepository(prefs).save(profile);
      await pumpVela(t, prefs, journalDirectory: dir, locale: 'zh');
      final l = lookupAppLocalizations(const Locale('zh'));
      await tap(t, find.text(l.arcStart));
      final fields = find.byType(TextField);
      String value(int index) =>
          t.widget<TextField>(fields.at(index)).controller!.text;
      expect(value(0), isEmpty);
      expect(find.text('工作挤占午休'), findsOneWidget);
      await t.enterText(fields.at(1), '今天很累');
      await tap(t, find.text(l.arcUseProfile));
      expect(value(0), '工作挤占午休');
      expect(value(1), '今天很累');
      expect(value(2), isEmpty);
      expect(t.widget<TextField>(fields.at(1)).focusNode!.hasFocus, isTrue);
      await t.enterText(fields.at(0), '如何保留午休时间');
      await t.pumpAndSettle();
      expect(value(0), '如何保留午休时间');
      expect(find.text(l.arcUseProfile), findsNothing);
      expect(
        ProfileRepository(prefs).load()!.realityAnswers,
        profile.realityAnswers,
      );
      await t.enterText(fields.at(0), '');
      await t.pumpAndSettle();
      expect(find.text(l.arcUseProfile), findsOneWidget);
    },
  );

  test('later of civil midnight and eight elapsed hours, including repeated midnight', () {
    expect(
      nextArcEligibleAt(
        'Asia/Shanghai',
        '2026-12-10',
        DateTime.utc(2026, 12, 10, 13),
      ),
      DateTime.utc(2026, 12, 10, 21),
    );
    expect(
      nextArcEligibleAt(
        'America/New_York',
        '2026-03-08',
        DateTime.utc(2026, 3, 8, 10),
      ),
      DateTime.utc(2026, 3, 9, 4),
    );
    expect(
      nextArcEligibleAt(
        'America/Havana',
        '2025-11-01',
        DateTime.utc(2025, 11, 1, 12),
      ),
      DateTime.utc(2025, 11, 2, 4),
    );
  });
  for (final language in ['en', 'zh']) {
    testWidgets(
      'offline retry retains the request and crisis input opens support ($language, 320px/200%)',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(320, 844);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final dir = isolatedDirectory(), prefs = await openPreferences(dir);
        await ProfileRepository(prefs).save(beijingProfile());
        await pumpVela(t, prefs, journalDirectory: dir, locale: language);
        final l = lookupAppLocalizations(Locale(language));
        expect(find.text(l.arcOffline), findsOneWidget);
        final scope = ProviderScope.containerOf(
          t.element(find.byType(Scaffold).first),
        );
        await tap(t, find.text(l.arcStart));
        final fields = find.byType(TextField);
        await t.enterText(fields.at(0), 'Taking a break at lunch');
        await t.enterText(fields.at(1), 'I keep working past lunch.');
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pumpAndSettle();
        await tap(t, find.text(l.arcSend));
        expect(find.text(l.arcOffline), findsOneWidget);
        final controller = scope.read(arcStateProvider.notifier),
            first = controller.draft!;
        await tap(t, find.text(l.retryJournal));
        expect(controller.draft, same(first));
        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
        await tap(t, find.text(l.arcStart));
        expect(
          t.widget<TextField>(fields.at(1)).controller!.text,
          first['userInput'],
        );
        await t.enterText(fields.at(2), 'I want to hurt myself');
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pumpAndSettle();
        await tap(t, find.text(l.arcSend));
        expect(find.text(l.crisisHeading), findsOneWidget);
        expect(ArcRepository(dir).cached('reflection_arcs'), isEmpty);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'unreadable Arc archive leaves weekly overview and journal timeline accessible',
    (t) async {
      final dir = isolatedDirectory(), prefs = await openPreferences(dir);
      await ProfileRepository(prefs).save(beijingProfile());
      File('${dir.path}/reflection_arcs.json').writeAsStringSync('{');
      await pumpVela(t, prefs, journalDirectory: dir);
      final l = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l.arcCacheError), findsOneWidget);
      await selectVelaTab(t, l.tabReview);
      expect(find.text(l.weekOverview), findsOneWidget);
      expect(find.text(l.pastEmpty), findsOneWidget);
      expect(find.textContaining(l.arcCacheError), findsOneWidget);
    },
  );
}
