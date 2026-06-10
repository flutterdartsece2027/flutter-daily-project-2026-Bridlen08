import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'pages/splash_screen.dart';
import 'services/local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint(
    "Background Notification: ${message.notification?.title}",
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    // Initialize Local Notifications
    await LocalNotificationService.initialize();

    // Background messages
    FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandler,
    );

    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request FCM permissions
    NotificationSettings settings =
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      "Notification Permission: ${settings.authorizationStatus}",
    );

    // FCM Token
    String? token = await messaging.getToken();

    debugPrint("=================================");
    debugPrint("FCM TOKEN:");
    debugPrint(token);
    debugPrint("=================================");

    // Foreground notifications
    FirebaseMessaging.onMessage.listen(
          (RemoteMessage message) async {
        if (message.notification != null) {
          await LocalNotificationService.showNotification(
            title:
            message.notification?.title ?? "Notification",
            body:
            message.notification?.body ?? "",
          );
        }
      },
    );

    // Notification clicked
    FirebaseMessaging.onMessageOpenedApp.listen(
          (RemoteMessage message) {
        debugPrint(
          "Notification Clicked: ${message.notification?.title}",
        );
      },
    );
  } catch (e, stackTrace) {
    debugPrint("=================================");
    debugPrint("FIREBASE INITIALIZATION FAILED");
    debugPrint(e.toString());
    debugPrint(stackTrace.toString());
    debugPrint("=================================");
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tourist App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: SplashScreen(),
    );
  }
}