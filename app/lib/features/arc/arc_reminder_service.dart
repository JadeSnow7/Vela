import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/notifications/vela_notifications.dart';
import '../../l10n/app_localizations.dart';
import '../bazi/true_solar_time.dart';
import 'arc_models.dart';

DateTime arcReminderAt(DateTime eligibleAt, String zoneId, int minutes) {
  ensureTimeZonesInitialized();
  final zone = tz.getLocation(zoneId);
  final day = tz.TZDateTime.from(eligibleAt, zone);
  final chosen = tz.TZDateTime(
    zone,
    day.year,
    day.month,
    day.day,
    minutes ~/ 60,
    minutes % 60,
  );
  // A late entry can keep the next step locked past the preferred time.
  return chosen.isBefore(eligibleAt) ? eligibleAt : chosen.toUtc();
}

class ArcReminderService {
  static const id = 2;
  static Future<void> _pending = Future.value();

  static String payload(ReflectionArc arc) => 'arc:${arc.id}:${arc.step}';

  static bool matches(NotificationResponse tap, ReflectionArc? active) =>
      tap.id == id &&
      active != null &&
      active.step > 0 &&
      active.status == ArcStatus.active &&
      tap.payload == payload(active);

  static int? load(SharedPreferences prefs, String arcId) =>
      prefs.getInt('arc.reminder.$arcId');

  // Keep cancellation, refresh and user edits ordered, including during sign-out.
  static Future<void> _enqueue(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.catchError((Object _) {
      // Background reconciliation is best effort. Edits await the original result.
    });
    return result;
  }

  static Future<void> cancel() {
    if (!VelaNotifications.supported) return Future.value();
    _enqueue(() async {
      await VelaNotifications.initialize();
      await VelaNotifications.plugin.cancel(id: id);
    });
    return _pending;
  }

  static Future<void> reconcile(
    SharedPreferences prefs,
    ReflectionArc? arc,
    DateTime? eligibleAt,
    AppLocalizations l,
  ) {
    if (!VelaNotifications.supported) return Future.value();
    if (arc == null || eligibleAt == null) return cancel();
    _enqueue(() => _schedule(arc, eligibleAt, load(prefs, arc.id), l));
    return _pending;
  }

  static Future<void> update(
    SharedPreferences prefs,
    ReflectionArc arc,
    DateTime eligibleAt,
    int? minutes,
    AppLocalizations l,
  ) => _enqueue(() async {
    final key = 'arc.reminder.${arc.id}';
    final previous = load(prefs, arc.id);
    await _schedule(arc, eligibleAt, minutes, l);
    try {
      final saved = minutes == null
          ? await prefs.remove(key)
          : await prefs.setInt(key, minutes);
      if (!saved) throw StateError('Could not save reminder');
    } catch (_) {
      await _schedule(arc, eligibleAt, previous, l);
      rethrow;
    }
  });

  static Future<void> _schedule(
    ReflectionArc arc,
    DateTime eligibleAt,
    int? minutes,
    AppLocalizations l,
  ) async {
    await VelaNotifications.initialize();
    final plugin = VelaNotifications.plugin;
    final target = minutes == null
        ? null
        : arcReminderAt(eligibleAt, arc.timeZoneId, minutes);
    if (target == null || !target.isAfter(DateTime.now())) {
      await plugin.cancel(id: id);
      return;
    }
    await plugin.zonedSchedule(
      id: id,
      title: l.arcReminderTitle,
      body: l.arcReminderBody,
      payload: payload(arc),
      scheduledDate: tz.TZDateTime.from(target, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'vela_arc_reminder',
          l.arcReminderTitle,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
