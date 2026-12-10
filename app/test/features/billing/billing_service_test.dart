import 'package:flutter_test/flutter_test.dart';
import 'package:vela/core/analytics/vela_analytics.dart';
import 'package:vela/features/billing/billing_service.dart';

void main() {
  test('billing is enabled only with the current store’s API key', () {
    for (final (ios, android, appleKey, googleKey, expected) in [
      (true, false, 'apple', 'google', 'apple'),
      (false, true, 'apple', 'google', 'google'),
      (false, false, 'apple', 'google', ''),
      (true, false, '', 'google', ''),
      (false, true, 'apple', '', ''),
    ]) {
      final key = revenueCatApiKeyFor(
        isIos: ios,
        isAndroid: android,
        appleKey: appleKey,
        googleKey: googleKey,
      );
      expect(key, expected);
      expect(key.isNotEmpty, expected.isNotEmpty);
    }
  });

  test(
    'store IDs map to the products accepted by purchase analytics',
    () async {
      final analytics = VelaAnalytics(
        apiKey: '',
        host: '',
        distinctId: () async => fail('Disabled analytics accessed identity'),
      );
      for (final product in BillingProduct.values) {
        expect(baseProductId(product.productId), product.productId);
        await analytics.purchaseCompleted(
          baseProductId(product.productId),
          product == BillingProduct.monthly,
        );
      }
      const playId = 'vela_pro_monthly:monthly-base';
      expect(baseProductId(playId), BillingProduct.monthly.productId);
      await analytics.purchaseCompleted(baseProductId(playId), true);
    },
  );
}
