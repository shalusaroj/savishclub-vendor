import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _message = "Waiting for notifications...";

  @override
  void initState() {
    super.initState();
    requestPermission();
    setupFCM();
  }

  // 🔹 Request Notification Permission
  void requestPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Push Notifications Allowed');
    } else {
      print('❌ Push Notifications Denied');
    }
  }

  // 🔹 Setup Firebase Messaging
  void setupFCM() {
    FirebaseMessaging.instance.getToken().then((token) {
      print("📱 Device FCM Token: $token");
    });

    // 🔥 Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      setState(() {
        _message = "${message.notification?.title} - ${message.notification?.body}";
      });
      print("📩 Foreground Message: $_message");
    });

    // 🔥 Background Messages (User taps notification)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("🔄 Opened App from Notification: ${message.notification?.title}");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Push Notifications")),
      body: Center(child: Text(_message, textAlign: TextAlign.center)),
    );
  }
}
