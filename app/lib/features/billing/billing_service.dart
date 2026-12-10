import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../core/supabase/vela_supabase.dart';
import '../tarot/data/tarot_repository.dart';

final billingServiceProvider = Provider(BillingService.new);
const privacyPolicyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');
const appleStandardTerms =
    'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
const termsOfUseUrl = String.fromEnvironment('TERMS_OF_USE_URL');

String? termsUrlForStore({
  required bool isAndroid,
  required String configuredUrl,
}) {
  final configured = configuredUrl.trim();
  final url = configured.isEmpty ? appleStandardTerms : configured;
  return isAndroid && url == appleStandardTerms ? null : url;
}

String revenueCatApiKeyFor({
  required bool isIos,
  required bool isAndroid,
  required String appleKey,
  required String googleKey,
}) {
  if (isIos) return appleKey;
  if (isAndroid) return googleKey;
  return '';
}

String baseProductId(String storeProductId) => storeProductId.split(':').first;

enum BillingProduct {
  monthly(r'$rc_monthly', 'vela_pro_monthly'),
  five('vela_pack_5', 'vela_pack_5'),
  fifteen('vela_pack_15', 'vela_pack_15'),
  forty('vela_pack_40', 'vela_pack_40');

  const BillingProduct(this.packageId, this.productId);
  final String packageId, productId;
}

enum BillingResult {
  synced,
  pending,
  awaitingApproval,
  cancelled,
  nothingToRestore,
}

final billingOfferingsProvider = FutureProvider(
  (ref) => ref.watch(billingServiceProvider).loadOfferings(),
  retry: (_, _) => null,
);

class BillingService {
  BillingService(this.ref);
  final Ref ref;
  static const _appleKey = String.fromEnvironment('REVENUECAT_APPLE_API_KEY');
  static const _googleKey = String.fromEnvironment('REVENUECAT_GOOGLE_API_KEY');
  static String get _apiKey => revenueCatApiKeyFor(
    isIos: Platform.isIOS,
    isAndroid: Platform.isAndroid,
    appleKey: _appleKey,
    googleKey: _googleKey,
  );
  static bool get enabled => _apiKey.isNotEmpty;
  static Future<void> configure(String? appUserId) async {
    if (!enabled ||
        appUserId == null ||
        !Uuid.isValidUUID(fromString: appUserId)) {
      return;
    }
    if (!await Purchases.isConfigured) {
      await Purchases.configure(
        PurchasesConfiguration(_apiKey)..appUserID = appUserId,
      );
    } else if (await Purchases.appUserID != appUserId) {
      await syncUser(appUserId);
    }
  }

  static Future<void> syncUser(String userId) async {
    if (enabled && await Purchases.isConfigured) await Purchases.logIn(userId);
  }

  static Future<void> logOut() async {
    if (enabled &&
        await Purchases.isConfigured &&
        !await Purchases.isAnonymous) {
      await Purchases.logOut();
    }
  }

  static Future<void> _requireUser(String? owner) async {
    if (!enabled ||
        owner == null ||
        !await Purchases.isConfigured ||
        await Purchases.appUserID != owner) {
      throw StateError('Store unavailable for this account');
    }
  }

  Future<Map<BillingProduct, Package>> loadOfferings() async {
    final owner = ref.read(velaSupabaseProvider)?.auth.currentUser?.id;
    await configure(owner);
    await _requireUser(owner);
    final offering = (await Purchases.getOfferings()).current;
    if (offering == null) throw StateError('Missing current offering');
    return {
      for (final product in BillingProduct.values)
        product: offering.availablePackages.singleWhere(
          (p) =>
              p.identifier == product.packageId &&
              baseProductId(p.storeProduct.identifier) == product.productId,
        ),
    };
  }

  Future<BillingResult> purchase(Package package) => _transact(package);
  Future<BillingResult> restorePurchases() => _transact(null);

  Future<BillingResult> _transact(Package? package) async {
    final repo = ref.read(tarotRepositoryProvider);
    final owner = repo.owner;
    await _requireUser(owner);
    final analytics = ref.read(velaAnalyticsProvider);
    final before = (await repo.entitlements())!;
    final subscription =
        package?.identifier == BillingProduct.monthly.packageId;
    try {
      if (repo.client?.auth.currentUser?.id != owner) {
        throw StateError('Account changed');
      }
      await _requireUser(owner);
      if (package == null) {
        final info = await Purchases.restorePurchases();
        final active = info.entitlements.active.containsKey('pro');
        unawaited(analytics.purchaseRestored(active));
        if (!active) {
          if (ref.mounted) ref.invalidate(entitlementsProvider);
          return BillingResult.nothingToRestore;
        }
        final expiration = info.entitlements.active['pro']!.expirationDate;
        if (before.subscribed &&
            (expiration == null ||
                !before.expires!.isBefore(DateTime.parse(expiration)))) {
          if (ref.mounted) ref.invalidate(entitlementsProvider);
          return BillingResult.synced;
        }
      } else {
        await Purchases.purchase(PurchaseParams.package(package));
        unawaited(
          analytics.purchaseCompleted(
            baseProductId(package.storeProduct.identifier),
            subscription,
          ),
        );
      }
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.paymentPendingError) {
        return BillingResult.awaitingApproval;
      }
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return BillingResult.cancelled;
      }
      rethrow;
    }
    try {
      for (var attempt = 0; attempt < 6; attempt++) {
        if (attempt > 0) {
          await Future<void>.delayed(Duration(milliseconds: 600 * attempt));
        }
        if (!ref.mounted || repo.client?.auth.currentUser?.id != owner) break;
        final after = (await repo.entitlements())!;
        if (package != null &&
                !subscription &&
                after.credits > before.credits ||
            (package == null || subscription) &&
                after.subscribed &&
                (!before.subscribed || after.expires != before.expires)) {
          return BillingResult.synced;
        }
      }
    } on Exception {
      // The store already confirmed. A failed server read must not prompt a second purchase.
      return BillingResult.pending;
    } finally {
      if (ref.mounted) ref.invalidate(entitlementsProvider);
    }
    return BillingResult.pending;
  }
}
