import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';
import '../domain/user_profile.dart';

final userProfileProvider =
    NotifierProvider<OnboardingController, UserProfile?>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<UserProfile?> {
  @override
  UserProfile? build() => ref.watch(profileRepositoryProvider).load();

  Future<void> saveProfile(UserProfile profile) async {
    await ref.read(profileRepositoryProvider).save(profile);
    state = profile;
  }

  Future<void> clearProfile() async {
    await ref.read(profileRepositoryProvider).clear();
    state = null;
  }
}
