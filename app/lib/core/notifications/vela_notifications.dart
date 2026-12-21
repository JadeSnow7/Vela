import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationPermissionDenied implements Exception {}

// The plugin has a single response callback shared by all reminders.
class VelaNotifications {
  static final plugin = FlutterLocalNotificationsPlugin();
  static final _responses = StreamController<NotificationResponse>.broadcast();
  static Stream<NotificationResponse> get taps => _responses.stream;
  static bool get supported => Platform.isIOS || Platform.isAndroid;
  static Future<void>? _initialization;
  static bool _checkedLaunch = false;

  static Future<void> initialize() => _initialization ??= _initialize();

  static Future<void> _initialize() async {
    try {
      final ready = await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _responses.add,
      );
      // On iOS the return value is the permission result. Deferring all
      // requests returns false even after the response handler is registered.
      if (ready == null || (!Platform.isIOS && !ready)) {
        throw StateError('Notification initialization failed');
      }
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  static Future<void> handleLaunch() async {
    if (!supported || _checkedLaunch) return;
    _checkedLaunch = true;
    try {
      await initialize();
      final launch = await plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp == true && response != null) {
        _responses.add(response);
      }
    } catch (_) {
      // A notification failure must not prevent a normal launch.
    }
  }

  static Future<void> requestPermission() async {
    if (!supported) throw NotificationPermissionDenied();
    await initialize();
    final granted = Platform.isIOS
        ? await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true)
        : await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission();
    if (granted != true) throw NotificationPermissionDenied();
  }
}
