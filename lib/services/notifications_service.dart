import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/medication.dart';

class NotificationsService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();

      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'med_reminders',
          'Medication Reminders',
          description: 'Reminders to take your medications on time',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );

      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'missed_doses',
          'Missed Dose Alerts',
          description: 'Alerts when you miss a medication dose',
          importance: Importance.high,
          playSound: true,
        ),
      );
    }

    _initialized = true;
  }

  /// Show an immediate notification
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
  }) async {
    await _plugin.show(id, title, body, _medDetails());
  }

  /// Schedule a daily "time to take" reminder
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id, title, body, scheduled, _medDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule a "you missed your dose" notification 30 min after scheduled time
  Future<void> scheduleMissedCheck({
    required int id,
    required String medName,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var checkTime = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute)
        .add(const Duration(minutes: 30));
    if (checkTime.isBefore(now)) {
      checkTime = checkTime.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      'Missed: $medName',
      'You missed your scheduled dose at ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}. Take it now if possible.',
      checkTime,
      _missedDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancel a specific missed-check notification (called when user confirms taking med)
  Future<void> cancelMissedCheck(int id) async {
    await _plugin.cancel(id);
  }

  /// Schedule all notifications for a medication
  Future<void> scheduleForMedication(Medication med) async {
    final times = med.scheduleTimes;
    for (int i = 0; i < times.length; i++) {
      final h = times[i]['hour']!;
      final m = times[i]['minute']!;

      // "Time to take" notification at exact scheduled time
      await scheduleDaily(
        id: med.id.hashCode + i,
        title: 'Time to take ${med.name}',
        body: '${med.dosage} — take it now',
        hour: h,
        minute: m,
      );

      // "You missed it" notification 30 min later
      await scheduleMissedCheck(
        id: med.id.hashCode + i + 1000,
        medName: med.name,
        hour: h,
        minute: m,
      );
    }
  }

  Future<void> scheduleRefillReminder(Medication med) async {
    if (!med.needsRefill) return;
    await showNow(
      id: med.id.hashCode + 2000,
      title: '${med.name} — Refill needed',
      body: '${med.pillsRemaining} pills left (~${med.daysUntilRefill} days)',
    );
  }

  Future<void> cancelForMedication(Medication med) async {
    for (int i = 0; i < med.scheduleTimes.length; i++) {
      await _plugin.cancel(med.id.hashCode + i);
      await _plugin.cancel(med.id.hashCode + i + 1000);
    }
  }

  Future<void> cancelAll() async => await _plugin.cancelAll();

  NotificationDetails _medDetails() => const NotificationDetails(
    android: AndroidNotificationDetails(
      'med_reminders', 'Medication Reminders',
      channelDescription: 'Reminders to take medications',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      fullScreenIntent: true,
      channelShowBadge: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true, presentBadge: true, presentSound: true),
  );

  NotificationDetails _missedDetails() => const NotificationDetails(
    android: AndroidNotificationDetails(
      'missed_doses', 'Missed Dose Alerts',
      channelDescription: 'Alerts for missed medication doses',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true, presentBadge: true, presentSound: true),
  );
}
