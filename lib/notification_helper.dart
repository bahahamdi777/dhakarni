import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:workmanager/workmanager.dart';

import 'home/sendReminder.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  /// Appeler ceci dans main() pour initialiser les notifications
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    final notifStatus = await Permission.notification.request();
    if (!notifStatus.isGranted) {
      throw Exception("Alarm Permission denied.");
    }

    if (await Permission.scheduleExactAlarm.isDenied) {
      final alarmStatus = await Permission.scheduleExactAlarm.request();
      if (!alarmStatus.isGranted) {
        print("Alarm Permission denied — inexact fallback.");
      }
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(initSettings);
  }

  /// Appeler dans main() pour initialiser le WorkManager (tâches background)
  static Future<void> initializeWorkManager() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  /// Planifie une notification et/ou un email selon les switches
  static Future<void> scheduleNotificationAndEmail({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDateTime,
    required String email,
    required String username,
    required bool emailSwitch,
    required bool sReminderOn,
  }) async {
    final tzDateTime = tz.TZDateTime.from(scheduledDateTime, tz.local);

    // 🔔 Notification locale
    if (sReminderOn) {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzDateTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder_channel',
            'Reminder',
            channelDescription: 'Reminder Notification',
            importance: Importance.max,
            priority: Priority.high,
            icon: 'reminder_icon',
          ),
        ),
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    }

    // 📧 Email via tâche background
    if (emailSwitch) {
      await Workmanager().registerOneOffTask(
        "emailTask_$id",
        "sendEmailTask",
        inputData: {
          'email': email,
          'title': title,
          'body': body,
          'username': username,
        },
        initialDelay: scheduledDateTime.difference(DateTime.now()),
        constraints: Constraints(networkType: NetworkType.connected),
      );
    }
  }





}

/// Cette fonction est appelée par WorkManager en arrière-plan
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final email = inputData?['email'];
    final title = inputData?['title'];
    final body = inputData?['body'];
    final username = inputData?['username'];

    await sendReminderEmailToUser(email, title, body, username);
    return Future.value(true);
  });
}
