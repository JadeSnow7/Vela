import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../bazi/true_solar_time.dart';

class ArcReminderService {
  static const id = 2;
  static Future<void> _pending = Future.value();

  static Future<void> cancel() => reconcile(null, null);
  static Future<void> reconcile(DateTime? eligibleAt, AppLocalizations? l) {
    // Account cancellation must follow any schedule already in flight.
    if (!Platform.isAndroid && !Platform.isIOS) return Future.value();
    return _pending = _pending.then((_) async {
      final plugin = FlutterLocalNotificationsPlugin();
      try {
        final ready = await plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
        );
        if (ready != true) return;
        if (eligibleAt == null || !eligibleAt.isAfter(DateTime.now())) {
          await plugin.cancel(id: id);
          return;
        }
        final granted = Platform.isIOS
            ? (await plugin
                      .resolvePlatformSpecificImplementation<
                        IOSFlutterLocalNotificationsPlugin
                      >()
                      ?.checkPermissions())
                  ?.isEnabled
            : await plugin
                  .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin
                  >()
                  ?.areNotificationsEnabled();
        if (granted != true) return;
        ensureTimeZonesInitialized();
        await plugin.zonedSchedule(
          id: id,
          title: l!.arcReminderTitle,
          body: l.arcReminderBody,
          scheduledDate: tz.TZDateTime.from(eligibleAt, tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'vela_arc_reminder',
              l.arcReminderTitle,
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } on Object {
        // Notifications are optional. The server has already committed the step.
        return;
      }
    });
  }
}
