import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/journal/domain/journal_feedback_service.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';

import '../test/onboarding_test_support.dart';
import 'live_http.dart';
import 'tarot_reading_test.dart' show waitFor;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useLiveHttp();
  late Directory dir;
  late SharedPreferences prefs;
  late SupabaseClient client, admin;
  late String owner, id;
  const content =
      'Today I checked the local migration logs. I want to verify that tapping a weekly report citation opens the exact journal I wrote.';
  setUp(() async {
    final process = await Process.run('supabase', [
      'status',
      '-o',
      'json',
    ], workingDirectory: '..');
    expect(process.exitCode, 0);
    final cfg = jsonDecode(process.stdout);
    final url = cfg['API_URL'] as String;
    expect(Uri.parse(url).host, isIn(['localhost', '127.0.0.1', '::1']));
    client = SupabaseClient(url, cfg['ANON_KEY']);
    admin = SupabaseClient(url, cfg['SERVICE_ROLE_KEY']);
    owner = (await client.auth.signInAnonymously()).user!.id;
    addTearDown(() async {
      try {
        try {
          final usage = await client
              .from('ai_usage_logs')
              .select(
                'feature,model,input_tokens,output_tokens,estimated_cost_usd,status',
              );
          stdout.writeln('Live usage ${jsonEncode(usage)}');
        } finally {
          await admin.auth.admin.deleteUser(owner);
        }
      } finally {
        await client.dispose();
        await admin.dispose();
      }
    });
    dir = isolatedDirectory();
    prefs = await openPreferences(dir);
    await ProfileRepository(prefs, client).save(beijingProfile());
    id = newJournalId();
    final now = DateTime.now().toUtc();
    final feedback = await LocalJournalFeedbackService().generate(
      entryId: id,
      content: content,
      moods: [],
      profile: null,
      locale: const Locale('en'),
      nowUtc: now,
    );
    await JournalRepository(dir, client).save(
      JournalEntry(
        id: id,
        localDateKey: journalDateKey(now.toLocal()),
        createdAtUtc: now,
        updatedAtUtc: now,
        content: content,
        moods: [],
        crisisTriggered: false,
        affirmation: feedback.affirmation,
        microAction: feedback.microAction,
      ),
    );
  });
  testWidgets(
    'weekly overview includes journal days written on another device without generating a report',
    (t) async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await t.runAsync(
        () => client.from('journal_entries').insert({
          'id': newJournalId(),
          'user_id': owner,
          'local_date_key': journalDateKey(yesterday),
          'content':
              'I checked historical records written outside the local cache.',
        }),
      );
      await pumpVela(t, prefs, journalDirectory: dir, client: client);
      await t.tap(find.text('Review'));
      await waitFor(
        t,
        () => find.text('2 journal days · 0 card draws').evaluate().isNotEmpty,
      );
      expect(
        await t.runAsync(() => client.from('ai_usage_logs').select()),
        isEmpty,
      );
    },
  );
  testWidgets(
    'live follow-up saves an action and a weekly citation opens its original',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 1000);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      Future<void> press(Finder finder) async {
        if (finder.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            finder,
            250,
            scrollable: find.byType(Scrollable).first,
          );
        }
        await t.ensureVisible(finder);
        await t.pump();
        await t.tap(finder);
        await t.pump();
      }

      Future<void> visible(String text) =>
          waitFor(t, () => find.text(text).evaluate().isNotEmpty);
      await pumpVela(t, prefs, journalDirectory: dir, client: client);
      await press(find.text('Review'));
      await visible(content);
      await press(find.text(content));
      await visible('Continue reflection');
      await press(find.text('Continue reflection'));
      await visible('5 turns left');
      await t.enterText(
        find.byType(TextField),
        'What specific small action can I do tomorrow to verify a journal citation? Please suggest one action.',
      );
      await press(find.text('Send question'));
      await visible('4 turns left');
      await waitFor(
        t,
        () => t
            .widgetList<OutlinedButton>(find.byType(OutlinedButton))
            .any((b) => b.onPressed != null),
      );
      await press(find.text('Add to tomorrow'));
      await visible('✓ Added to tomorrow');
      final actions = await t.runAsync(
        () => client.from('tomorrow_actions').select(),
      );
      expect(actions!.single['source_type'], 'followup');
      final messages = await t.runAsync(
        () => client.from('followup_messages').select().eq('role', 'assistant'),
      );
      expect(actions.single['text'], messages!.single['suggested_action']);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      await press(find.text('View weekly report'));
      await visible('This week has limited journal material.');
      expect(find.text('1 journal day · 0 card draws'), findsOneWidget);
      await press(find.text(content));
      await waitFor(t, () => find.byType(SelectableText).evaluate().isNotEmpty);
      expect(
        t.widget<SelectableText>(find.byType(SelectableText)).data,
        content,
      );
      final reports = await t.runAsync(
        () => client.from('weekly_reports').select(),
      );
      expect(reports!.single['changes'][0]['citations'][0]['journalId'], id);
      await t.pumpAndSettle();
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
