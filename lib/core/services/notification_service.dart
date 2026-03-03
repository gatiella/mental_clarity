import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Singleton notification service
class NotificationService {
  NotificationService._();
  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (await Permission.notification.isGranted) return true;
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<bool> areNotificationsEnabled() async =>
      await Permission.notification.isGranted;

  // ── Smart daily reminder ──────────────────────────────────────────────────
  /// Schedule a daily reminder with a custom body (data-driven from last night's sleep)
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String body =
        'Log your sleep, stress, and mood to unlock insights 🌙',
  }) async {
    await _plugin.zonedSchedule(
      0,
      'Time for your daily check-in ✨',
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_check_in',
          'Daily Check-In',
          channelDescription: 'Daily reminder to log your wellness data',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async => await _plugin.cancel(0);

  // ── Weekly summary notification ───────────────────────────────────────────
  /// Schedule a weekly insight summary (Sundays at 10 AM)
  Future<void> scheduleWeeklySummary({
    required String avgSleep,
    required String avgStress,
    required int sessions,
  }) async {
    await _plugin.zonedSchedule(
      1,
      'Your weekly mental clarity report 📊',
      'Sleep: ${avgSleep}h avg · Stress: $avgStress/10 · Focus: $sessions sessions',
      _nextSunday(10, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_insight',
          'Weekly Insight',
          channelDescription: 'Weekly summary of your wellness trends',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> cancelWeeklySummary() async => await _plugin.cancel(1);

  // ── Streak milestone notifications ────────────────────────────────────────
  Future<void> showStreakMilestone(int streak) async {
    String title;
    String body;
    if (streak == 7) {
      title = '🔥 7-day streak! Amazing!';
      body = 'You\'ve logged all 3 check-ins for 7 days straight. Your insights are getting sharper!';
    } else if (streak == 14) {
      title = '🔥 14-day streak! You\'re on fire!';
      body = 'Two weeks of consistent logging. Your data is building a detailed picture of your wellness.';
    } else if (streak == 30) {
      title = '🏆 30-day streak! Incredible!';
      body = 'A full month of consistent check-ins. You\'re a Mental Clarity champion!';
    } else {
      return; // only notify on milestones
    }
    await showImmediateNotification(id: 2, title: title, body: body,
        channelId: 'streak', channelName: 'Streak Milestones');
  }

  // ── Sleep goal notification ───────────────────────────────────────────────
  Future<void> showSleepGoalAchieved(double hours) async {
    await showImmediateNotification(
      id: 3,
      title: '🌙 Sleep goal achieved!',
      body: 'You slept ${hours.toStringAsFixed(1)} hours last night. Great job hitting your target!',
      channelId: 'sleep_goal',
      channelName: 'Sleep Goals',
    );
  }

  // ── Immediate notification ────────────────────────────────────────────────
  Future<void> showImmediateNotification({
    required int id,
    required String title,
    required String body,
    String? channelId,
    String? channelName,
  }) async {
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId ?? 'immediate',
          channelName ?? 'Immediate Notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> cancelAll() async => await _plugin.cancelAll();

  // ── Helpers ───────────────────────────────────────────────────────────────
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextSunday(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    // Advance to next Sunday (DateTime.sunday == 7)
    while (scheduled.weekday != DateTime.sunday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }
}