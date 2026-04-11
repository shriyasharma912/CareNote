import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {

  static final FlutterLocalNotificationsPlugin notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // ------------------------------
  // INIT
  // ------------------------------

  static Future init() async {

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings();

    const InitializationSettings settings =
    InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await notificationsPlugin.initialize(settings);

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  }

  // ------------------------------
  // 🔥 CHECK-IN SCHEDULER (FIXED)
  // ------------------------------

  static Future scheduleCheckin(int seconds) async {

    await notificationsPlugin.zonedSchedule(
      9999,
      "CareNote Check-in 💙",
      "Tap 'I AM OK' to confirm you're safe",
      tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'checkin_channel',
          'Check-in Alerts',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,

      // 🔥 REQUIRED FIX
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ------------------------------
  // CANCEL CHECK-IN
  // ------------------------------

  static Future cancelCheckin() async {
    await notificationsPlugin.cancel(9999);
  }

  // ------------------------------
  // MEDICINE REMINDER
  // ------------------------------

  static Future scheduleMedicineReminder(
      int id,
      String medicineName,
      TimeOfDay time,
      ) async {

    final now = tz.TZDateTime.now(tz.local);

    var scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await notificationsPlugin.zonedSchedule(
      id,
      "Medicine Reminder",
      "Time to take $medicineName",
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_channel',
          'Medicine Reminder',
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

  // ------------------------------
  // MISSED MEDICINE ALERT
  // ------------------------------

  static Future scheduleMissedMedicineAlert(
      int id,
      String medicineName,
      TimeOfDay time,
      ) async {

    final now = tz.TZDateTime.now(tz.local);

    var scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    ).add(const Duration(minutes: 45));

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await notificationsPlugin.zonedSchedule(
      id + 1000,
      "Missed Medicine?",
      "Did you take $medicineName?",
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'missed_medicine',
          'Missed Medicine',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ------------------------------
  // APPOINTMENT REMINDER
  // ------------------------------

  static Future scheduleAppointmentReminder(
      int id,
      String doctor,
      DateTime appointmentTime,
      ) async {

    final now = tz.TZDateTime.now(tz.local);

    var scheduledTime = tz.TZDateTime(
      tz.local,
      appointmentTime.year,
      appointmentTime.month,
      appointmentTime.day,
      appointmentTime.hour,
      appointmentTime.minute,
    );

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await notificationsPlugin.zonedSchedule(
      id + 2000,
      "Appointment Reminder",
      "You have an appointment with $doctor",
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_channel',
          'Appointment Reminder',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}