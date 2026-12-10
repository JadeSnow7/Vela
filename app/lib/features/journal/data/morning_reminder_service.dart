import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../l10n/app_localizations.dart';
import '../../bazi/true_solar_time.dart';

class MorningReminderSettings {
  const MorningReminderSettings({
    this.enabled = false,
    this.hour = 8,
    this.minute = 30,
  });
  final bool enabled;
  final int hour, minute;

  factory MorningReminderSettings.fromJson(Object? raw) {
    if (raw
        case {'enabled': bool enabled, 'hour': int hour, 'minute': int minute}
        when hour >= 0 && hour < 24 && minute >= 0 && minute < 60) {
      return MorningReminderSettings(
        enabled: enabled,
        hour: hour,
        minute: minute,
      );
    }
    throw const FormatException('Invalid morning reminder settings');
  }

  Map<String, Object> toJson() => {
    'enabled': enabled,
    'hour': hour,
    'minute': minute,
  };
}

class NotificationPermissionDenied implements Exception {}

class MorningReminderService {
  MorningReminderService(this.preferences);
  final SharedPreferences preferences;
  final _notifications = FlutterLocalNotificationsPlugin();
  static const _id = 1;
  static const _key = 'journal.morningReminder';
  static const _channel = MethodChannel('vela/journal');

  MorningReminderSettings load() {
    final raw = preferences.get(_key);
    if (raw == null) return const MorningReminderSettings();
    if (raw is! String) {
      throw const FormatException('Invalid morning reminder preference');
    }
    return MorningReminderSettings.fromJson(jsonDecode(raw));
  }

  Future<void> cancelForDeletion() async {
    if (!load().enabled) return;
    await _initialize();
    await _notifications.cancel(id: _id);
  }

  Future<void> _initialize() async {
    final ready = await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    if (ready != true) throw StateError('Notification initialization failed');
  }

  Future<void> update(MorningReminderSettings next, AppLocalizations l) async {
    final previous = load();
    if (next.enabled || previous.enabled) {
      if (next.enabled && !Platform.isIOS && !Platform.isAndroid) {
        throw NotificationPermissionDenied();
      }
      await _initialize();
      if (next.enabled) {
        final granted = Platform.isIOS
            ? await _notifications
                  .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin
                  >()
                  ?.requestPermissions(alert: true, sound: true)
            : await _notifications
                  .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin
                  >()
                  ?.requestNotificationsPermission();
        if (granted != true) throw NotificationPermissionDenied();
      }
      await _schedule(next, l);
    }
    try {
      if (!await preferences.setString(_key, jsonEncode(next.toJson()))) {
        throw StateError('Could not persist reminder');
      }
    } catch (_) {
      if (next.enabled || previous.enabled) await _schedule(previous, l);
      rethrow;
    }
  }

  Future<void> _schedule(
    MorningReminderSettings settings,
    AppLocalizations l,
  ) async {
    if (!settings.enabled) {
      await _notifications.cancel(id: _id);
      return;
    }
    ensureTimeZonesInitialized();
    final zoneId = await _channel.invokeMethod<String>('timeZone');
    if (zoneId == null || zoneId.isEmpty) {
      throw const FormatException('Missing device time zone');
    }
    final zone = tz.getLocation(zoneId);
    final now = tz.TZDateTime.now(zone);
    var day = now.day;
    late tz.TZDateTime target;
    do {
      target = tz.TZDateTime(
        zone,
        now.year,
        now.month,
        day++,
        settings.hour,
        settings.minute,
      );
    } while (!target.isAfter(now) ||
        target.hour != settings.hour ||
        target.minute != settings.minute);
    await _notifications.zonedSchedule(
      id: _id,
      title: l.reminderNoticeTitle,
      body: l.reminderNoticeBody,
      scheduledDate: target,
      matchDateTimeComponents: DateTimeComponents.time,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'vela_morning_reminder',
          l.reminderHeading,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
