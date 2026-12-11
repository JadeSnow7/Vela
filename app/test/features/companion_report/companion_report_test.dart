import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vela/app.dart';
import 'package:vela/core/router/app_router.dart';
import 'package:vela/features/companion/companion_page.dart';
import 'package:vela/features/companion/suggested_action.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/journal/domain/journal_feedback_service.dart';
import 'package:vela/features/journal/presentation/crisis_support_page.dart';
import 'package:vela/features/journal/presentation/journal_detail_page.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/report/weekly_page.dart';
import 'package:vela/features/tarot/data/tarot_repository.dart';

import '../../onboarding_test_support.dart';
import '../journal/journal_test.dart' show tap, waitForIo;

void main() {
  late Directory dir;
  late SharedPreferences prefs;
  late JournalEntry entry;
  setUp(() async {
    dir = isolatedDirectory();
    prefs = await openPreferences(dir);
    await ProfileRepository(prefs).save(beijingProfile());
    final id = newJournalId(), now = DateTime.now().toUtc();
    const content = 'I checked that the weekly report cites the journal date.';
    final feedback = await LocalJournalFeedbackService().generate(
      entryId: id,
      content: content,
      moods: [],
      profile: null,
      locale: const Locale('en'),
      nowUtc: now,
    );
    entry = JournalEntry(
      id: id,
      localDateKey: journalDateKey(now.toLocal()),
      createdAtUtc: now,
      updatedAtUtc: now,
      content: content,
      moods: [],
      crisisTriggered: false,
      affirmation: feedback.affirmation,
      microAction: feedback.microAction,
    );
    await JournalRepository(dir).save(entry);
  });
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'recent stats, offline reflection, and local safety at ${width}px / 200%',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 1000);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpVela(t, prefs, journalDirectory: dir);
        await tap(t, find.text('Review'));
        expect(find.text('1 journal day · 0 card draws'), findsOneWidget);
        await tap(t, find.text(entry.content));
        await tap(t, find.text('Continue reflection'));
        expect(find.text('5 turns left'), findsOneWidget);
        expect(
          find.text('AI-generated replies for personal reflection.'),
          findsOneWidget,
        );
        expect(find.text('Connect to the cloud to continue.'), findsOneWidget);
        await t.enterText(find.byType(TextField), 'I want to hurt myself');
        await tap(t, find.text('Send question'));
        expect(find.byType(CrisisSupportPage), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
    testWidgets(
      'closed thread, limited material, cited original and saved action at ${width}px / 200%',
      (t) async {
        final input = TextEditingController();
        addTearDown(input.dispose);
        final days = JournalRepository(dir)
            .loadAll()
            .map((e) => e.localDateKey)
            .toSet()
            .length;
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: ListView(
                  children: [
                    FollowupInput(
                      left: conversation({
                        'turns_used': 5,
                        'max_turns': 5,
                      }, []).left,
                      cloud: false,
                      input: input,
                      sending: false,
                      error: null,
                      send: () => fail('Thread closed'),
                    ),
                    WeekFacts(days, 0, limited: days < 3),
                    WeeklyCitation(entry.id, entry.localDateKey, entry.content),
                    SuggestedAction(
                      'weekly_report',
                      entry.id,
                      entry.microAction!,
                    ),
                  ],
                ),
              ),
            ),
            GoRoute(
              path: '/journal/:id',
              builder: (_, s) => JournalDetailPage(s.pathParameters['id']!),
            ),
          ],
        );
        addTearDown(router.dispose);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 1000);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              routerProvider.overrideWithValue(router),
              journalDirectoryProvider.overrideWithValue(dir),
              sharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: const VelaApp(),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('This reflection is complete.'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(
          find.text('This week has limited journal material.'),
          findsOneWidget,
        );
        await tap(t, find.text('Add to tomorrow'));
        await waitForIo(
          t,
          () => find.text('✓ Added to tomorrow').evaluate().isNotEmpty,
        );
        expect(
          (await t.runAsync(() => TarotRepository(dir).actions()))!
              .single
              .sourceType,
          'weekly_report',
        );
        await tap(t, find.text(entry.content));
        expect(
          t.widget<SelectableText>(find.byType(SelectableText)).data,
          entry.content,
        );
        expect(t.takeException(), isNull);
      },
    );
  }
}
