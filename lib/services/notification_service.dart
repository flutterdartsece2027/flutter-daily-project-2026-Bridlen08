import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging messaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin
  localNotifications =
  FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel channel =
  AndroidNotificationChannel(
    'tour_channel',
    'Tour Notifications',
    description: 'Channel for Tourist App notifications',
    importance: Importance.max,
  );

  static Future<void> initialize() async {
    // Request permission
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Android notification channel
    await localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Initialize local notifications
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(
      android: androidSettings,
    );

    await localNotifications.initialize(settings);

    // Android 13+ runtime permission
    await localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Get FCM token
    String? token = await messaging.getToken();

    debugPrint("=================================");
    debugPrint("FCM TOKEN:");
    debugPrint(token);
    debugPrint("=================================");

    // Foreground messages
    FirebaseMessaging.onMessage.listen(
          (RemoteMessage message) {
        RemoteNotification? notification =
            message.notification;

        if (notification != null) {
          localNotifications.show(
            notification.hashCode,
            notification.title,
            notification.body,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'tour_channel',
                'Tour Notifications',
                channelDescription:
                'Channel for Tourist App notifications',
                importance: Importance.max,
                priority: Priority.high,
                icon: '@mipmap/ic_launcher',
              ),
            ),
          );
        }
      },
    );
  }

  // Manual Local Notification
  static Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    await localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'tour_channel',
          'Tour Notifications',
          channelDescription:
          'Channel for Tourist App notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}