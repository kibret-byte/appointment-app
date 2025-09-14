import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../config/constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
    await _requestPermissions();
  }

  static Future<void> _requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> scheduleDailyTaskNotification(List<TaskModel> tasks) async {
    // Cancel existing notification
    await _notifications.cancel(AppConstants.dailyNotificationId);

    if (tasks.isEmpty) return;

    // Schedule for 5:59 AM Ethiopian time
    final now = tz.TZDateTime.now(tz.getLocation(AppConstants.ethiopianTimeZone));
    var scheduledDate = tz.TZDateTime(
      tz.getLocation(AppConstants.ethiopianTimeZone),
      now.year,
      now.month,
      now.day,
      5,
      59,
    );

    // If it's already past 5:59 AM today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final taskCount = tasks.length;
    final completedCount = tasks.where((task) => task.isCompleted).length;
    final pendingCount = taskCount - completedCount;

    String title = 'Daily Tasks Reminder';
    String body = 'You have $pendingCount pending tasks today';

    if (taskCount == 1) {
      body = 'You have 1 task today: ${tasks.first.title}';
    } else if (taskCount <= 3) {
      final taskTitles = tasks.take(3).map((task) => task.title).join(', ');
      body = 'Today\'s tasks: $taskTitles';
    }

    const androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: 'Daily task reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    //
    // await _notifications.zonedSchedule(
    //   AppConstants.dailyNotificationId,
    //   title,
    //   body,
    //   scheduledDate,
    //   notificationDetails,
    //   // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    //   matchDateTimeComponents: DateTimeComponents.time,
    // );
  }

  static Future<void> showTaskReminder(TaskModel task) async {
    const androidDetails = AndroidNotificationDetails(
      'task_reminder',
      'Task Reminders',
      channelDescription: 'Reminders for upcoming tasks',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      task.id.hashCode,
      'Upcoming Task',
      '${task.title} starts in 15 minutes',
      notificationDetails,
    );
  }
}
