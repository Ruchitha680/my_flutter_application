import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init(Function(String?) onSelect) async {
    tz.initializeTimeZones();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        defaultPresentAlert: true,
        defaultPresentBadge: true,
        defaultPresentSound: true,
      ),
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) => onSelect(details.payload),
    );
  }

  static Future<void> showWelcome(String username, String email) async {
    await _plugin.show(
      0,
      "Login Successful",
      "Welcome back $username",
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'welcome_id',
          'Welcome',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
      payload: 'home|$username|$email',
    );
  }

  static Future<bool> scheduleReminder(String username, String email) async {
      await _plugin.cancel(1);
      final pending = await _plugin.pendingNotificationRequests();
      if (pending.any((number) => number.id == 1)) {
        return false;
      }
      await _plugin.zonedSchedule(
        1,
        'Reminder',
        '5 minutes are up',
        tz.TZDateTime.now(tz.local).add(const Duration(minutes: 5)),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder_id',
            'Reminder',
            importance: Importance.max,
            priority: Priority.high,
            fullScreenIntent: true,
          ),
        ),
        payload: 'profile|$username|$email',
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
  }
}
