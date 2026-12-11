import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_linux/path_provider_linux.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_linux/shared_preferences_linux.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/core/supabase/vela_supabase.dart';
import 'package:vela/app.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/onboarding/domain/user_profile.dart';

// flutter_tester has no iOS plugin host. Use the official disk-backed store
// with an isolated support directory, including when the test host is macOS.
class _SupportDirectory extends PathProviderLinux {
  _SupportDirectory(this.directory);
  final Directory directory;
  @override
  Future<String> getApplicationSupportPath() async => directory.path;
}

Future<SharedPreferences> openPreferences(Directory directory) async {
  SharedPreferences.resetStatic();
  SharedPreferencesStorePlatform.instance = SharedPreferencesLinux()
    ..pathProvider = _SupportDirectory(directory);
  return SharedPreferences.getInstance();
}

Directory isolatedDirectory() {
  final directory = Directory.systemTemp.createTempSync('vela-onboarding-');
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

UserProfile beijingProfile() => UserProfile(
  birthYear: 1995,
  birthMonth: 8,
  birthDay: 15,
  birthHour: 10,
  birthMinute: 30,
  birthCityId: 'beijing',
  birthCityZhName: '北京',
  birthCityEnName: 'Beijing',
  birthTimeZoneId: 'Asia/Shanghai',
  birthLongitude: 116.4074,
  realityAnswers: {'focus': 'Finish a sketchbook'},
  vision90Days: 'Draw every morning',
  createdAtUtc: DateTime.utc(2026, 1, 12),
);

Future<void> pumpVela(
  WidgetTester tester,
  SharedPreferences prefs, {
  String locale = 'en',
  String? region,
  Directory? journalDirectory,
  SupabaseClient? client,
}) async {
  tester.platformDispatcher.localeTestValue = Locale(locale, region);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  tester.platformDispatcher.localesTestValue = [Locale(locale, region)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        velaSupabaseProvider.overrideWithValue(client),
        sharedPreferencesProvider.overrideWithValue(prefs),
        journalDirectoryProvider.overrideWithValue(
          journalDirectory ?? isolatedDirectory(),
        ),
      ],
      child: const VelaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> selectVelaTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}
