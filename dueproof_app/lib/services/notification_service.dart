import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission();
    _initialized = true;
  }

  Future<void> schedule(
    DueReminder reminder,
    String partyName,
    String language,
  ) async {
    if (!reminder.scheduledAt.isAfter(DateTime.now())) return;
    final title = language == 'en'
        ? 'Due payment reminder'
        : language == 'mr'
        ? 'उधारीची आठवण'
        : 'पैसे बाकी याद दिलाएं';
    final body = language == 'en'
        ? '$partyName has a payment due.'
        : language == 'mr'
        ? '$partyName यांचे पैसे बाकी आहेत.'
        : '$partyName जी का पैसा बाकी है.';
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'dueproof_reminders',
        'DueProof reminders',
        channelDescription: 'Local payment due reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.zonedSchedule(
      id: reminder.id ?? reminder.dueId * 10 + reminder.stage.index,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(reminder.scheduledAt, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelDue(int dueId) async {
    for (var index = 0; index < 4; index++) {
      await _plugin.cancel(id: dueId * 10 + index);
    }
  }
}
