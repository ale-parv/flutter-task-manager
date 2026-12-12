import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Load the timezone database.
    tz.initializeTimeZones();

    // Get the device's actual timezone.
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();

    // Set it as the timezone used for scheduling.
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    // Configure notification initialization.
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _plugin.initialize(settings: initializationSettings);
  }

  Future<bool?> requestNotificationPermission() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return androidPlugin?.requestNotificationsPermission();
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final pref = await SharedPreferences.getInstance();
    if (!(pref.getBool('notifications_enabled') ?? true)) {
      return;
    }
    final scheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);

    if (scheduledTime.isBefore(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminders',
        'Task Reminders',
        channelDescription: 'Notifications for upcoming tasks',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledTime,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  int notificationId(String taskId) {
    return taskId.codeUnits.fold(0, (previous, element) {
      return (previous * 31 + element) & 0x7FFFFFFF;
    });
  }
}
