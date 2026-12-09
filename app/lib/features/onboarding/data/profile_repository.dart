import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/vela_supabase.dart';
import '../domain/user_profile.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw StateError('Initialize SharedPreferences before starting Vela.'),
);
final profileRepositoryProvider = Provider(
  (ref) => ProfileRepository(
    ref.watch(sharedPreferencesProvider),
    ref.watch(velaSupabaseProvider),
  ),
);

class ProfileRepository {
  ProfileRepository(this.preferences, [this.client]);
  final SupabaseClient? client;
  final SharedPreferences preferences;
  String get _key => client == null
      ? 'onboarding.profile'
      : 'onboarding.profile.${client!.auth.currentUser!.id}';

  Future<void> importLocalCache() async {
    final profile = await importLegacyProfile(preferences, _key);
    final cloud = client;
    if (profile == null || cloud == null) return;
    await cloud
        .from('user_profiles')
        .upsert(
          {'user_id': cloud.auth.currentUser!.id, ...profile.toDatabaseRow()},
          onConflict: 'user_id',
          ignoreDuplicates: true,
        );
  }

  static Future<UserProfile?> importLegacyProfile(
    SharedPreferences preferences,
    String key,
  ) async {
    final scoped = preferences.getString(key);
    final data = scoped ?? preferences.getString('onboarding.profile');
    if (data == null) return null;
    final profile = UserProfile.fromJson(
      jsonDecode(data) as Map<String, dynamic>,
    );
    if (scoped == null && !await preferences.setString(key, data)) {
      throw StateError('Could not import profile');
    }
    return profile;
  }

  Future<void> syncFromCloud() async {
    final cloud = client!;
    final owner = cloud.auth.currentUser!.id;
    final key = _key;
    final row = await cloud
        .from('user_profiles')
        .select()
        .eq('user_id', owner)
        .maybeSingle();
    if (row == null) {
      if (!await preferences.remove(key)) {
        throw StateError('Could not clear profile');
      }
      return;
    }
    final profile = UserProfile.fromDatabaseRow(row);
    if (!await preferences.setString(key, jsonEncode(profile.toJson()))) {
      throw StateError('Could not store cloud profile');
    }
  }

  UserProfile? load() {
    if (client != null && client!.auth.currentUser == null) return null;
    final data = preferences.getString(_key);
    return data == null
        ? null
        : UserProfile.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }

  Future<void> save(UserProfile profile) async {
    final cloud = client;
    if (cloud != null && cloud.auth.currentUser == null) {
      await cloud.auth.signInAnonymously();
    }
    final key = _key;
    if (cloud != null) {
      await cloud.from('user_profiles').upsert({
        'user_id': cloud.auth.currentUser!.id,
        ...profile.toDatabaseRow(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    }
    if (!await preferences.setString(key, jsonEncode(profile.toJson()))) {
      throw StateError('Could not save profile');
    }
  }

  Future<void> clear() async {
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear profile');
    }
  }
}
