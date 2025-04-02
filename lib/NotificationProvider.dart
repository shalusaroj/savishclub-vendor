import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savishclub_vendor/routes/app_routes.dart';

class NotificationProvider with ChangeNotifier {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationProvider() {
    _initFirebaseMessaging();
  }

  void _initFirebaseMessaging() async {
    // Request permissions for iOS
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print("Notification permission granted");

      // Get FCM Token
      String? token = await messaging.getToken();
      print("FCM Token: $token");

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("Foreground notification received: ${message.notification?.title}");
      });

      // Handle when notification is clicked (terminated state)
      FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
        if (message != null) {
          _handleNotificationClick(message);
        }
      });

      // Handle when notification is clicked (background state)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _handleNotificationClick(message);
      });
    } else {
      print("Notification permission denied");
    }
  }

  void _handleNotificationClick(RemoteMessage message) {
    if (message.data.containsKey('screen')) {
      // String screen = message.data['screen'];
      // if (screen == 'home') {
      //   Get.toNamed(AppRoutes.home);
      // } else if (screen == 'profile') {
      //   Get.toNamed(AppRoutes.profile);
      // }
    }
  }
}
