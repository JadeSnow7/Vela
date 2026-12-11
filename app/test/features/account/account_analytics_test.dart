import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vela/core/analytics/vela_analytics.dart';
import 'package:vela/features/account/account_service.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/tarot/data/tarot_repository.dart';
import 'package:vela/features/tarot/domain/tarot_reading.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../../test_live/live_http.dart';
import '../../onboarding_test_support.dart';
import '../journal/journal_test.dart' show tap, waitForIo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useLiveHttp();
  test('capture sends only the approved event shapes over real HTTP', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final payloads = <String, dynamic>{};
    server.listen((request) async {
      expect(request.method, 'POST');
      expect(request.uri.path, '/capture/');
      expect(request.headers.contentType?.mimeType, 'application/json');
      final payload =
          jsonDecode(await utf8.decoder.bind(request).join()) as Map;
      expect(payload.keys.toSet(), {
        'api_key',
        'event',
        'distinct_id',
        'properties',
      });
      expect(payload['api_key'], 'local-test-project');
      expect(payload['distinct_id'], 'installation');
      payloads[payload['event']] = payload['properties'];
      await request.response.close();
    });
    final host = 'http://127.0.0.1:${server.port}';
    final analytics = VelaAnalytics(
      apiKey: 'local-test-project',
      host: host,
      distinctId: () async => 'installation',
    );
    await analytics.onboardingCompleted(
      birthTimeKnown: false,
      hasSelfContext: true,
    );
    await analytics.journalSaved(2, true, false);
    await analytics.arcCreated(true);
    await analytics.arcTouchpointOpened(2, 1);
    await analytics.arcTouchpointCompleted(2, 1, 2, false);
    await analytics.arcClosed('completed', 4, 'clearer');
    expect(
      () => analytics.arcClosed('private text', 4, null),
      throwsArgumentError,
    );
    expect(
      () => analytics.arcClosed('completed', 4, 'private note'),
      throwsArgumentError,
    );
    await analytics.tarotDrawn(false);
    await analytics.paywallViewed(true);
    await analytics.deepReadingCompleted(true, true);
    await analytics.followupSent(true, 2);
    await analytics.weeklyReportViewed(2, true);
    await analytics.tomorrowActionAdded('arc_step');
    await analytics.accountLinked('apple');
    await analytics.purchaseCompleted('vela_pack_15', false);
    await analytics.purchaseRestored(true);
    expect(() => analytics.accountLinked('private text'), throwsArgumentError);
    expect(
      () => analytics.purchaseCompleted('private text', false),
      throwsArgumentError,
    );
    expect(payloads, {
      'account_linked': {'provider': 'apple'},
      'purchase_completed': {
        'product_id': 'vela_pack_15',
        'is_subscription': false,
      },
      'purchase_restored': {'has_active_entitlement': true},
      'onboarding_completed': {
        'birth_time_known': false,
        'has_self_context': true,
      },
      'journal_saved': {
        'mood_count': 2,
        'used_voice': true,
        'crisis_triggered': false,
      },
      'arc_created': {'has_self_context': true},
      'arc_touchpoint_opened': {'step': 2, 'days_since_prev': 1},
      'arc_touchpoint_completed': {
        'step': 2,
        'days_since_prev': 1,
        'citation_count': 2,
        'limited_context': false,
      },
      'arc_closed': {
        'outcome': 'completed',
        'final_step': 4,
        'feedback_tag': 'clearer',
      },
      'tarot_drawn': {'spread_type': 'single'},
      'paywall_viewed': {'source': 'followup'},
      'deep_reading_completed': {'spread_type': 'three', 'has_citations': true},
      'followup_sent': {'target_type': 'journal', 'turn_number': 2},
      'weekly_report_viewed': {'journal_days': 2, 'limited_material': true},
      'tomorrow_action_added': {'source_type': 'arc_step'},
    });
    expect(
      () => analytics.tomorrowActionAdded('private note'),
      throwsArgumentError,
    );
    await VelaAnalytics(
      apiKey: '',
      host: host,
      distinctId: () async => fail('disabled analytics accessed identity'),
    ).onboardingCompleted(birthTimeKnown: false, hasSelfContext: true);
  });

  late Directory dir;
  late SharedPreferences prefs;
  setUp(() async {
    dir = isolatedDirectory();
    prefs = await openPreferences(dir);
    await ProfileRepository(prefs).save(beijingProfile());
  });

  test(
    'offline export includes every stored record and a UTC timestamp',
    () async {
      final repo = TarotRepository(dir);
      final draw = TarotReading.draw(true, 'What should I record today?');
      await repo.saveDraw(draw);
      await repo.addAction('Review my journal');
      final now = DateTime.now().toUtc();
      await JournalRepository(dir).save(
        JournalEntry(
          id: newJournalId(),
          localDateKey: journalDateKey(now),
          createdAtUtc: now,
          updatedAtUtc: now,
          content: 'I completed the first export.',
          moods: [],
          crisisTriggered: false,
          affirmation: 'I made progress.',
          microAction: 'Read my notes.',
        ),
      );
      final service = AccountService(prefs, dir);
      final export = await service.exportData();
      final data = jsonDecode(await export.file.readAsString());
      expect(data['version'], 1);
      expect(DateTime.parse(data['exported_at']).isUtc, isTrue);
      expect(data['profile']['vision_90_days'], beijingProfile().vision90Days);
      expect(
        data['journal_entries'].single['content'],
        'I completed the first export.',
      );
      expect(data['tarot_readings'].single['id'], draw.id);
      expect(data['tomorrow_actions'].single['text'], 'Review my journal');
      for (final table in [
        'reflection_arcs',
        'arc_touchpoints',
        'weekly_reports',
        'followup_threads',
        'followup_messages',
      ]) {
        expect(data[table], isEmpty);
      }
      expect(data['cloud_included'], false);
      await service.deleteAccount();
      expect(await export.file.exists(), isFalse);
    },
  );

  for (final width in [320.0, 390.0]) {
    for (final language in ['en', 'zh']) {
      testWidgets(
        'privacy and confirmed deletion, $language at ${width}px and 200%',
        (t) async {
          final l = lookupAppLocalizations(Locale(language));
          await t.runAsync(
            () => TarotRepository(dir).addAction('Review my notes'),
          );
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = Size(width, 950);
          t.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpVela(t, prefs, locale: language, journalDirectory: dir);
          await tap(t, find.byTooltip(l.openProfile));
          await tap(t, find.text(l.aboutTitle));
          expect(find.text(l.privacyDataHeading), findsOneWidget);
          await t.scrollUntilVisible(
            find.text(l.disclaimerBody),
            400,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(l.disclaimerBody), findsOneWidget);
          await t.tap(find.byType(BackButton));
          await t.pumpAndSettle();
          await tap(t, find.text(l.deleteAccount));
          expect(find.text(l.deleteConfirmBody), findsOneWidget);
          await tap(t, find.text(l.keepAccount));
          expect(ProfileRepository(prefs).load(), isNotNull);
          expect(TarotRepository(dir).cachedActions(), hasLength(1));
          await tap(t, find.text(l.deleteAccount));
          await t.tap(find.text(l.deletePermanently));
          await waitForIo(
            t,
            () => find.text(l.birthHeading).evaluate().isNotEmpty,
          );
          expect(prefs.getKeys(), isEmpty);
          expect(TarotRepository(dir).cachedActions(), isEmpty);
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}
