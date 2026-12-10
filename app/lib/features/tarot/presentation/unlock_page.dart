import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/analytics/vela_analytics.dart';
import '../../../l10n/app_localizations.dart';
import '../../billing/billing_service.dart';

({String renewal, String awaitingApproval}) storeNotices(
  AppLocalizations l, {
  required bool isAndroid,
}) => (
  renewal: isAndroid ? l.renewalNoticeAndroid : l.renewalNotice,
  awaitingApproval: isAndroid
      ? l.purchaseAwaitingApprovalAndroid
      : l.purchaseAwaitingApproval,
);

class UnlockPage extends ConsumerStatefulWidget {
  const UnlockPage({super.key, this.fromFollowup = false});
  final bool fromFollowup;
  @override
  ConsumerState<UnlockPage> createState() => _UnlockPageState();
}

class _UnlockPageState extends ConsumerState<UnlockPage> {
  bool busy = false;
  String? notice;
  @override
  void initState() {
    super.initState();
    unawaited(
      ref.read(velaAnalyticsProvider).paywallViewed(widget.fromFollowup),
    );
  }

  Future<void> transact(Package? package) async {
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      notice = null;
    });
    final actions = ref.read(billingServiceProvider);
    try {
      final result = package == null
          ? await actions.restorePurchases()
          : await actions.purchase(package);
      if (!mounted) return;
      setState(
        () => notice = switch (result) {
          BillingResult.synced =>
            package == null ? l.restoredNotice : l.purchaseNotice,
          BillingResult.pending => l.pendingNotice,
          BillingResult.cancelled => null,
          BillingResult.awaitingApproval => storeNotices(
            l,
            isAndroid: Platform.isAndroid,
          ).awaitingApproval,
          BillingResult.nothingToRestore => l.noRestoreNotice,
        },
      );
    } catch (_) {
      if (mounted) setState(() => notice = l.transactionFailed);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openLink(String address) async {
    final l = AppLocalizations.of(context);
    try {
      final uri = Uri.parse(address);
      if (uri.scheme != 'https' ||
          uri.host.isEmpty ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('Could not open public URL');
      }
    } catch (_) {
      if (mounted) setState(() => notice = l.linkFailed);
    }
  }

  String introText(AppLocalizations l, IntroductoryPrice intro) {
    final period = switch (intro.periodUnit) {
      PeriodUnit.day => l.storeDays(intro.periodNumberOfUnits),
      PeriodUnit.week => l.storeWeeks(intro.periodNumberOfUnits),
      PeriodUnit.month => l.storeMonths(intro.periodNumberOfUnits),
      PeriodUnit.year => l.storeYears(intro.periodNumberOfUnits),
      PeriodUnit.unknown => intro.period,
    };
    return l.introOffer(
      intro.price == 0 ? l.trialPrice : intro.priceString,
      period,
      intro.cycles,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), t = Theme.of(context).textTheme;
    final offerings = ref.watch(billingOfferingsProvider);
    final termsUrl = termsUrlForStore(
      isAndroid: Platform.isAndroid,
      configuredUrl: termsOfUseUrl,
    );
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 12,
          ),
          children: [
            Text(l.unlockReading, style: t.headlineLarge),
            const SizedBox(height: 12),
            Text(l.billingBenefit),
            ...offerings.when<List<Widget>>(
              skipLoadingOnRefresh: false,
              loading: () => [const LinearProgressIndicator()],
              error: (_, _) => [
                const SizedBox(height: 16),
                Text(l.storeUnavailable),
                OutlinedButton(
                  onPressed: () => ref.invalidate(billingOfferingsProvider),
                  child: Text(l.retryJournal),
                ),
              ],
              data: (packages) {
                final monthly = packages[BillingProduct.monthly]!;
                final intro = monthly.storeProduct.introductoryPrice;
                return [
                  const SizedBox(height: 24),
                  Text(l.monthlyOffer, style: t.titleLarge),
                  Text(l.monthlyDetail),
                  if (intro != null) Text(introText(l, intro)),
                  FilledButton(
                    onPressed: busy ? null : () => transact(monthly),
                    child: Text(
                      l.subscribePrice(monthly.storeProduct.priceString),
                    ),
                  ),
                  Text(storeNotices(l, isAndroid: Platform.isAndroid).renewal),
                  const SizedBox(height: 24),
                  Text(l.packOffer, style: t.titleLarge),
                  Text(l.packDetail),
                  for (final (product, count) in [
                    (BillingProduct.five, 5),
                    (BillingProduct.fifteen, 15),
                    (BillingProduct.forty, 40),
                  ])
                    OutlinedButton(
                      onPressed: busy
                          ? null
                          : () => transact(packages[product]!),
                      child: Text(
                        l.buyReadings(
                          packages[product]!.storeProduct.priceString,
                          count,
                        ),
                      ),
                    ),
                ];
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: busy ? null : () => transact(null),
              child: Text(l.restorePurchases),
            ),
            if (busy) const LinearProgressIndicator(),
            if (notice != null)
              Semantics(liveRegion: true, child: Text(notice!)),
            TextButton(
              onPressed: () => privacyPolicyUrl.isEmpty
                  ? context.push('/about')
                  : openLink(privacyPolicyUrl),
              child: Text(l.privacyPolicy),
            ),
            if (termsUrl != null)
              TextButton(
                onPressed: () => openLink(termsUrl),
                child: Text(l.termsOfUse),
              ),
            Text(l.purchaseDisclaimer, style: t.labelMedium),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/tomorrow'),
              child: Text(l.backToCards),
            ),
          ],
        ),
      ),
    );
  }
}
