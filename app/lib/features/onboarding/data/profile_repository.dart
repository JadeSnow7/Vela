import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/user_profile.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw StateError('Initialize SharedPreferences before starting Vela.'),
);
final profileRepositoryProvider = Provider(
  (ref) => ProfileRepository(ref.watch(sharedPreferencesProvider)),
);

class ProfileRepository {
  ProfileRepository(this.preferences);
  final SharedPreferences preferences;
  static const _key = 'onboarding.profile';

  UserProfile? load() {
    final data = preferences.getString(_key);
    return data == null
        ? null
        : UserProfile.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }

  Future<void> save(UserProfile profile) async {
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
