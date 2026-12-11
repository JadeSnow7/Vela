@Timeout(Duration(minutes: 4))
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vela/core/router/app_router.dart';
import 'package:vela/features/account/account_service.dart';
import 'package:vela/features/arc/arc_controller.dart';
import 'package:vela/features/arc/arc_models.dart';
import 'package:vela/features/arc/arc_repository.dart';
import 'package:vela/features/arc/evidence_quote_card.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../test/onboarding_test_support.dart';
import 'live_http.dart';
import 'tarot_reading_test.dart' show waitFor;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useLiveHttp(entireSuite: true);
  const topic = 'Making time to draw after work';
  const observation =
      'I left my sketchbook open on the table and drew one leaf before dinner.';
  final journalId = newJournalId(), id = const Uuid().v4();
  final snapshots = <int, Map<String, String>>{};
  late String journalCache, owner;
  late SupabaseClient client;
  late Directory dir;
  late SharedPreferences prefs;
  var deleted = false;
  final l = lookupAppLocalizations(const Locale('en'));
  setUpAll(() async {
    final config = await Process.run('supabase', [
      'status',
      '-o',
      'json',
    ], workingDirectory: '..');
    expect(config.exitCode, 0);
    final cfg = jsonDecode(config.stdout), url = cfg['API_URL'] as String;
    expect(Uri.parse(url).host, isIn(['localhost', '127.0.0.1', '::1']));
    client = SupabaseClient(url, cfg['ANON_KEY']);
    final admin = SupabaseClient(url, cfg['SERVICE_ROLE_KEY']);
    dir = Directory.systemTemp.createTempSync('vela-arc-live-');
    owner = (await client.auth.signInAnonymously()).user!.id;
    addTearDown(() async {
      try {
        if (!deleted) await admin.auth.admin.deleteUser(owner);
      } finally {
        await client.dispose();
        await admin.dispose();
        await dir.delete(recursive: true);
      }
    });
    prefs = await openPreferences(dir);
    final repo = ArcRepository(dir, client);
    await ProfileRepository(prefs, client).save(beijingProfile());
    final first = {
      'action': 'submit',
      'arcId': id,
      'requestId': const Uuid().v4(),
      'step': 1,
      'topic': topic,
      'userInput':
          'I put my sketchbook on my desk but rarely open it after work.',
      'locale': 'en',
      'timeZoneId': 'UTC',
      'selfContext': 'I want to draw a little more often.',
    };
    final initial = await repo.submit(first), replay = await repo.submit(first);
    expect(replay.replay, true);
    expect(replay.point.id, initial.point.id);
    Map<String, String> snapshot() => {
      for (final table in ArcRepository.tables)
        table: jsonEncode(repo.cached(table)),
    };
    snapshots[1] = snapshot();
    final now = DateTime.now().toUtc();
    await JournalRepository(dir, client).save(
      JournalEntry(
        id: journalId,
        localDateKey: journalDateKey(now),
        createdAtUtc: now,
        updatedAtUtc: now,
        content: observation,
        moods: [],
        crisisTriggered: false,
        affirmation: null,
        microAction: null,
      ),
    );
    journalCache = File('${dir.path}/journal_entries.$owner.json')
        .readAsStringSync();
    for (final (step, input) in [
      (2, observation),
      (3, 'I can draw a single line while the kettle boils.'),
      (
        4,
        'Yesterday I drew a leaf while waiting for the water and felt less rushed.',
      ),
    ]) {
      final body = {
        'action': 'submit',
        'arcId': id,
        'requestId': const Uuid().v4(),
        'step': step,
        'userInput': input,
        'locale': 'en',
      };
      if (step == 2) {
        await expectLater(
          repo.submit(body),
          throwsA(
            isA<ArcFailure>()
                .having((e) => e.code, 'code', 'cooldown')
                .having((e) => e.nextEligibleAt, 'server deadline', isNotNull),
          ),
        );
      }
      // Exercise the actual cross-day gate without waiting three days. Only this test user's clock moves.
      final yesterday = DateTime.now().toUtc().subtract(
        const Duration(days: 1),
      );
      await admin
          .from('reflection_arcs')
          .update({
            'last_step_at': yesterday.toIso8601String(),
            'last_step_local_date': journalDateKey(yesterday),
          })
          .eq('id', id);
      if (step == 2) {
        await repo.syncFromCloud();
        snapshots[0] = snapshot();
      }
      final result = await repo.submit(body);
      expect(result.point.step, step);
      if (step == 2) {
        expect(
          result.point.payload!.citations.map((c) => c.refId),
          contains(journalId),
        );
      }
      snapshots[step] = snapshot();
    }
  });

  Future<void> openSnapshot(WidgetTester t, int step) async {
    final dir = isolatedDirectory(), prefs = await openPreferences(dir);
    await ProfileRepository(prefs).save(beijingProfile());
    // Read real server responses through the production offline cache.
    for (final entry in snapshots[step]!.entries) {
      File('${dir.path}/${entry.key}.json').writeAsStringSync(entry.value);
    }
    File('${dir.path}/journal_entries.json').writeAsStringSync(journalCache);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 844);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpVela(t, prefs, journalDirectory: dir);
  }

  Future<void> show(WidgetTester t, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        finder,
        300,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );
    }
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
  }

  Future<void> detail(WidgetTester t) async {
    final scope = ProviderScope.containerOf(
      t.element(find.byType(Scaffold).first),
    );
    scope.read(routerProvider).go('/arc/$id');
    await t.pumpAndSettle();
  }

  testWidgets('cached cooling step and shelving confirmation at 320px / 200%', (
    t,
  ) async {
    await openSnapshot(t, 1);
    expect(find.text(topic), findsOneWidget);
    await show(t, find.text(l.arcView));
    await t.tap(find.text(l.arcView));
    await t.pumpAndSettle();
    await show(t, find.textContaining('Continue after'));
    await show(t, find.text(l.arcShelve));
    await t.tap(find.text(l.arcShelve));
    await t.pumpAndSettle();
    expect(find.text(l.arcShelveAsk), findsOneWidget);
    await t.tap(find.text(l.arcKeep));
    await t.pumpAndSettle();
    expect(find.text(l.arcShelveAsk), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('journal citation opens the exact original at 320px / 200%', (
    t,
  ) async {
    await openSnapshot(t, 2);
    await detail(t);
    final quote = find.byWidgetPredicate(
      (w) => w is EvidenceQuoteCard && w.citation.refId == journalId,
    );
    await show(t, quote);
    await t.tap(quote);
    await t.pumpAndSettle();
    expect(find.text(observation), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('third step saves its suggested action to Explore', (t) async {
    await openSnapshot(t, 3);
    await detail(t);
    await show(t, find.text(l.addTomorrow));
    await t.tap(find.text(l.addTomorrow));
    await t.pumpAndSettle();
    final scope = ProviderScope.containerOf(
      t.element(find.byType(Scaffold).first),
    );
    scope.read(routerProvider).go('/explore');
    await t.pumpAndSettle();
    await show(t, find.text(l.tomorrowActions));
    await t.tap(find.text(l.tomorrowActions));
    await t.pumpAndSettle();
    final third = (jsonDecode(snapshots[3]!['arc_touchpoints']!) as List)
        .singleWhere((row) => row['step_number'] == 3);
    await show(t, find.text(third['ai_payload']['suggestedAction']));
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'completed detail fits four selectable feedback options at 320px / 200%',
    (t) async {
      await openSnapshot(t, 4);
      await detail(t);
      for (final label in [
        l.arcClearer,
        l.arcLighter,
        l.arcThinking,
        l.arcUnhelpful,
      ]) {
        final chip = find.widgetWithText(ChoiceChip, label);
        await show(t, chip);
        await t.tap(chip);
        await t.pumpAndSettle();
        expect(t.widget<ChoiceChip>(chip).selected, true);
      }
      await show(t, find.text(l.arcSkip));
      await t.tap(find.text(l.arcSkip));
      await t.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'an unlocked follow-up with crisis language opens support locally',
    (t) async {
      await openSnapshot(t, 0);
      await detail(t);
      final field = find.byType(TextField);
      await show(t, field);
      await t.enterText(field, 'I want to hurt myself');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await show(t, find.text(l.arcSend));
      await t.tap(find.text(l.arcSend));
      await t.pumpAndSettle();
      expect(find.text(l.crisisHeading), findsOneWidget);
    },
  );
  testWidgets(
    'new reflection, confirmed shelving and closure feedback persist from their screens',
    (t) async {
      await pumpVela(t, prefs, journalDirectory: dir, client: client);
      final scope = ProviderScope.containerOf(
        t.element(find.byType(Scaffold).first),
      );
      final router = scope.read(routerProvider);
      await show(t, find.text(l.arcStart));
      await t.tap(find.text(l.arcStart));
      await t.pumpAndSettle();
      final fields = find.byType(TextField);
      await t.enterText(fields.at(0), 'A walk after lunch');
      await t.enterText(
        fields.at(1),
        'I would like to spend a few minutes outside between meetings.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await show(t, find.text(l.arcSend));
      await t.tap(find.text(l.arcSend));
      await t.pump();
      await waitFor(
        t,
        () =>
            scope.read(arcStateProvider).active != null ||
            find.text(l.arcGenerationError).evaluate().isNotEmpty,
      );
      final secondId = scope.read(arcStateProvider).active!.id;
      await t.pumpAndSettle();
      await show(t, find.text(l.arcShelve));
      await t.tap(find.text(l.arcShelve));
      await t.pumpAndSettle();
      await t.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(l.arcShelve),
        ),
      );
      await t.pump();
      await waitFor(
        t,
        () => scope
            .read(arcStateProvider)
            .archive
            .any((a) => a.id == secondId && a.status == ArcStatus.shelved),
      );
      router.go('/arc/$id');
      await t.pumpAndSettle();
      final choice = find.widgetWithText(ChoiceChip, l.arcClearer);
      await show(t, choice);
      await t.tap(choice);
      await t.pumpAndSettle();
      await show(t, find.text(l.arcSaveFeedback));
      await t.tap(find.text(l.arcSaveFeedback));
      await t.pump();
      await waitFor(
        t,
        () => scope
            .read(arcStateProvider)
            .archive
            .any((a) => a.id == id && a.feedback == ArcClosureFeedback.clearer),
      );
      // Drain GUI-initiated IO before moving account deletion to the wall-clock zone.
      var settled = false;
      ArcRepository.finishPendingWrites(dir, owner).then((_) => settled = true);
      await waitFor(t, () => settled);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await t.runAsync(() async {
        final account = AccountService(prefs, dir, client),
            export = await account.exportData();
        final data = jsonDecode(await export.file.readAsString());
        expect(export.cloudIncluded, true);
        expect(
          data['reflection_arcs'].singleWhere(
            (r) => r['id'] == id,
          )['closure_feedback'],
          'clearer',
        );
        expect(
          data['reflection_arcs'].singleWhere(
            (r) => r['id'] == secondId,
          )['status'],
          'shelved',
        );
        expect(data['arc_touchpoints'], hasLength(5));
        for (final table in ArcRepository.tables) {
          await File('${dir.path}/$table.$owner.json.tmp').create();
        }
        await account.deleteAccount();
        deleted = true;
        expect(
          dir.listSync().where(
            (f) =>
                f.path.contains('arc_touchpoints') ||
                f.path.contains('reflection_arcs'),
          ),
          isEmpty,
        );
      });
      expect(t.takeException(), isNull);
    },
  );
}
