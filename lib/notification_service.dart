import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Global navigator key to access context
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future init() async {
    // Initialize time zones
    tz.initializeTimeZones();
    tz.setLocalLocation(
        tz.getLocation('Asia/Kolkata')); // Set to your local timezone

    await initNotification();
  }

  static Future<void> initNotification() async {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings settings =
        InitializationSettings(android: androidInit);

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        print("Notification clicked: ${response.payload}");
        if (response.payload != null) {
          final payload = response.payload!;
          if (payload.contains('followup')) {
            // Handle follow-up notification
            final parts = payload.split('|');
            if (parts.length >= 4) {
              final reminderId = parts[1];
              final medicationName = parts[2];
              final dosage = parts[3];

              // Show a dialog box when the follow-up notification is clicked
              _showConfirmationDialog(reminderId, medicationName, dosage);
            }
          } else {
            // Handle other notifications (e.g., navigate to a specific screen)
            _handleNotificationClick(payload);
          }
        }
      },
    );

    // Create notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'medication_channel',
      'Medication Reminder',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('notification_sound'),
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Request notification permissions for Android 13+
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

  }

  static Future<void> scheduleNotification(
      int id,
      String title,
      String body,
      DateTime scheduledTime,
      String type,
      String reminderId,
      String? medicationName,
      String? dosage) async {
    final scheduledDateTime = tz.TZDateTime.from(scheduledTime, tz.local);

    print("Current time: ${DateTime.now()}");
    print("Scheduled time: $scheduledDateTime");
    print("Scheduling notification ID: $id at $scheduledDateTime");

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDateTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'medication_channel',
            'Medication Reminder',
            importance: Importance.high,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound('notification_sound'),
            largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            enableLights: true,
            enableVibration: true,
            fullScreenIntent:
                true, // Ensures high-priority notifications appear on screen
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: type == 'medicine'
            ? 'followup|$reminderId|$medicationName|$dosage'
            : 'other|$reminderId',
      );
      print("Notification scheduled successfully.");

      if (type == 'medicine') {
        // Change follow-up time to 1 minute
        final followUpTime = scheduledDateTime.add(Duration(minutes: 1));
        await _notificationsPlugin.zonedSchedule(
          id + 1,
          "Follow-up Reminder",
          "Did you take $medicationName ($dosage)?",
          followUpTime,
          NotificationDetails(
            android: AndroidNotificationDetails(
              'medication_channel',
              'Follow-up Reminder',
              importance: Importance.high,
              priority: Priority.high,
              enableLights: true,
              enableVibration: true,
              fullScreenIntent: true,
            ),
          ),
          payload: 'followup|$reminderId|$medicationName|$dosage',
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        print("Follow-up notification scheduled.");
      }
    } catch (e) {
      print("Failed to schedule notification: $e");
    }
  }

  static void _showConfirmationDialog(
      String reminderId, String medicationName, String dosage) {
    // Use the global navigator key to show the dialog
    showDialog(
      context: navigatorKey.currentContext!,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Follow-up Reminder"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Did you take $medicationName ($dosage)?"),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      // Update Firestore to mark the medication as taken
                      await FirebaseFirestore.instance
                          .collection('reminders')
                          .doc(reminderId)
                          .update({'taken': true});
                      Navigator.pop(context); // Close the dialog
                    },
                    child: Text("Yes"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close the dialog
                    },
                    child: Text("No"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static void _handleNotificationClick(String payload) {
    // Handle other notifications (e.g., navigate to a specific screen)
    if (payload.contains('other')) {
      final reminderId = payload.split('|')[1];
      // Navigate to a specific screen or perform an action
      navigatorKey.currentState?.pushNamed('/some-route');
    }
  }
}


// import 'package:flutter/material.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:timezone/data/latest_all.dart' as tz;
// import 'package:timezone/timezone.dart' as tz;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class NotificationService {
//   static final _firebaseMessaging = FirebaseMessaging.instance;
//   static final FlutterLocalNotificationsPlugin _notificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   // Global navigator key to access context
//   static final GlobalKey<NavigatorState> navigatorKey =
//       GlobalKey<NavigatorState>();

//   static Future init() async {
//     await _firebaseMessaging.requestPermission(
//       alert: true,
//       announcement: true,
//       badge: true,
//       carPlay: false,
//       criticalAlert: true,
//       provisional: false,
//       sound: true,
//     );
//     final token = await _firebaseMessaging.getToken();
//     if (token != null) {
//       print("Device token: $token");
//     } else {
//       print("Failed to retrieve device token.");
//     }

//     // Initialize time zones
//     tz.initializeTimeZones();
//     tz.setLocalLocation(
//         tz.getLocation('Asia/Kolkata')); // Set to your local timezone

//     await initNotification();
//   }

//   static Future<void> initNotification() async {
//     const AndroidInitializationSettings androidInit =
//         AndroidInitializationSettings('@mipmap/ic_launcher');

//     final InitializationSettings settings =
//         InitializationSettings(android: androidInit);

//     await _notificationsPlugin.initialize(
//       settings,
//       onDidReceiveNotificationResponse: (NotificationResponse response) async {
//         print("Notification clicked: ${response.payload}");
//         if (response.payload != null) {
//           final payload = response.payload!;
//           if (payload.contains('followup')) {
//             // Handle follow-up notification
//             final parts = payload.split('|');
//             if (parts.length >= 4) {
//               final reminderId = parts[1];
//               final medicationName = parts[2];
//               final dosage = parts[3];

//               // Show a dialog box when the follow-up notification is clicked
//               _showConfirmationDialog(reminderId, medicationName, dosage);
//             }
//           } else {
//             // Handle other notifications (e.g., navigate to a specific screen)
//             _handleNotificationClick(payload);
//           }
//         }
//       },
//     );

//     // Create notification channel
//     const AndroidNotificationChannel channel = AndroidNotificationChannel(
//       'medication_channel',
//       'Medication Reminder',
//       importance: Importance.high,
//       sound: RawResourceAndroidNotificationSound('notification_sound'),
//     );

//     await _notificationsPlugin
//         .resolvePlatformSpecificImplementation<
//             AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);

//     // Request notification permissions for Android 13+
//     if (await Permission.notification.isDenied) {
//       await Permission.notification.request();
//     }

//     // Handle foreground notifications
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       print("Foreground Notification Received: ${message.notification?.title}");

//       _notificationsPlugin.show(
//         message.messageId.hashCode,
//         message.notification?.title ?? "Title",
//         message.notification?.body ?? "Body",
//         const NotificationDetails(
//           android: AndroidNotificationDetails(
//             'medication_channel',
//             'Medication Reminder',
//             importance: Importance.high,
//             priority: Priority.high,
//             sound: RawResourceAndroidNotificationSound('notification_sound'),
//             fullScreenIntent: true, // Ensures notification pops up
//             enableVibration: true,
//             enableLights: true,
//             largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
//           ),
//         ),
//       );
//     });
//   }

//   static Future<void> scheduleNotification(
//       int id,
//       String title,
//       String body,
//       DateTime scheduledTime,
//       String type,
//       String reminderId,
//       String? medicationName,
//       String? dosage) async {
//     final scheduledDateTime = tz.TZDateTime.from(scheduledTime, tz.local);

//     print("Current time: ${DateTime.now()}");
//     print("Scheduled time: $scheduledDateTime");
//     print("Scheduling notification ID: $id at $scheduledDateTime");

//     try {
//       await _notificationsPlugin.zonedSchedule(
//         id,
//         title,
//         body,
//         scheduledDateTime,
//         const NotificationDetails(
//           android: AndroidNotificationDetails(
//             'medication_channel',
//             'Medication Reminder',
//             importance: Importance.high,
//             priority: Priority.high,
//             sound: RawResourceAndroidNotificationSound('notification_sound'),
//             largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
//             enableLights: true,
//             enableVibration: true,
//             fullScreenIntent:
//                 true, // Ensures high-priority notifications appear on screen
//           ),
//         ),
//         androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//         matchDateTimeComponents: DateTimeComponents.time,
//         uiLocalNotificationDateInterpretation:
//             UILocalNotificationDateInterpretation.absoluteTime,
//         payload: type == 'medicine'
//             ? 'followup|$reminderId|$medicationName|$dosage'
//             : 'other|$reminderId',
//       );
//       print("Notification scheduled successfully.");

//       if (type == 'medicine') {
//         // Change follow-up time to 1 minute
//         final followUpTime = scheduledDateTime.add(Duration(minutes: 1));
//         await _notificationsPlugin.zonedSchedule(
//           id + 1,
//           "Follow-up Reminder",
//           "Did you take $medicationName ($dosage)?",
//           followUpTime,
//           NotificationDetails(
//             android: AndroidNotificationDetails(
//               'medication_channel',
//               'Follow-up Reminder',
//               importance: Importance.high,
//               priority: Priority.high,
//               enableLights: true,
//               enableVibration: true,
//               fullScreenIntent: true,
//             ),
//           ),
//           payload: 'followup|$reminderId|$medicationName|$dosage',
//           androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//           matchDateTimeComponents: DateTimeComponents.time,
//           uiLocalNotificationDateInterpretation:
//               UILocalNotificationDateInterpretation.absoluteTime,
//         );
//         print("Follow-up notification scheduled.");
//       }
//     } catch (e) {
//       print("Failed to schedule notification: $e");
//     }
//   }

//   static void _showConfirmationDialog(
//       String reminderId, String medicationName, String dosage) {
//     // Use the global navigator key to show the dialog
//     showDialog(
//       context: navigatorKey.currentContext!,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text("Follow-up Reminder"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text("Did you take $medicationName ($dosage)?"),
//               SizedBox(height: 20),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   ElevatedButton(
//                     onPressed: () async {
//                       // Update Firestore to mark the medication as taken
//                       await FirebaseFirestore.instance
//                           .collection('reminders')
//                           .doc(reminderId)
//                           .update({'taken': true});
//                       Navigator.pop(context); // Close the dialog
//                     },
//                     child: Text("Yes"),
//                   ),
//                   ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context); // Close the dialog
//                     },
//                     child: Text("No"),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   static void _handleNotificationClick(String payload) {
//     // Handle other notifications (e.g., navigate to a specific screen)
//     if (payload.contains('other')) {
//       final reminderId = payload.split('|')[1];
//       // Navigate to a specific screen or perform an action
//       navigatorKey.currentState?.pushNamed('/some-route');
//     }
//   }
// }
