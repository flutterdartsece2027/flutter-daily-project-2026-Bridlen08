import 'package:flutter/material.dart';
import '../services/local_notification_service.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Local Notifications"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.notifications),
            label: const Text(
              "Show Notification",
              style: TextStyle(fontSize: 18),
            ),
            onPressed: () async {
              await LocalNotificationService.showNotification(
                title: "Tourist App",
                body: "Welcome to Local Notifications 🎉",
              );
            },
          ),
        ),
      ),
    );
  }
}