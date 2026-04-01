// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:timezone/timezone.dart' as tz;
// import 'package:timezone/data/latest.dart' as tzdata;
// import 'dart:io';

// typedef NotificationResponseCallback = void Function(NotificationResponse response);

// class NotificationService {
//   static final NotificationService _instance = NotificationService._internal();

//   factory NotificationService() {
//     return _instance;
//   }

//   NotificationService._internal();

//   final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
//   NotificationResponseCallback? _onNotificationResponse;

//   Future<void> init({NotificationResponseCallback? onResponse}) async {
//     tzdata.initializeTimeZones();
//     _onNotificationResponse = onResponse;

//     const AndroidInitializationSettings androidSettings =
//         AndroidInitializationSettings('@mipmap/ic_launcher');
//     const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: true,
//       requestSoundPermission: true,
//     );

//     const InitializationSettings initSettings = InitializationSettings(
//       android: androidSettings,
//       iOS: iosSettings,
//     );

//     await _notificationsPlugin.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _handleNotificationResponse,
//       onDidReceiveBackgroundNotificationResponse: _handleBackgroundNotificationResponse,
//     );

//     // Create notification channel for Android
//     await _notificationsPlugin
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(const AndroidNotificationChannel(
//           'medication_channel',
//           'Medication Reminders',
//           description: 'Reminders for medication schedules',
//           importance: Importance.high,
//           playSound: true,
//           enableVibration: true,
//         ));

//     // Request permissions for Android 13+
//     await _notificationsPlugin
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.requestPermission();

//     // Request permissions for iOS
//     await _notificationsPlugin
//         .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
//         ?.requestPermissions(
//           alert: true,
//           badge: true,
//           sound: true,
//         );
//   }

//   static void _handleBackgroundNotificationResponse(NotificationResponse response) {
//     // Handle background notification response
//   }

//   void _handleNotificationResponse(NotificationResponse response) {
//     if (response.actionId == 'taken') {
//     cancelNotification(response.id!);

//     _onNotificationResponse?.call(response);
//   } 
//   else if (response.actionId == 'snooze') {
//     // 🔁 Reschedule after 5 minutes
//     scheduleNotification(
//       id: response.id!,
//       title: "Reminder",
//       body: "Take your medicine",
//       scheduledTime: DateTime.now().add(Duration(minutes: 5)),
//     );
//   } 
//   else {
//     // 🔥 OPEN ALARM SCREEN
//     _onNotificationResponse?.call(response);
//   }
//   }

//   // Future<void> scheduleNotification({
//   //   required int id,
//   //   required String title,
//   //   required String body,
//   //   required DateTime scheduledTime,
//   //   String? payload,
//   // }) async {
//   //   final notificationDetails = NotificationDetails(
//   //     android: AndroidNotificationDetails(
//   //       'medication_channel',
//   //       'Medication Reminders',
//   //       channelDescription: 'Reminders for medication schedules',
//   //       importance: Importance.max,
//   //       priority: Priority.max,
//   //       fullScreenIntent: true,
//   //       category: AndroidNotificationCategory.alarm,
//   //       playSound: true,
//   //       enableVibration: true,
//   //       actions: [
//   //         AndroidNotificationAction('taken', 'Taken'),
//   //         AndroidNotificationAction('snooze', 'Snooze 5 min'),
//   //       ],
//   //     ),
//   //     iOS: const DarwinNotificationDetails(
//   //       presentAlert: true,
//   //       presentBadge: true,
//   //       presentSound: true,
//   //     ),
//   //   );

//   //   if (Platform.isAndroid) {
//   //     // Use schedule for inexact alarms on Android
//   //     final duration = scheduledTime.difference(DateTime.now());
//   //     if (duration.isNegative) return;
//   //     await _notificationsPlugin.schedule(
//   //       id,
//   //       title,
//   //       body,
//   //       DateTime.now().add(duration),
//   //       notificationDetails,
//   //       payload: payload,
//   //     );
//   //   } else {
//   //     // Use zonedSchedule for iOS
//   //     await _notificationsPlugin.zonedSchedule(
//   //       id,
//   //       title,
//   //       body,
//   //       tz.TZDateTime.from(scheduledTime, tz.local),
//   //       notificationDetails,
//   //       uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
//   //       payload: payload,
//   //     );
//   //   }
//   // }

//   // Future<void> cancelNotification(int id) async {
//   //   await _notificationsPlugin.cancel(id);
//   // }

//   // Future<void> cancelAllNotifications() async {
//   //   await _notificationsPlugin.cancelAll();
//   // }
//   Future<void> scheduleNotification({
//   required int id,
//   required String title,
//   required String body,
//   required DateTime scheduledTime,
//   String? payload,
// }) async {
//   final androidDetails = AndroidNotificationDetails(
//     'alarm_channel',
//     'Alarm Notifications',
//     channelDescription: 'Alarm for medicine reminder',
//     importance: Importance.max,
//     priority: Priority.max,

//     // 🔥 CRITICAL FOR ALARM BEHAVIOR
//     category: AndroidNotificationCategory.alarm,
//     fullScreenIntent: true,

//     // 🔁 keeps notification visible
//     ongoing: true,
//     autoCancel: false,

//     playSound: true,
//     enableVibration: true,

//     actions: [
//       AndroidNotificationAction('taken', 'I Took It ✅'),
//       AndroidNotificationAction('snooze', 'Snooze 5 min ⏰'),
//     ],
//   );

//   final notificationDetails = NotificationDetails(
//     android: androidDetails,
//     iOS: const DarwinNotificationDetails(),
//   );

//   await _notificationsPlugin.zonedSchedule(
//     id,
//     title,
//     body,
//     tz.TZDateTime.from(scheduledTime, tz.local),
//     notificationDetails,

//     // 🔥 IMPORTANT (avoid exact alarm crash)
//     androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,

//     uiLocalNotificationDateInterpretation:
//         UILocalNotificationDateInterpretation.absoluteTime,

//     payload: payload,
//   );
// }
// }

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'dart:io';

typedef NotificationResponseCallback = void Function(NotificationResponse response);

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationResponseCallback? _onNotificationResponse;

  Future<void> init({NotificationResponseCallback? onResponse}) async {
    tzdata.initializeTimeZones();
    _onNotificationResponse = onResponse;

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          _handleBackgroundNotificationResponse,
    );

    // ✅ CREATE ALARM CHANNEL (FIXED)
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
      'alarm_channel',
      'Alarm Notifications',
      description: 'Alarm for medicine reminder',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    ));

    // ✅ Android 13+ permission
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestPermission();

    // ✅ iOS permission
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // 🔁 BACKGROUND HANDLER
  static void _handleBackgroundNotificationResponse(
      NotificationResponse response) {}

  // 🔥 HANDLE ACTIONS
  void _handleNotificationResponse(NotificationResponse response) {
    if (response.actionId == 'taken') {
      cancelNotification(response.id!);

      _onNotificationResponse?.call(response);
    } else if (response.actionId == 'snooze') {
      // 🔁 Snooze for 5 minutes
      scheduleNotification(
        id: response.id!,
        title: "Reminder",
        body: "Take your medicine",
        scheduledTime: DateTime.now().add(const Duration(minutes: 5)),
      );
    } else {
      // 🔥 OPEN ALARM SCREEN
      _onNotificationResponse?.call(response);
    }
  }

  // ⏰ SCHEDULE ALARM
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'alarm_channel',
      'Alarm Notifications',
      channelDescription: 'Alarm for medicine reminder',

      importance: Importance.max,
      priority: Priority.max,

      // 🔥 FULL ALARM BEHAVIOR
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,

      ongoing: true,
      autoCancel: false,

      playSound: true,
      enableVibration: true,

      // 🔔 CUSTOM SOUND (add file in /res/raw/alarm.mp3)
      sound: RawResourceAndroidNotificationSound('alarm'),

      actions: const [
        AndroidNotificationAction('taken', 'I Took It ✅'),
        AndroidNotificationAction('snooze', 'Snooze 5 min ⏰'),
      ],
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails,

      // ✅ Avoid exact alarm crash
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,

      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,

      payload: payload,
    );
  }

  // ❌ CANCEL ONE
  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  // ❌ CANCEL ALL
  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
