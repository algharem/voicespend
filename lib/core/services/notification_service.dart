import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../utils/app_logger.dart';

@singleton
class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
    AppLogger.i('Notification service initialized');
  }

  Future<void> showDailyReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'daily_reminder',
      'Daily Reminders',
      channelDescription: 'Reminds you to log daily expenses',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      0,
      'Don\'t forget to log expenses!',
      'Tap to quickly add today\'s spending',
      details,
    );
  }

  Future<void> showBudgetAlert(
      String category, double spent, double budget) async {
    final remaining = budget - spent;
    final percentage = (spent / budget * 100).toStringAsFixed(0);

    const androidDetails = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      channelDescription: 'Alerts when approaching budget limits',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      1,
      'Budget Warning: $category',
      'You\'ve used $percentage% of your $category budget (\$${remaining.toStringAsFixed(0)} remaining)',
      details,
    );
  }

  Future<void> scheduleWeeklyReport() async {
    final now = DateTime.now();
    final scheduledDate =
        DateTime(now.year, now.month, now.day + (7 - now.weekday), 9, 0);

    await _notifications.zonedSchedule(
      2,
      'Weekly Spending Report',
      'Your weekly summary is ready. Tap to view.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails('weekly_reports', 'Weekly Reports'),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  void _onNotificationTap(NotificationResponse response) {
    AppLogger.i('Notification tapped: ${response.payload}');
  }

  Future<void> cancelAll() async => await _notifications.cancelAll();
}
