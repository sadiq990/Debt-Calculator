import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/due_reminders.dart';

/// Schedules "promised to pay today" notifications. All local; nothing leaves the device.
abstract interface class NotificationScheduler {
  /// Asks iOS for permission (shows the system prompt once). Returns granted.
  Future<bool> requestPermission();

  /// Replaces all pending reminders with [reminders].
  Future<void> replaceAll(List<DueReminder> reminders);
}

class NoopNotifications implements NotificationScheduler {
  const NoopNotifications();
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> replaceAll(List<DueReminder> reminders) async {}
}

class LocalNotifications implements NotificationScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _init;

  Future<void> _ensureInit() => _init ??= () async {
        tzdata.initializeTimeZones();
        await _plugin.initialize(
          settings: const InitializationSettings(
            // Ask only when the user first sets a promised date.
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
        );
      }();

  @override
  Future<bool> requestPermission() async {
    await _ensureInit();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> replaceAll(List<DueReminder> reminders) async {
    await _ensureInit();
    await _plugin.cancelAll();
    for (final r in reminders) {
      // Convert the local wall-clock time to an absolute instant; no tz name needed.
      final at = tz.TZDateTime.from(r.at, tz.UTC);
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: at,
        title: r.title,
        body: r.body,
        notificationDetails: const NotificationDetails(iOS: DarwinNotificationDetails()),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    debugPrint('scheduled ${reminders.length} due reminders');
  }
}
