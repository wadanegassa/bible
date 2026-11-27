import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const int _dailyReminderId = 1001;
  static const int _testNotificationId = 1002;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS || Platform.isLinux);

  Future<void> init() async {
    if (_initialized || !isSupported) return;
    try {
      tz.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (e) {
        debugPrint('Timezone lookup fallback: $e');
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const linuxInit = LinuxInitializationSettings(
        defaultActionName: 'Open Holy Bible',
      );

      await _plugin.initialize(
        const InitializationSettings(
          android: androidInit,
          iOS: darwinInit,
          macOS: darwinInit,
          linux: linuxInit,
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('ReminderService init skipped: $e');
    }
  }

  Future<bool> requestPermissions() async {
    await init();
    if (!_initialized) return false;
    try {
      if (Platform.isAndroid) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (Platform.isIOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      if (Platform.isMacOS) {
        final mac = _plugin.resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>();
        final granted = await mac?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('Permission request error: $e');
      return false;
    }
  }

  Future<void> scheduleDaily({
    required int hour,
    required int minute,
    String title = 'Daily Bible Reading',
    String body = 'Take a quiet moment with Scripture today.',
  }) async {
    await init();
    if (!_initialized) return;

    try {
      await _plugin.cancel(_dailyReminderId);

      if (Platform.isLinux) {
        // Linux plugin does not support zonedSchedule; preference is still persisted
        // and surfaced in TodayScreen.
        return;
      }

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        _dailyReminderId,
        title,
        body,
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_bible_reminder',
            'Daily Reading Reminder',
            channelDescription: 'Daily reminder to read the Bible',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Failed to schedule daily reminder: $e');
    }
  }

  Future<void> cancelDaily() async {
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancel(_dailyReminderId);
    } catch (e) {
      debugPrint('Failed to cancel reminder: $e');
    }
  }

  Future<void> showTestNotification({
    String title = 'Daily Bible Reading',
    String body = 'Your daily reading reminder is active.',
  }) async {
    await init();
    if (!_initialized) return;
    try {
      await _plugin.show(
        _testNotificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_bible_reminder',
            'Daily Reading Reminder',
            channelDescription: 'Daily reminder to read the Bible',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
          linux: LinuxNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('Failed to show test notification: $e');
    }
  }
}
