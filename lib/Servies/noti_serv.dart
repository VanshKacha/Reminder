import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../Screens/alarm_screen.dart';
import '../main.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Initialize timezone
    tz.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Check if app launched via notification
    final details = await _notificationPlugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      if (details!.notificationResponse?.payload == 'ALARM_RING') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => const AlarmScreen()),
          );
        });
      }
    }

    // Initialize plugin with tap handler
    await _notificationPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == 'ALARM_RING') {
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => const AlarmScreen()),
          );
        }
      },
    );
  }

  Future<void> scheduleAlarmNotification({
    int id = 0,
    required String title,
    required int hour,
    required int minute,
  }) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

    // If time is in the past today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final tzDateTime = tz.TZDateTime.from(scheduledDate, tz.local);

    await _notificationPlugin.zonedSchedule(
      id,
      title,
      "It's time!",
      tzDateTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'alarm_channel_id',
          'Alarms',
          channelDescription: 'Channel for alarm notifications',
          importance: Importance.max,
          priority: Priority.high,
          fullScreenIntent: true,
          playSound: true,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: 'ALARM_RING',
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Daily repeat
    );
  }

  Future<void> cancelAllNotification() async {
    await _notificationPlugin.cancelAll();
  }
}

// class NotiService {
//   final notificationPlugin = FlutterLocalNotificationsPlugin();
//
//   // Future<void> init() async {
//   //   tz.initializeTimeZones();
//   //
//   //   const android = AndroidInitializationSettings('@mipmap/ic_launcher');
//   //   const ios = DarwinInitializationSettings();
//   //
//   //   final initSettings = InitializationSettings(android: android, iOS: ios);
//   //
//   //   await notificationPlugin.initialize(
//   //     initSettings,
//   //     onDidReceiveNotificationResponse: (response) {
//   //       final payload = response.payload;
//   //       final parts = payload?.split('|');
//   //       navigatorKey.currentState?.push(
//   //         MaterialPageRoute(
//   //           builder: (_) => AlarmScreen(
//   //             title: parts![0],
//   //             description: parts.length > 1 ? parts[1] : '',
//   //           ),
//   //         ),
//   //       );
//   //     },
//   //   );
//   // }
//
//   // Future<void> intiNotification() async {
//   //   tz.initializeTimeZones();
//   //   final String timeZoneName = await FlutterTimezone.getLocalTimezone();
//   //   tz.setLocalLocation(tz.getLocation(timeZoneName));
//   //
//   //   const intiAndroidSettings = AndroidInitializationSettings(
//   //     '@mipmap/ic_launcher',
//   //   );
//   //
//   //   const intiIOSSettings = DarwinInitializationSettings(
//   //     requestAlertPermission: true,
//   //     requestBadgePermission: true,
//   //     requestSoundPermission: true,
//   //   );
//   //
//   //   const initializationSettings = InitializationSettings(
//   //     android: intiAndroidSettings,
//   //     iOS: intiIOSSettings,
//   //   );
//   //
//   //   final details =
//   //   await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
//   //
//   //   await flutterLocalNotificationsPlugin.initialize(
//   //     initializationSettings,
//   //     onDidReceiveNotificationResponse: (response) {
//   //       if (response.payload == 'ALARM_RING') {
//   //         navigatorKey.currentState?.push(
//   //           MaterialPageRoute(builder: (_) => const AlarmScreen()),
//   //         );
//   //       }
//   //     },
//   //   );
//   //
//   //   // Handle app launch from notification
//   //   if (details?.didNotificationLaunchApp ?? false) {
//   //     if (details!.notificationResponse?.payload == 'ALARM_RING') {
//   //       WidgetsBinding.instance.addPostFrameCallback((_) {
//   //         navigatorKey.currentState?.push(
//   //           MaterialPageRoute(builder: (_) => const AlarmScreen()),
//   //         );
//   //       });
//   //     }
//   //   }
//   //
//   //   // await notificationPlugin.initialize(
//   //   //   initializationSettings,
//   //   //   onDidReceiveNotificationResponse: (details) {
//   //   //     if (details.payload == 'ALARM_RING') {
//   //   //       navigatorKey.currentState?.push(
//   //   //         MaterialPageRoute(
//   //   //           builder: (_) => const AlarmScreen(),
//   //   //         ),
//   //   //       );
//   //   //     }
//   //   //   },
//   //   //   // onDidReceiveNotificationResponse: (response) {
//   //   //   //   final payload = response.payload ?? '';
//   //   //   //   final parts = payload.split('|');
//   //   //   //   navigatorKey.currentState?.push(
//   //   //   //     MaterialPageRoute(
//   //   //   //       builder: (_) => AlarmScreen(
//   //   //   //         title: parts[0],
//   //   //   //         description: parts.length > 1 ? parts[1] : '',
//   //   //   //       ),
//   //   //   //     ),
//   //   //   //   );
//   //   //   // },
//   //   // );
//   // }
//
//   // notificationDetails() {
//   //   return const NotificationDetails(
//   //     android: AndroidNotificationDetails(
//   //       'daily_reminder',
//   //       'Daily Reminder',
//   //       channelDescription: 'Daily reminder notifications',
//   //       importance: Importance.max,
//   //       priority: Priority.high,
//   //     ),
//   //     iOS: DarwinNotificationDetails(),
//   //   );
//   // }
//
//   // alarmScreen(String title, String description) {
//   //   return navigatorKey.currentState?.push(
//   //     MaterialPageRoute(
//   //       builder: (_) => AlarmScreen(title: title, description: description),
//   //     ),
//   //   );
//   // }
//
//   Future<void> scheduleAlarmNotification({
//     int id = 0,
//     required String title,
//     required int hour,
//     required int minute,
//   }) async {
//     final now = DateTime.now();
//     var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
//
//     // 🔁 If scheduled time is in the past, move to next day
//     if (scheduledDate.isBefore(now)) {
//       scheduledDate = scheduledDate.add(const Duration(days: 1));
//     }
//
//     // ✅ Convert to tzDateTime (required for zonedSchedule)
//     final tzDateTime = tz.TZDateTime.from(scheduledDate, tz.local);
//
//     await notificationPlugin.zonedSchedule(
//       id,
//       title,
//       "It's time!",
//       tzDateTime,
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'alarm_channel_id',
//           'Alarms',
//           channelDescription: 'Channel for alarm notifications',
//           importance: Importance.max,
//           priority: Priority.high,
//           fullScreenIntent: true, // ✅ Enables auto alarm screen
//           playSound: true,        // ✅ Add sound (optional)
//           enableVibration: true,
//           icon: '@mipmap/ic_launcher', // ✅ Optional icon
//         ),
//       ),
//       payload: 'ALARM_RING', // ✅ Used to open AlarmScreen
//       androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
//       matchDateTimeComponents: DateTimeComponents.time, // Optional: for repeating daily
//     );
//   }
//
//
//   // Future<void> scheduleNotification({
//   //   int? id,
//   //   String? title,
//   //   String? description,
//   //   int? hour,
//   //   int? minute,
//   // }) async {
//   //   final now = tz.TZDateTime.now(tz.local);
//   //
//   //   final scheduledTime = tz.TZDateTime(
//   //     tz.local,
//   //     now.year,
//   //     now.month,
//   //     now.day,
//   //     hour!,
//   //     minute!,
//   //   );
//   //
//   //   return notificationPlugin.zonedSchedule(
//   //     id!,
//   //     title,
//   //     description,
//   //     scheduledTime,
//   //     await notificationDetails(),
//   //     androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
//   //     matchDateTimeComponents: DateTimeComponents.time,
//   //     // payload: '$title|$description',
//   //   );
//   // }
//
//   // Future<void> showNotification({
//   //   int id = 0,
//   //   String? title,
//   //   String? description,
//   // }) async {
//   //   return notificationPlugin.show(
//   //     id,
//   //     title,
//   //     description,
//   //     await notificationDetails(),
//   //   );
//   // }
//
//   // Future<void> scheduleDailyNotification({
//   //   int? id,
//   //   String? title,
//   //   String? description,
//   //   int? hour,
//   //   int? minute,
//   // }) async {
//   //   final now = tz.TZDateTime.now(tz.local);
//   //
//   //   // Create a scheduled time for the notification
//   //   final scheduledTime = tz.TZDateTime(
//   //     tz.local,
//   //     now.year,
//   //     now.month,
//   //     now.day,
//   //     hour!,
//   //     minute!,
//   //   );
//   //
//   //   // if (scheduledTime.isBefore(now)) {
//   //   //   scheduledTime = scheduledTime.add(const Duration(days: 1));
//   //   // }
//   //
//   //   return notificationPlugin.zonedSchedule(
//   //     id!,
//   //     title,
//   //     description,
//   //     scheduledTime,
//   //     // await alarmScreen(title!, description!),
//   //     await notificationDetails(),
//   //     androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
//   //     matchDateTimeComponents: DateTimeComponents.time,
//   //     // payload: '$title|$description',
//   //   );
//   // }
//
//   Future<void> cancelAllNotification() async {
//     await notificationPlugin.cancelAll();
//   }
// }
