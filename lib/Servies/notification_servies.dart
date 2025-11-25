// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_timezone/flutter_timezone.dart';
// import 'package:timezone/data/latest.dart' as tz;
// import 'package:timezone/timezone.dart' as tz;
// import '../Screens/alarm_screen.dart';
// import '../main.dart';
//
// class NotificationService {
//   final FlutterLocalNotificationsPlugin _notificationPlugin = FlutterLocalNotificationsPlugin();
//
//   Future<void> init() async {
//     // Initialize timezone
//     tz.initializeTimeZones();
//     final String timeZoneName = await FlutterTimezone.getLocalTimezone();
//     tz.setLocalLocation(tz.getLocation(timeZoneName));
//
//     const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     const iosSettings = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: true,
//       requestSoundPermission: true,
//     );
//
//     const initializationSettings = InitializationSettings(
//       android: androidSettings,
//       iOS: iosSettings,
//     );
//
//     // Check if app launched via notification
//     final details = await _notificationPlugin.getNotificationAppLaunchDetails();
//     if (details?.didNotificationLaunchApp ?? false) {
//       if (details!.notificationResponse?.payload == 'ALARM_RING') {
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           navigatorKey.currentState?.push(
//             MaterialPageRoute(builder: (_) => const AlarmScreen()),
//           );
//         });
//       }
//     }
//
//     // Initialize plugin with tap handler
//     await _notificationPlugin.initialize(
//       initializationSettings,
//       onDidReceiveNotificationResponse: (response) {
//         if (response.payload == 'ALARM_RING') {
//           navigatorKey.currentState?.push(
//             MaterialPageRoute(builder: (_) => const AlarmScreen()),
//           );
//         }
//       },
//     );
//   }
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
//     // If time is in the past today, schedule for tomorrow
//     if (scheduledDate.isBefore(now)) {
//       scheduledDate = scheduledDate.add(const Duration(days: 1));
//     }
//
//     final tzDateTime = tz.TZDateTime.from(scheduledDate, tz.local);
//
//     await _notificationPlugin.zonedSchedule(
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
//           fullScreenIntent: true,
//           playSound: true,
//           enableVibration: true,
//           icon: '@mipmap/ic_launcher',
//         ),
//       ),
//       payload: 'ALARM_RING',
//       androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
//       matchDateTimeComponents: DateTimeComponents.time, // Daily repeat
//     );
//   }
//
//   Future<void> cancelAllNotification() async {
//     await _notificationPlugin.cancelAll();
//   }
// }
//
// // class NotificationService {
// //   final notificationPlugin = FlutterLocalNotificationsPlugin();
// //
// //   void intiNotification() async {
// //     tz.initializeTimeZones();
// //     final String timeZoneName = await FlutterTimezone.getLocalTimezone();
// //     tz.setLocalLocation(tz.getLocation(timeZoneName));
// //
// //     const intiAndroidSettings = AndroidInitializationSettings(
// //       '@mipmap/ic_launcher',
// //     );
// //
// //     const intiIOSSettings = DarwinInitializationSettings(
// //       requestAlertPermission: true,
// //       requestBadgePermission: true,
// //       requestSoundPermission: true,
// //     );
// //
// //     const initializationSettings = InitializationSettings(
// //       android: intiAndroidSettings,
// //       iOS: intiIOSSettings,
// //     );
// //
// //     await notificationPlugin.initialize(
// //       initializationSettings,
// //       onDidReceiveNotificationResponse: (NotificationResponse response) {
// //         final payload = response.payload;
// //         final parts = payload?.split('|');
// //         final title = parts![0];
// //         final description = parts.length > 1 ? parts[1] : '';
// //         if (payload != null) {
// //           // Navigate to alarm screen using navigator key
// //           navigatorKey.currentState?.push(
// //             MaterialPageRoute(
// //               builder: (_) => AlarmScreen(
// //                 // title: title,
// //                 // description: description,
// //               ),
// //             ),
// //           );
// //         }
// //       },
// //     );
// //
// //     if (Platform.isAndroid && await Permission.notification.isDenied) {
// //       await Permission.notification.request();
// //     }
// //   }
// //
// //   notificationDetails() {
// //     return const NotificationDetails(
// //       android: AndroidNotificationDetails(
// //         'alarm_channel_id',
// //         'Alarm Channel',
// //         channelDescription: 'Channel for alarm notifications',
// //         importance: Importance.max,
// //         priority: Priority.high,
// //         playSound: true,
// //         sound: RawResourceAndroidNotificationSound('alarm'),
// //         ticker: 'ticker',
// //       ),
// //       iOS: DarwinNotificationDetails(),
// //     );
// //   }
// //
// //   Future<void> allDaysNotification({
// //     int? id,
// //     String? title,
// //     String? description,
// //     int? hour,
// //     int? minute,
// //   }) async {
// //     final now = tz.TZDateTime.now(tz.local);
// //
// //     final scheduledTime = tz.TZDateTime(
// //       tz.local,
// //       now.year,
// //       now.month,
// //       now.day,
// //       hour!,
// //       minute!,
// //     );
// //
// //     return notificationPlugin.zonedSchedule(
// //       id!,
// //       title,
// //       description,
// //       scheduledTime,
// //       await notificationDetails(),
// //       androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
// //       matchDateTimeComponents: DateTimeComponents.time,
// //       payload: '$title|$description',
// //     );
// //   }
// //
// //   Future<void> scheduleNotification({
// //     int? id,
// //     String? title,
// //     String? description,
// //     int? hour,
// //     int? minute,
// //   }) async {
// //     final now = tz.TZDateTime.now(tz.local);
// //
// //     final scheduledTime = tz.TZDateTime(
// //       tz.local,
// //       now.year,
// //       now.month,
// //       now.day,
// //       hour!,
// //       minute!,
// //     );
// //
// //     return notificationPlugin.zonedSchedule(
// //       id!,
// //       title,
// //       description,
// //       scheduledTime,
// //       await notificationDetails(),
// //       androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
// //       matchDateTimeComponents: DateTimeComponents.time,
// //       payload: '$title|$description',
// //     );
// //   }
// //
// //   Future<void> cancelAllNotification() async {
// //     await notificationPlugin.cancelAll();
// //   }
// // }
