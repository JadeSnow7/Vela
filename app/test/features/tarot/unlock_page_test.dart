import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vela/core/router/app_router.dart';
import 'package:vela/features/billing/billing_service.dart';
import 'package:vela/features/onboarding/data/profile_repository.dart';
import 'package:vela/features/tarot/presentation/unlock_page.dart';
import 'package:vela/l10n/app_localizations.dart';

import '../../onboarding_test_support.dart';
import '../journal/journal_test.dart' show tap;

void main() {
  test(
    'store terms default to Apple on iOS and require custom terms on Android',
    () {
      expect(
        termsUrlForStore(isAndroid: false, configuredUrl: ''),
        appleStandardTerms,
      );
      for (final url in ['', appleStandardTerms]) {
        expect(termsUrlForStore(isAndroid: true, configuredUrl: url), isNull);
      }
      const custom = 'https://example.org/terms';
      for (final android in [true, false]) {
        expect(
          termsUrlForStore(isAndroid: android, configuredUrl: custom),
          custom,
        );
      }
    },
  );

  for (final language in ['en', 'zh']) {
    test(
      'unlock renewal and pending approval name the correct store ($language)',
      () {
        final l = lookupAppLocalizations(Locale(language));
        final android = storeNotices(l, isAndroid: true);
        final ios = storeNotices(l, isAndroid: false);
        expect(android.renewal, contains('Google Play'));
        expect(android.awaitingApproval, contains('Google Play'));
        expect(ios.renewal, contains('Apple'));
        expect(ios.awaitingApproval, contains('App Store'));
      },
    );
  }

  for (final width in [320.0, 390.0]) {
    for (final language in ['en', 'zh']) {
      testWidgets(
        'unconfigured store and privacy, $language at ${width}px / 200%',
        (t) async {
          final prefs = await openPreferences(isolatedDirectory());
          await ProfileRepository(prefs).save(beijingProfile());
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = Size(width, 950);
          t.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpVela(t, prefs, locale: language);
          final l = lookupAppLocalizations(Locale(language));
          final container = ProviderScope.containerOf(
            t.element(find.byType(Scaffold).first),
          );
          unawaited(container.read(routerProvider).push('/tarot/unlock'));
          await t.pumpAndSettle();
          expect(find.text(l.storeUnavailable), findsOneWidget);
          await tap(t, find.text(l.retryJournal));
          expect(find.text(l.storeUnavailable), findsOneWidget);
          expect(find.text(l.rewardOffer), findsNothing);
          await tap(t, find.text(l.restorePurchases));
          expect(find.text(l.transactionFailed), findsOneWidget);
          await tap(t, find.text(l.privacyPolicy));
          expect(find.text(l.privacyDataHeading), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}
