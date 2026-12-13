import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/analytics/vela_analytics.dart';
import '../billing/billing_service.dart';
import '../arc/arc_repository.dart';
import '../arc/arc_reminder_service.dart';
import 'native_credentials.dart';
import 'account_otp.dart';
import '../../core/supabase/vela_supabase.dart';
import '../journal/data/journal_repository.dart';
import '../journal/data/morning_reminder_service.dart';
import '../onboarding/data/profile_repository.dart';
import '../tarot/data/tarot_repository.dart';

final accountServiceProvider = Provider(
  (ref) => AccountService(
    ref.watch(sharedPreferencesProvider),
    ref.watch(journalDirectoryProvider),
    ref.watch(velaSupabaseProvider),
    ref.watch(velaAnalyticsProvider),
  ),
);

class AppleDeletionRequiresIos implements Exception {}

bool requiresAppleDeletionCode(Set<String> providers, {required bool isIos}) {
  if (!providers.contains('apple')) return false;
  if (!isIos) throw AppleDeletionRequiresIos();
  return true;
}

class AccountService {
  AccountService(this.prefs, this.directory, [this.client, this.analytics]);
  final VelaAnalytics? analytics;
  final SharedPreferences prefs;
  final Directory directory;
  final SupabaseClient? client;
  static const pendingCleanup = 'account.pendingLocalCleanup';
  static bool hasPendingCleanup(SharedPreferences prefs) =>
      prefs.get(pendingCleanup) == true || prefs.get(pendingCleanup) is String;

  Set<String> get providers => linkedProviders(client?.auth.currentUser);

  static Set<String> linkedProviders(User? user) {
    final metadata = user?.appMetadata['providers'];
    return {
      for (final provider in [
        for (final identity in user?.identities ?? <UserIdentity>[])
          identity.provider,
        if (metadata is List) ...metadata.whereType<String>(),
      ])
        if (provider.isNotEmpty && provider != 'anonymous') provider,
    };
  }

  bool get needsHydration {
    final previous = prefs.getString('account.switchFrom');
    return previous != null &&
        client?.auth.currentUser != null &&
        previous != client!.auth.currentUser!.id;
  }

  Future<void> hydrateAccount() async {
    final cloud = client!;
    await ArcReminderService.cancel();
    // Write the profile last so an interrupted first sync never opens a half-loaded account.
    await JournalRepository(directory, cloud).syncFromCloud();
    await ArcRepository(directory, cloud).syncFromCloud();
    await BillingService.syncUser(cloud.auth.currentUser!.id);
    await ProfileRepository(prefs, cloud).syncFromCloud();
    if (!await prefs.remove('account.switchFrom')) {
      throw StateError('Could not finish account switch');
    }
  }

  Future<void> connect(
    OAuthProvider provider,
    Future<bool> Function() confirmSwitch,
  ) async {
    final auth = client!.auth;
    if (auth.currentUser == null) await auth.signInAnonymously();
    final owner = auth.currentUser!.id;
    var credential = await credentialsFor(provider);
    try {
      final response = await auth.linkIdentityWithIdToken(
        provider: provider,
        idToken: credential.idToken,
        nonce: credential.nonce,
        accessToken: credential.accessToken,
      );
      if (response.user?.id != owner) {
        throw StateError('Linked account changed');
      }
    } on AuthException catch (e) {
      if (e.code != 'identity_already_exists') rethrow;
      if (!await confirmSwitch()) return;
      if (provider == OAuthProvider.apple) {
        final fresh = await credentialsFor(provider);
        if (fresh.subject == null || fresh.subject != credential.subject) {
          throw StateError('Apple account changed');
        }
        credential = fresh;
      }
      if (!await prefs.setString('account.switchFrom', owner)) {
        throw StateError('Could not record account switch');
      }
      try {
        await auth.signInWithIdToken(
          provider: provider,
          idToken: credential.idToken,
          nonce: credential.nonce,
          accessToken: credential.accessToken,
        );
      } catch (_) {
        if (auth.currentUser?.id == owner &&
            !await prefs.remove('account.switchFrom')) {
          throw StateError('Could not cancel account switch');
        }
        rethrow;
      }
      await hydrateAccount();
      return;
    }
    unawaited(analytics?.accountLinked(provider.name));
    await BillingService.syncUser(owner);
  }

  Future<void> requestOtp(
    AccountOtpChannel channel,
    String contact, {
    required bool bind,
    required String owner,
  }) async {
    final auth = client!.auth;
    final current = auth.currentUser;
    if (current?.id != owner) throw StateError('Account changed');
    final email = channel == AccountOtpChannel.email ? contact : null;
    final phone = channel == AccountOtpChannel.phone ? contact : null;
    if (bind) {
      if (channel.contact(current)?.isNotEmpty == true) {
        throw StateError('Contact is already set');
      }
      await auth.updateUser(UserAttributes(email: email, phone: phone));
    } else {
      await auth.signInWithOtp(
        email: email,
        phone: phone,
        shouldCreateUser: false,
      );
    }
  }

  Future<void> confirmOtp(
    AccountOtpChannel channel,
    String contact,
    String code, {
    required bool bind,
    required String owner,
  }) async {
    final auth = client!.auth;
    if (auth.currentUser?.id != owner) throw StateError('Account changed');
    if (!bind && !await prefs.setString('account.switchFrom', owner)) {
      throw StateError('Could not record account switch');
    }
    try {
      final result = await auth.verifyOTP(
        email: channel == AccountOtpChannel.email ? contact : null,
        phone: channel == AccountOtpChannel.phone ? contact : null,
        token: code,
        type: channel.type(bind: bind),
      );
      final user = result.user;
      if (result.session == null ||
          user == null ||
          !channel.verified(user, contact) ||
          (bind && user.id != owner)) {
        throw StateError('Contact was not verified');
      }
    } catch (_) {
      if (!bind && auth.currentUser?.id == owner) {
        await prefs.remove('account.switchFrom');
      }
      rethrow;
    }
    if (bind) {
      unawaited(analytics?.accountLinked(channel.name));
      await BillingService.syncUser(owner);
    } else if (needsHydration) {
      await hydrateAccount();
    } else {
      await prefs.remove('account.switchFrom');
    }
  }

  Future<void> signOut() async {
    await ArcReminderService.cancel();
    final auth = client!.auth;
    if (providers.contains('google') && isGoogleConfigured) {
      await initializeGoogle();
      await GoogleSignIn.instance.signOut();
    }
    await BillingService.logOut();
    try {
      await auth.signOut(scope: SignOutScope.local);
    } finally {
      if (auth.currentUser == null) {
        await ArcReminderService.cancel();
        final guest = await auth.signInAnonymously();
        if (!await prefs.remove('account.switchFrom')) {
          throw StateError('Could not close account switch');
        }
        await BillingService.syncUser(guest.user!.id);
      }
    }
  }

  Directory get _exports =>
      Directory.fromUri(directory.uri.resolve('vela-exports/'));

  Future<({File file, bool cloudIncluded})> exportData() async {
    final owner = client?.auth.currentUser!.id;
    final localTarot = TarotRepository(directory, client);
    var profile = ProfileRepository(prefs, client).load()?.toDatabaseRow();
    final rows = <String, List<Map<String, dynamic>>>{
      'journal_entries': JournalRepository(
        directory,
        client,
      ).loadAll().map((e) => e.toDatabaseRow(owner)).toList(),
      'tarot_readings': localTarot.cachedReadings(),
      'tomorrow_actions': localTarot.cachedActions(),
      for (final table in ArcRepository.tables)
        table: ArcRepository(directory, client).cached(table),
      'followup_threads': [],
      'followup_messages': [],
      'weekly_reports': [],
    };
    var cloudIncluded = false;
    if (owner != null) {
      try {
        final remoteProfile = await client!
            .from('user_profiles')
            .select()
            .eq('user_id', owner)
            .maybeSingle();
        for (final table in rows.keys.toList()) {
          final merged = {
            for (final row in rows[table]!) row['id'] as String: row,
          };
          for (var offset = 0; ; offset += 500) {
            final page = await client!
                .from(table)
                .select()
                .eq('user_id', owner)
                .order('id')
                .range(offset, offset + 499);
            for (final row in page) {
              merged[row['id'] as String] = row;
            }
            if (page.length < 500) break;
          }
          rows[table] = merged.values.toList();
        }
        if (remoteProfile != null) {
          profile = remoteProfile.cast<String, Object?>();
        }
        cloudIncluded = true;
      } on SocketException {
        cloudIncluded = false;
      } on TimeoutException {
        cloudIncluded = false;
      }
    }
    final data = {
      'version': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'cloud_included': cloudIncluded,
      'profile': profile,
      ...rows,
    };
    await _exports.create(recursive: true);
    final staging = await _exports.createTemp('share-');
    final file = File.fromUri(staging.uri.resolve('vela-data.json'));
    try {
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
        flush: true,
      );
      return (file: file, cloudIncluded: cloudIncluded);
    } catch (_) {
      await staging.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> deleteAccount() async {
    await ArcReminderService.cancel();
    final cloud = client;
    final pending = prefs.get(pendingCleanup);
    final owner = pending is String ? pending : cloud?.auth.currentUser?.id;
    final legacy =
        owner == null || prefs.getString('legacyCacheOwner') == owner;
    if (cloud != null && !hasPendingCleanup(prefs)) {
      final code = requiresAppleDeletionCode(providers, isIos: Platform.isIOS)
          ? (await SignInWithApple.getAppleIDCredential(scopes: []))
                .authorizationCode
          : null;
      final result = await cloud.functions.invoke(
        'delete-account',
        body: {'confirm': true, 'apple_authorization_code': ?code},
      );
      if (result.status != 200 ||
          result.data is! Map ||
          result.data['deleted'] != true) {
        throw StateError('Account deletion was not confirmed');
      }
      if (!await prefs.setString(pendingCleanup, owner!)) {
        throw StateError('Could not persist deletion confirmation');
      }
    }
    await BillingService.logOut();
    if (cloud?.auth.currentSession != null) {
      await cloud!.auth.signOut(scope: SignOutScope.local);
    }
    // An in-flight write can finish after sign-out but must never recreate a deleted cache.
    await ArcRepository.finishPendingWrites(directory, owner);
    await ArcReminderService.cancel();
    await MorningReminderService(prefs).cancelForDeletion();
    final cacheName = RegExp(
      r'^(journal_entries|tarot_readings|tomorrow_actions|weekly_reports|followup_threads|followup_messages|reflection_arcs|arc_touchpoints)(?:\.([0-9a-fA-F-]+))?\.json(\.tmp)?$',
    );
    for (final file in directory.listSync()) {
      final match = cacheName.firstMatch(file.uri.pathSegments.last);
      if (file is File &&
          match != null &&
          (match.group(2) == owner ||
              legacy && match.group(2) == null ||
              pending == true && owner == null)) {
        await file.delete();
      }
    }
    if (await _exports.exists()) await _exports.delete(recursive: true);
    for (final key in prefs.getKeys()) {
      if (key == pendingCleanup) continue;
      if (pending != true &&
          key.startsWith('onboarding.profile.') &&
          key != 'onboarding.profile.$owner') {
        continue;
      }
      if (!legacy &&
          const {
            'legacyCacheOwner',
            'legacyCacheImported',
            'legacyCloudSynced',
            'localTarotImported',
            'onboarding.profile',
          }.contains(key)) {
        continue;
      }
      if (!await prefs.remove(key)) {
        throw StateError('Could not clear local preference');
      }
    }
    if (!await prefs.remove(pendingCleanup)) {
      throw StateError('Could not finish local cleanup');
    }
  }
}
