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
    final original = preferences.getString(ProfileRepository(preferences)._key);
    if (original != null && !await preferences.setString(_key, original)) {
      throw StateError('Could not import profile');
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
    if (cloud != null) {
      if (cloud.auth.currentUser == null) await cloud.auth.signInAnonymously();
      await cloud.from('user_profiles').upsert({
        'user_id': cloud.auth.currentUser!.id,
        ...profile.toDatabaseRow(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    }
    if (!await preferences.setString(_key, jsonEncode(profile.toJson()))) {
      throw StateError('Could not save profile');
    }
  }

  Future<void> clear() async {
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear profile');
    }
  }
}
