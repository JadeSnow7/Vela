import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../features/onboarding/data/profile_repository.dart';
import '../supabase/vela_supabase.dart';

final velaAnalyticsProvider = Provider((ref) {
  const key = String.fromEnvironment('POSTHOG_API_KEY');
  const host = String.fromEnvironment(
    'POSTHOG_HOST',
    defaultValue: 'https://us.i.posthog.com',
  );
  final prefs = ref.watch(sharedPreferencesProvider);
  final client = ref.watch(velaSupabaseProvider);
  return VelaAnalytics(
    apiKey: key,
    host: host,
    distinctId: () async {
      final existing =
          client?.auth.currentUser?.id ??
          prefs.getString('analytics.installation');
      if (existing != null) return existing;
      final id = const Uuid().v4();
      if (!await prefs.setString('analytics.installation', id)) {
        throw StateError('Installation ID unavailable');
      }
      return id;
    },
  );
});

class VelaAnalytics {
  VelaAnalytics({
    required this.apiKey,
    required this.host,
    required this.distinctId,
  });
  final String apiKey, host;
  final Future<String> Function() distinctId;

  Future<void> onboardingCompleted({
    required bool birthTimeKnown,
    required bool hasSelfContext,
  }) => _send('onboarding_completed', {
    'birth_time_known': birthTimeKnown,
    'has_self_context': hasSelfContext,
  });
  Future<void> journalSaved(int moods, bool voice, bool crisis) => _send(
    'journal_saved',
    {'mood_count': moods, 'used_voice': voice, 'crisis_triggered': crisis},
  );
  Future<void> arcCreated(bool hasSelfContext) =>
      _send('arc_created', {'has_self_context': hasSelfContext});
  Future<void> arcReminderChanged(int step, bool enabled) =>
      _send('arc_reminder_changed', {'step': step, 'enabled': enabled});
  Future<void> arcReminderOpened(int step) =>
      _send('arc_reminder_opened', {'step': step});
  Future<void> arcProfileUsed() => _send('arc_profile_used', {});
  Future<void> arcTouchpointOpened(int step, int? daysSincePrev) => _send(
    'arc_touchpoint_opened',
    {'step': step, 'days_since_prev': ?daysSincePrev},
  );
  Future<void> arcTouchpointCompleted(
    int step,
    int? daysSincePrev,
    int citationCount,
    bool limitedContext,
  ) => _send('arc_touchpoint_completed', {
    'step': step,
    'days_since_prev': ?daysSincePrev,
    'citation_count': citationCount,
    'limited_context': limitedContext,
  });
  Future<void> arcClosed(String outcome, int finalStep, String? feedbackTag) {
    if (!const {'completed', 'shelved', 'crisis_locked'}.contains(outcome) ||
        (feedbackTag != null &&
            !const {
              'clearer',
              'lighter',
              'still_thinking',
              'not_helpful',
            }.contains(feedbackTag))) {
      throw ArgumentError('Unknown Arc closure');
    }
    return _send('arc_closed', {
      'outcome': outcome,
      'final_step': finalStep,
      'feedback_tag': ?feedbackTag,
    });
  }

  Future<void> tarotDrawn(bool three) =>
      _send('tarot_drawn', {'spread_type': three ? 'three' : 'single'});
  Future<void> paywallViewed(bool followup) =>
      _send('paywall_viewed', {'source': followup ? 'followup' : 'tarot'});
  Future<void> accountLinked(String provider) {
    if (!const {'apple', 'google'}.contains(provider)) {
      throw ArgumentError('Unknown identity provider');
    }
    return _send('account_linked', {'provider': provider});
  }

  Future<void> purchaseCompleted(String productId, bool isSubscription) {
    if (!const {
      'vela_pro_monthly',
      'vela_pack_5',
      'vela_pack_15',
      'vela_pack_40',
    }.contains(productId)) {
      throw ArgumentError('Unknown store product');
    }
    return _send('purchase_completed', {
      'product_id': productId,
      'is_subscription': isSubscription,
    });
  }

  Future<void> purchaseRestored(bool hasActiveEntitlement) => _send(
    'purchase_restored',
    {'has_active_entitlement': hasActiveEntitlement},
  );

  Future<void> deepReadingCompleted(bool three, bool citations) => _send(
    'deep_reading_completed',
    {'spread_type': three ? 'three' : 'single', 'has_citations': citations},
  );
  Future<void> followupSent(bool journal, int turn) => _send('followup_sent', {
    'target_type': journal ? 'journal' : 'tarot',
    'turn_number': turn,
  });
  Future<void> weeklyReportViewed(int days, bool limited) => _send(
    'weekly_report_viewed',
    {'journal_days': days, 'limited_material': limited},
  );
  Future<void> tomorrowActionAdded(String type) {
    if (!const {
      'manual',
      'tarot',
      'followup',
      'weekly_report',
      'arc_step',
    }.contains(type)) {
      throw ArgumentError('Unknown action source');
    }
    return _send('tomorrow_action_added', {'source_type': type});
  }

  Future<void> _send(String event, Map<String, Object> properties) async {
    if (apiKey.isEmpty) return;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final id = await distinctId();
      final request = await client.postUrl(
        Uri.parse(host).resolve('/capture/'),
      );
      request.headers.contentType = ContentType.json;
      request.write(
        jsonEncode({
          'api_key': apiKey,
          'event': event,
          'distinct_id': id,
          'properties': properties,
        }),
      );
      final response = await request.close().timeout(
        const Duration(seconds: 5),
      );
      await response.drain<void>().timeout(const Duration(seconds: 5));
    } on Exception {
      // Telemetry is best effort. Never log a request or interrupt a user action.
      return;
    } finally {
      client.close(force: true);
    }
  }
}
