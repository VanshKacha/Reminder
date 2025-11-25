import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reminder/Model/reminder_model.dart';
import 'package:reminder/Screens/home_screen.dart';
import 'package:reminder/Servies/noti_serv.dart';
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Hive
  await Hive.initFlutter();
  Hive.registerAdapter(ReminderAdapter());
  await Hive.openBox<Reminder>('reminders');

  await NotificationService().init();
  final location = tz.getLocation(await FlutterTimezone.getLocalTimezone());
  tz.setLocalLocation(location);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Reminder App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}


// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
// FlutterLocalNotificationsPlugin();
//
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   tz.initializeTimeZones();
//
//   const initAndroidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
//   const initIOSSettings = DarwinInitializationSettings();
//   const initializationSettings = InitializationSettings(
//     android: initAndroidSettings,
//     iOS: initIOSSettings,
//   );
//
//   await flutterLocalNotificationsPlugin.initialize(
//     initializationSettings,
//     onDidReceiveNotificationResponse: (response) {
//       if (response.payload == 'ALARM_RING') {
//         navigatorKey.currentState?.push(
//           MaterialPageRoute(builder: (_) => const AlarmScreen()),
//         );
//       }
//     },
//   );
//
//   final details = await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
//   if (details?.didNotificationLaunchApp ?? false) {
//     if (details!.notificationResponse?.payload == 'ALARM_RING') {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         navigatorKey.currentState?.push(
//           MaterialPageRoute(builder: (_) => const AlarmScreen()),
//         );
//       });
//     }
//   }
//   // await flutterLocalNotificationsPlugin.initialize(
//   //   const InitializationSettings(
//   //     android: AndroidInitializationSettings('@mipmap/ic_launcher'),
//   //     iOS: DarwinInitializationSettings(
//   //       requestAlertPermission: true,
//   //       requestBadgePermission: true,
//   //       requestSoundPermission: true,
//   //     ),
//   //   ),
//   //   onDidReceiveNotificationResponse: (NotificationResponse response) async {
//   //     final NotificationAppLaunchDetails? notificationAppLaunchDetails =
//   //         await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
//   //
//   //     if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
//   //       final payload = notificationAppLaunchDetails!.notificationResponse?.payload;
//   //       if (payload == 'ALARM_RING') {
//   //         WidgetsBinding.instance.addPostFrameCallback((_) {
//   //           navigatorKey.currentState?.push(
//   //             MaterialPageRoute(builder: (_) => const AlarmScreen()),
//   //           );
//   //         });
//   //       }
//   //     }
//   //   },
//   // );
//   Permission.notification.request();
//   final appDocDir = await getApplicationDocumentsDirectory();
//   await Hive.initFlutter(appDocDir.path);
//   Hive.registerAdapter(ReminderAdapter());
//   await Hive.openBox<Reminder>('reminders');
//
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       navigatorKey: navigatorKey,
//       theme: ThemeData.dark(),
//       debugShowCheckedModeBanner: false,
//       home: HomeScreen(),
//     );
//   }
// }