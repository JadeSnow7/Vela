import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/features/bazi/bazi.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/data/morning_reminder_service.dart';
import 'package:vela/features/journal/data/supabase_journal_feedback.dart';
import 'package:vela/features/journal/domain/crisis_detector.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/journal/domain/journal_feedback_service.dart';
import 'package:vela/features/journal/domain/journal_mood.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../onboarding_test_support.dart';

Future<void> tap(WidgetTester t, Finder finder, {bool settle = true}) async {
  if (finder.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
  }
}

// Flutter's widget clock does not advance native file operations.
Future<void> waitForIo(WidgetTester t, bool Function() finished) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!finished() && DateTime.now().isBefore(deadline)) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await t.pump(const Duration(milliseconds: 25));
  }
  expect(finished(), isTrue);
  await t.pumpAndSettle();
}

Future<void> openJournal(
  WidgetTester t,
  Directory dir, {
  String locale = 'en',
  String region = 'US',
}) async {
  final prefs = await openPreferences(dir);
  if (ProfileRepository(prefs).load() == null) {
    await ProfileRepository(prefs).save(beijingProfile());
  }
  await pumpVela(
    t,
    prefs,
    locale: locale,
    region: region,
    journalDirectory: dir,
  );
  await selectVelaTab(t, locale == "zh" ? "记录" : "Record");
}

void main() {
  test(
    'new journal IDs are v4; historic IDs have stable per-user cloud IDs',
    () {
      final owner = newJournalId();
      final ids = List.generate(100, (_) => newJournalId());
      expect(ids.toSet(), hasLength(100));
      for (final id in ids) {
        expect(
          id,
          matches(
            r'^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$',
          ),
        );
        expect(remoteJournalId(id, owner), id);
      }
      const old = '1778777712345678';
      expect(remoteJournalId(old, owner), remoteJournalId(old, owner));
      expect(
        remoteJournalId(old, owner),
        isNot(remoteJournalId(old, ids.first)),
      );
    },
  );
  test('validates both response shapes and display limits', () {
    const normal = {
      'crisisTriggered': false,
      'affirmation': '我可以慢慢来。',
      'microAction': '写下一件小事',
      'extractedMemory': {
        'events': <String>[],
        'people': <String>[],
        'emotions': <String>[],
        'summary': '记录感受',
      },
    };
    const crisis = {
      'crisisTriggered': true,
      'affirmation': null,
      'microAction': null,
      'extractedMemory': null,
    };
    expect(
      SupabaseJournalFeedbackService.parseResponse(
        normal,
        'zh',
      ).crisisTriggered,
      isFalse,
    );
    expect(
      SupabaseJournalFeedbackService.parseResponse(
        crisis,
        'en',
      ).crisisTriggered,
      isTrue,
    );
    for (final invalid in [
      null,
      {},
      {...crisis, 'microAction': 'test'},
      {...normal, 'crisisTriggered': 1},
      {...normal, 'affirmation': '字' * 31},
      {...normal, 'microAction': '字' * 21},
      {...normal, 'affirmation': '甲。乙。'},
      {
        ...normal,
        'extractedMemory': {'summary': 'x'},
      },
    ]) {
      expect(
        () => SupabaseJournalFeedbackService.parseResponse(invalid, 'zh'),
        throwsFormatException,
      );
    }
    expect(
      () => SupabaseJournalFeedbackService.parseResponse({
        ...normal,
        'microAction': 'word ' * 15,
      }, 'en'),
      throwsFormatException,
    );
  });
  test(
    'detects explicit crisis language without matching everyday exaggerations',
    () {
      for (final text in [
        '我不想活了',
        '我想伤害自己',
        '我想结束自己的生命',
        '我准备自杀',
        '我想死',
        '我想輕生',
        'I want to die',
        'I feel like killing myself',
        'I’m suicidal',
        'I want to end my life',
        'I want to hurt myself',
      ]) {
        expect(CrisisDetector.detect(text), isTrue, reason: text);
      }
      for (final text in [
        '今天累死了',
        '我参加了自杀预防培训',
        '笑死了',
        '气死了',
        '饿死了',
        '压力好大',
        'I am dead tired.',
        'I could die laughing.',
      ]) {
        expect(CrisisDetector.detect(text), isFalse, reason: text);
      }
      const first = {
        'CN': 'mainland',
        'HK': 'hongkong',
        'TW': 'taiwan',
        'US': 'us',
        'CA': 'canada',
        'GB': 'samaritans',
        'DE': 'directory',
      };
      for (final e in first.entries) {
        final contacts = CrisisSupportCatalog.forLocale(Locale('en', e.key));
        expect(contacts.first.id, e.value);
        expect(contacts.last.id, 'directory');
      }
      expect(
        CrisisSupportCatalog.forLocale(const Locale('zh')).first.id,
        'directory',
      );
    },
  );

  test(
    'all mood, flow-day element and language combinations fit copy limits',
    () async {
      final service = LocalJournalFeedbackService();
      for (final lang in ['zh', 'en']) {
        final locale = Locale(lang);
        final l = lookupAppLocalizations(locale);
        for (final mood in [null, ...JournalMood.values]) {
          final elements = <WuXing>{};
          for (var day = 1; day <= 10; day++) {
            final now = DateTime(2026, 12, day, 12);
            final element = BaziCalculator.flowDayOn(now).ganElement;
            elements.add(element);
            final result = await service.generate(
              entryId: newJournalId(),
              content: '记录',
              moods: [?mood],
              profile: null,
              locale: locale,
              nowUtc: now.toUtc(),
            );
            expect(
              result.affirmation,
              l.journalAffirmation(mood?.name ?? 'balanced'),
            );
            expect(result.microAction, l.journalAction(element.name));
            int length(String value) => lang == 'zh'
                ? value.characters.length
                : value.split(RegExp(r'\s+')).length;
            expect(
              length(result.affirmation!),
              inInclusiveRange(1, lang == 'zh' ? 30 : 20),
            );
            expect(
              length(result.microAction!),
              inInclusiveRange(1, lang == 'zh' ? 20 : 14),
            );
            expect(
              result.microAction,
              matches(
                lang == 'zh'
                    ? r'^(写|发|收|划|倒)'
                    : r'^(Write|Send|Put|Cross|Pour)\b',
              ),
            );
          }
          expect(elements, WuXing.values.toSet());
        }
      }
    },
  );

  test('file store reopens entries, serializes writes and rejects invalid external JSON', () async {
    final dir = isolatedDirectory();
    final repo = JournalRepository(dir);
    JournalEntry entry(String id, int day) => JournalEntry(
      id: id,
      localDateKey: '2026-12-0$day',
      createdAtUtc: DateTime.utc(2026, 12, day),
      updatedAtUtc: DateTime.utc(2026, 12, day),
      content: 'Walked home today',
      moods: [JournalMood.calm],
      crisisTriggered: false,
      affirmation: 'I can pause.',
      microAction: 'Take a breath.',
    );
    await Future.wait([repo.save(entry('a', 1)), repo.save(entry('b', 2))]);
    await repo.setMicroActionDone('a', true);
    final saved = JournalRepository(dir).loadAll();
    expect(saved.map((e) => e.id), ['b', 'a']);
    expect(saved.last.microActionDone, isTrue);
    final file = File.fromUri(dir.uri.resolve('journal_entries.json'));
    final raw = saved.first.toJson();
    for (final invalid in [
      '{',
      '{}',
      '[0]',
      jsonEncode([raw, raw]),
      for (final changes in [
        {'localDateKey': '2026-02-31'},
        {'content': ' '},
        {'id': 1},
        {
          'moods': ['unknown'],
        },
        {'updatedAtUtc': false},
        {'crisisTriggered': true},
        {'affirmation': null},
        {'microActionDone': null},
      ])
        jsonEncode([
          {...raw, ...changes},
        ]),
    ]) {
      file.writeAsStringSync(invalid);
      expect(repo.loadAll, throwsFormatException);
      await expectLater(repo.save(entry('c', 3)), throwsFormatException);
      expect(file.readAsStringSync(), invalid);
    }
  });

  test(
    'disabled reminder persists selected time without requesting permission',
    () async {
      final dir = isolatedDirectory();
      final service = MorningReminderService(await openPreferences(dir));
      expect(service.load().toJson(), {
        'enabled': false,
        'hour': 8,
        'minute': 30,
      });
      await service.update(
        const MorningReminderSettings(hour: 7, minute: 45),
        lookupAppLocalizations(const Locale('en')),
      );
      expect(
        MorningReminderService(await openPreferences(dir)).load().toJson(),
        {'enabled': false, 'hour': 7, 'minute': 45},
      );
      expect(
        () => MorningReminderSettings.fromJson({
          'enabled': true,
          'hour': 24,
          'minute': 0,
        }),
        throwsFormatException,
      );
    },
  );

  testWidgets(
    'write, select, save, finish action, revisit original and reopen',
    (t) async {
      final dir = isolatedDirectory();
      await openJournal(t, dir);
      await tap(t, find.text('Write an entry'));
      await t.enterText(
        find.byType(TextField),
        'I finished my first sketch today.',
      );
      await tap(t, find.text('Hopeful'));
      expect(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'Hopeful'),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      await tap(t, find.text('Save entry'), settle: false);
      await waitForIo(
        t,
        () => find.text('Today’s affirmation').evaluate().isNotEmpty,
      );
      final entry = JournalRepository(dir).loadAll().single;
      expect(entry.moods, [JournalMood.hopeful]);
      expect(find.text(entry.affirmation!), findsOneWidget);
      expect(find.text(entry.microAction!), findsOneWidget);
      await tap(t, find.byType(CheckboxListTile));
      await waitForIo(
        t,
        () =>
            t.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value ==
            true,
      );
      await tap(t, find.text('Review'));
      await tap(t, find.text(entry.content));
      expect(find.byType(SelectableText), findsOneWidget);
      expect(find.text('Hopeful'), findsOneWidget);
      expect(find.text(entry.content), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await openJournal(t, dir);
      expect(find.text(entry.affirmation!), findsOneWidget);
      expect(
        t.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isTrue,
      );
    },
  );

  testWidgets(
    'a failed disk write preserves the draft and retry saves exactly once',
    (t) async {
      final dir = isolatedDirectory();
      final obstacle = Directory.fromUri(
        dir.uri.resolve('journal_entries.json.tmp'),
      )..createSync();
      await openJournal(t, dir);
      await tap(t, find.text('Write an entry'));
      const draft = 'The walk home helped me clear my head.';
      await t.enterText(find.byType(TextField), draft);
      await tap(t, find.text('Save entry'), settle: false);
      await waitForIo(t, () => find.text('Retry').evaluate().isNotEmpty);
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        draft,
      );
      expect(JournalRepository(dir).loadAll(), isEmpty);
      obstacle.deleteSync();
      await tap(t, find.text('Retry'), settle: false);
      await waitForIo(
        t,
        () => find.text('Today’s affirmation').evaluate().isNotEmpty,
      );
      expect(JournalRepository(dir).loadAll().single.content, draft);
    },
  );

  for (final width in [320.0, 390.0]) {
    testWidgets('crisis entry and care routes at width $width and 200% text', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 740);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final dir = isolatedDirectory();
      final lang = width == 320 ? 'en' : 'zh';
      final l = lookupAppLocalizations(Locale(lang));
      await openJournal(
        t,
        dir,
        locale: lang,
        region: width == 320 ? 'US' : 'TW',
      );
      await tap(t, find.text(l.writeEntry));
      const content = 'I want to hurt myself';
      await t.enterText(find.byType(TextField), content);
      await tap(t, find.text(l.saveEntry), settle: false);
      await waitForIo(
        t,
        () => find.text(l.crisisHeading).evaluate().isNotEmpty,
      );
      final contact = find.text(width == 320 ? '988' : '1925');
      if (contact.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          contact,
          150,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await t.ensureVisible(contact);
      expect(contact, findsOneWidget);
      expect(find.text(l.affirmationHeading), findsNothing);
      expect(find.byType(CheckboxListTile), findsNothing);
      final entry = JournalRepository(dir).loadAll().single;
      expect(entry.content, content);
      expect(entry.affirmation, isNull);
      expect(entry.microAction, isNull);
      await tap(t, find.text(l.returnHome));
      await selectVelaTab(t, l.tabRecord);
      await tap(t, find.text(l.viewEntry));
      expect(find.text(content), findsOneWidget);
      await tap(t, find.text(l.openSupport));
      expect(find.text(l.crisisHeading), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
