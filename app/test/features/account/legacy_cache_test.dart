import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/features/account/account_service.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';

import '../../onboarding_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('linked providers include metadata when identities are empty', () {
    const user = User(
      id: 'owner',
      appMetadata: {
        'providers': ['google', 'anonymous', '', null, 'google'],
      },
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-12-01T00:00:00Z',
      identities: [],
    );
    expect(AccountService.linkedProviders(user), {'google'});
  });

  test(
    'profile import copies once and selects the current scoped vision',
    () async {
      final prefs = await openPreferences(isolatedDirectory());
      const key = 'onboarding.profile.owner';
      final profile = beijingProfile();
      await ProfileRepository(prefs).save(profile);
      expect(
        (await ProfileRepository.importLegacyProfile(prefs, key))!.vision90Days,
        profile.vision90Days,
      );
      expect(prefs.getString(key), prefs.getString('onboarding.profile'));
      final edited = jsonEncode({
        ...profile.toJson(),
        'vision90Days': 'Practice guitar',
      });
      await prefs.setString(key, edited);
      expect(
        (await ProfileRepository.importLegacyProfile(prefs, key))!.vision90Days,
        'Practice guitar',
      );
      expect(prefs.getString(key), edited);
    },
  );

  test(
    'journal import preserves edits and newer records across retries',
    () async {
      final source = isolatedDirectory();
      final legacy = JournalRepository(source);
      final target = JournalRepository(isolatedDirectory());
      final now = DateTime.now().toUtc();
      JournalEntry entry(String id, String content) => JournalEntry(
        id: id,
        localDateKey: journalDateKey(now),
        createdAtUtc: now,
        updatedAtUtc: now,
        content: content,
        moods: [],
        crisisTriggered: false,
        affirmation: null,
        microAction: null,
      );
      await legacy.save(entry('1', 'Original'));
      await legacy.save(entry('2', 'Legacy only'));
      await target.save(entry('1', 'Edited'));
      await target.save(entry('3', 'Newer'));
      await target.importLocalCache(source);
      await target.importLocalCache(source);
      expect(
        {for (final e in target.loadAll()) e.id: e.content},
        {'1': 'Edited', '2': 'Legacy only', '3': 'Newer'},
      );
    },
  );

  test(
    'deletion clears the cloud migration marker only for its owner',
    () async {
      final directory = isolatedDirectory();
      final prefs = await openPreferences(directory);
      final account = AccountService(prefs, directory);
      await prefs.setString('legacyCacheOwner', 'owner');
      await prefs.setBool('legacyCloudSynced', true);
      await prefs.setString(AccountService.pendingCleanup, 'other');
      await account.deleteAccount();
      expect(prefs.getBool('legacyCloudSynced'), isTrue);
      await prefs.setString(AccountService.pendingCleanup, 'owner');
      await account.deleteAccount();
      expect(prefs.containsKey('legacyCloudSynced'), isFalse);
    },
  );
}
