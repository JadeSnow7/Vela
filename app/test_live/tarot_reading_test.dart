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
import 'package:vela/features/tarot/data/tarot_repository.dart';
import 'package:vela/features/tarot/presentation/widgets/tarot_card_widget.dart';

import '../test/features/journal/journal_test.dart' show tap;
import '../test/onboarding_test_support.dart';

class _LiveHttpOverrides extends HttpOverrides {
  final _clients = <HttpClient>[];

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context)..idleTimeout = Duration.zero;
    _clients.add(client);
    return client;
  }

  void closeClients() {
    for (final client in _clients) {
      client.close(force: true);
    }
    _clients.clear();
  }
}

Future<void> waitFor(WidgetTester t, bool Function() ready) async {
  final end = DateTime.now().add(const Duration(seconds: 110));
  while (!ready() && DateTime.now().isBefore(end)) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await t.pump(const Duration(milliseconds: 80));
  }
  expect(
    ready(),
    true,
    reason: t
        .widgetList<Text>(find.byType(Text))
        .map((w) => w.data)
        .whereType<String>()
        .join(' / '),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final previousHttpOverrides = HttpOverrides.current;
  final liveHttpOverrides = _LiveHttpOverrides();
  late Directory dir;
  late SharedPreferences prefs;
  late SupabaseClient client, admin;
  const content =
      'Today I checked how the app stores a drawn card. I want to trace the saved card back to the original journal before finishing the integration test.';
  tearDown(() {
    try {
      liveHttpOverrides.closeClients();
    } finally {
      HttpOverrides.global = previousHttpOverrides;
    }
  });
  setUp(() async {
    HttpOverrides.global = liveHttpOverrides;
    final cfg = jsonDecode(
      (await Process.run('supabase', [
        'status',
        '-o',
        'json',
      ], workingDirectory: '..')).stdout,
    );
    final url = cfg['API_URL'] as String;
    expect(Uri.parse(url).host, isIn(['localhost', '127.0.0.1', '::1']));
    client = SupabaseClient(url, cfg['ANON_KEY']);
    admin = SupabaseClient(url, cfg['SERVICE_ROLE_KEY']);
    final owner = (await client.auth.signInAnonymously()).user!.id;
    addTearDown(() async {
      try {
        await admin.auth.admin.deleteUser(owner);
      } finally {
        await client.dispose();
        await admin.dispose();
      }
    });
    dir = isolatedDirectory();
    prefs = await openPreferences(dir);
    await ProfileRepository(prefs, client).save(beijingProfile());
  });
  testWidgets('zero balance opens unlock and returns to the same free card', (
    t,
  ) async {
    await t.runAsync(() async {
      await client.rpc('get_my_entitlements');
      await admin
          .from('user_entitlements')
          .update({'free_deep_readings_remaining': 0})
          .eq('user_id', client.auth.currentUser!.id);
    });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 1050);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await pumpVela(t, prefs, journalDirectory: dir, client: client);
    await tap(t, find.text('Tomorrow'));
    final entitlement = await t.runAsync(
      () => TarotRepository(dir, client).entitlements(),
    );
    expect(entitlement!.available, false);
    await waitFor(t, () => find.text('Unlock readings').evaluate().isNotEmpty);
    await tap(t, find.byType(TarotCardWidget));
    await waitFor(
      t,
      () => t.widget<FilledButton>(find.byType(FilledButton)).onPressed != null,
    );
    await tap(t, find.text('Read with my journal'));
    expect(find.text('Monthly subscription · Recommended'), findsOneWidget);
    await tap(t, find.text('Back to card meanings'));
    expect(
      t.widget<TarotCardWidget>(find.byType(TarotCardWidget)).revealed,
      true,
    );
  });
  testWidgets(
    'real reading opens cited original and adds one synced action to Tomorrow',
    (t) async {
      final id = newJournalId(), now = DateTime.now().toUtc();
      await t.runAsync(() async {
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
        final indexing = await Process.run('node', [
          '--input-type=module',
          '-e',
          "import {indexOriginal} from './supabase/tests/local_stack.mjs';await indexOriginal(...process.argv.slice(1));",
          client.auth.currentUser!.id,
          id,
        ], workingDirectory: '..');
        expect(indexing.exitCode, 0, reason: indexing.stderr.toString());
      });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 1050);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await pumpVela(t, prefs, journalDirectory: dir, client: client);
      await tap(t, find.text('Tomorrow'));
      await t.enterText(
        find.byType(TextField).first,
        'How should I trace the saved card back to my original journal in this integration test?',
      );
      await tap(t, find.byType(TarotCardWidget));
      await waitFor(
        t,
        () =>
            t.widget<FilledButton>(find.byType(FilledButton)).onPressed != null,
      );
      await tap(t, find.text('Read with my journal'), settle: false);
      await waitFor(t, () => find.text(content).evaluate().isNotEmpty);
      await tap(t, find.text(content));
      expect(find.byType(SelectableText), findsOneWidget);
      expect(
        t.widget<SelectableText>(find.byType(SelectableText)).data,
        content,
      );
      await t.pageBack();
      await t.pumpAndSettle();
      await tap(t, find.text('Add to tomorrow'));
      await waitFor(
        t,
        () => find.text('✓ Added to tomorrow').evaluate().isNotEmpty,
      );
      final rows = await t.runAsync(
        () => client.from('tomorrow_actions').select(),
      );
      final action = rows!.single['text'] as String;
      expect(
        File('${dir.path}/tomorrow_actions.${client.auth.currentUser!.id}.json')
            .readAsStringSync(),
        contains(action),
      );
      await t.pageBack();
      await t.pumpAndSettle();
      await tap(t, find.text('Tomorrow’s actions'));
      await tap(t, find.text(action));
      await waitFor(
        t,
        () => t
            .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
            .any((c) => c.value == true),
      );
      await tap(t, find.text('Past'));
      await waitFor(t, () => find.text(content).evaluate().isNotEmpty);
      final tiles = t.widgetList<ListTile>(find.byType(ListTile)).toList();
      expect(tiles.length, 2);
      await tap(t, find.byType(ListTile).first);
      await waitFor(
        t,
        () => find.text('From your journal').evaluate().isNotEmpty,
      );
      await t.runAsync(() async {
        final usage = await client
            .from('ai_usage_logs')
            .select(
              'model,input_tokens,output_tokens,estimated_cost_usd,status',
            );
        stdout.writeln('Flutter model usage ${jsonEncode(usage)}');
        expect((await TarotRepository(dir, client).entitlements())!.free, 2);
      });
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
