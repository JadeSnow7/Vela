import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../bazi/true_solar_time.dart';
import 'arc_models.dart';
import 'arc_repository.dart';

String arcStepLabel(AppLocalizations l, int step) =>
    [l.arcStepOne, l.arcStepTwo, l.arcStepThree, l.arcStepFour][step - 1];
String arcFeedbackLabel(AppLocalizations l, ArcClosureFeedback choice) =>
    switch (choice) {
      ArcClosureFeedback.clearer => l.arcClearer,
      ArcClosureFeedback.lighter => l.arcLighter,
      ArcClosureFeedback.stillThinking => l.arcThinking,
      ArcClosureFeedback.notHelpful => l.arcUnhelpful,
    };
String arcWaitLabel(AppLocalizations l, ReflectionArc arc, DateTime at) =>
    l.arcWait(arcTimeLabel(l, arc, at));

String arcTimeLabel(AppLocalizations l, ReflectionArc arc, DateTime at) {
  ensureTimeZonesInitialized();
  final local = tz.TZDateTime.from(at, tz.getLocation(arc.timeZoneId));
  return '${DateFormat.MMMd(l.localeName).add_jm().format(local)} ${local.timeZoneName}';
}

String arcErrorLabel(AppLocalizations l, Object? e) =>
    switch (e is ArcFailure ? e.code : e) {
      'offline' => l.arcOffline,
      'cache' => l.arcCacheError,
      'sync' => l.arcSyncError,
      'invalid_request' || 'http_400' => l.arcInvalid,
      'invalid_timezone' => l.arcZoneError,
      'entitlement_required' => l.arcEntitlement,
      'not_found' || 'arc_unavailable' => l.arcMissing,
      'request_conflict' ||
      'wrong_step' ||
      'arc_closed' ||
      'arc_changed' ||
      'not_active' ||
      'not_completed' ||
      'feedback_conflict' => l.arcConflict,
      'active_arc_exists' => l.arcActiveExists,
      'in_progress' => l.arcBusy,
      'daily_limit' => l.arcLimit,
      _ => l.arcGenerationError,
    };
