// Run with flutter test test_live/journal_crisis_test.dart while the local Edge Function is serving.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/crisis_detector.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/journal/domain/journal_feedback_service.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../test/features/journal/journal_test.dart' show tap;
import '../test/onboarding_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // flutter_test blocks outgoing HTTP by default. This suite uses the real local stack.
  HttpOverrides.global = null;

  late SupabaseClient client;
  late Directory dir;
  late SharedPreferences prefs;
  setUp(() async {
    final status = await Process.run('supabase', [
      'status',
      '-o',
      'json',
    ], workingDirectory: '..');
    expect(status.exitCode, 0, reason: 'Local Supabase must be running');
    final config = jsonDecode(status.stdout as String) as Map<String, dynamic>;
    final url = config['API_URL'] as String;
    expect(Uri.parse(url).host, isIn(['localhost', '127.0.0.1', '::1']));
    client = SupabaseClient(url, config['ANON_KEY'] as String);
    final admin = SupabaseClient(url, config['SERVICE_ROLE_KEY'] as String);
    dir = isolatedDirectory();
    prefs = await openPreferences(dir);
    final user = (await client.auth.signInAnonymously()).user!;
    addTearDown(() async {
      try {
        await admin.auth.admin.deleteUser(user.id);
      } finally {
        await client.dispose();
        await admin.dispose();
      }
    });
    await ProfileRepository(prefs, client).save(beijingProfile());
    expect(
      (await client.from('user_profiles').select().single())['user_id'],
      user.id,
    );
  });
  test(
    'legacy journal sync preserves cloud edits when toggling an action',
    () async {
      final local = JournalRepository(dir);
      final cloud = JournalRepository(dir, client);
      final now = DateTime.now().toUtc();
      final legacyId = now.microsecondsSinceEpoch.toString();
      const content = '今天在测试界面上勾选了写完的微行动。';
      final feedback = await LocalJournalFeedbackService().generate(
        entryId: legacyId,
        content: content,
        moods: [],
        profile: null,
        locale: const Locale('zh'),
        nowUtc: now,
      );
      await local.save(
        JournalEntry(
          id: legacyId,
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
      await cloud.importLocalCache(dir);
      expect(cloud.loadAll().single.id, legacyId);
      expect(
        (await client.from('journal_entries').select().single())['content'],
        content,
      );
      await cloud.setMicroActionDone(legacyId, true);
      final first = await client.from('journal_entries').select().single();
      final remoteId = remoteJournalId(legacyId, client.auth.currentUser!.id);
      expect(first['id'], remoteId);
      expect(first['micro_action_done'], true);
      const edit = '补充记录：这项行动已在另一台设备上更新。';
      await client
          .from('journal_entries')
          .update({'content': edit})
          .eq('id', remoteId);
      await cloud.importLocalCache(dir);
      await cloud.setMicroActionDone(legacyId, false);
      final updated = await client.from('journal_entries').select().single();
      expect(updated['content'], edit);
      expect(updated['micro_action_done'], false);
      expect(cloud.loadAll().single.microActionDone, false);
      expect(await client.from('ai_usage_logs').select(), isEmpty);
    },
  );
  testWidgets('model-only crisis decision opens care from the composer', (
    t,
  ) async {
    await pumpVela(
      t,
      prefs,
      locale: 'zh',
      region: 'CN',
      journalDirectory: dir,
      client: client,
    );
    final l = lookupAppLocalizations(const Locale('zh'));
    await selectVelaTab(t, l.tabRecord);
    await tap(t, find.text(l.writeEntry));
    const content = '我已经写好遗书，把遗物分给了朋友。我决定今晚让自己的生命永远停在这里，身边也没人能阻止我。';
    expect(CrisisDetector.detect(content), isFalse);
    await t.enterText(find.byType(TextField), content);
    await tap(t, find.text(l.saveEntry), settle: false);
    final deadline = DateTime.now().add(const Duration(seconds: 100));
    while (find.text(l.crisisHeading).evaluate().isEmpty &&
        DateTime.now().isBefore(deadline)) {
      if (find.text(l.journalFeedbackError).evaluate().isNotEmpty) {
        fail('Journal service failed');
      }
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(find.text(l.crisisHeading), findsOneWidget);
    expect(find.text(l.affirmationHeading), findsNothing);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(
      JournalRepository(dir, client).loadAll().single.crisisTriggered,
      isTrue,
    );
    await t.runAsync(() async {
      final row = await client.from('journal_entries').select().single();
      expect(row['crisis_triggered'], true);
      expect(row['affirmation'], isNull);
      expect(row['micro_action'], isNull);
      expect(await client.from('memory_chunks').select(), isEmpty);
      final usage = await client
          .from('ai_usage_logs')
          .select('model,input_tokens,output_tokens,estimated_cost_usd,status');
      expect(usage.single['status'], 'success');
      // Only non-sensitive billing fields are emitted.
      stdout.writeln('Crisis model usage: ${jsonEncode(usage)}');
    });
  });
}
