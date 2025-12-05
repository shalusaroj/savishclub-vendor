import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:savishclub_vendor/routes/AppNavigator.dart';
import 'package:savishclub_vendor/routes/app_routes.dart';
import 'package:savishclub_vendor/viewmodel/Auth_view_model.dart';
import 'package:savishclub_vendor/viewmodel/Languageview.dart';
import 'package:savishclub_vendor/core/provider/AppProvider.dart';
import 'package:savishclub_vendor/core/provider/login_provider.dart';
import 'package:savishclub_vendor/core/provider/otp_provider.dart';
import 'package:savishclub_vendor/core/provider/PasswordResetProvider.dart';
import 'package:savishclub_vendor/core/provider/forgot_password_provider.dart';
import 'package:savishclub_vendor/viewmodel/SplashViewModel.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import 'view/screens/langauage_change/AppTranslations.dart'; // Import translations.

/// 🔹 Handle Background Notifications
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 BACKGROUND MESSAGE RECEIVED: ${message.messageId}");
}

/// 🔹 Request Permissions for Notifications, Location, Storage, and Contacts
Future<void> requestPermissions() async {
  Map<Permission, PermissionStatus> statuses = await [
    Permission.location,
    Permission.storage,
    Permission.notification,
    Permission.contacts,
  ].request();

  statuses.forEach((permission, status) {
    print("Permission: $permission → Status: $status");
  });
}

/// 🔹 Handle Notification Click (Redirect to Specific Screen)
void handleNotificationClick(RemoteMessage message, BuildContext context) {
  print("👉 Notification clicked: ${message.data}");
  if (message.data.containsKey('screen')) {
    String screen = message.data['screen']; // Extract the screen name from notification data
    print("🔀 Redirecting to screen: $screen");

    if (screen == 'orders') {
      Navigator.pushNamed(context, '/ordersScreen');
    } else if (screen == 'profile') {
      Navigator.pushNamed(context, '/profileScreen');
    }
  }
}

/// 🔹 Initialize Firebase Messaging Listeners
void initFirebaseMessaging() {
  print("🚀 Initializing Firebase Messaging listeners...");

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      print("Notification received: ${message.notification!.title}");

      // Show a snackbar with an "Open" action
      ScaffoldMessenger.of(AppNavigator.navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text("${message.notification!.title}"),
          action: SnackBarAction(
            label: "Open",
            onPressed: () {
              handleNotificationClick(message, AppNavigator.navigatorKey.currentContext!);
            },
          ),
        ),
      );
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    handleNotificationClick(message, AppNavigator.navigatorKey.currentContext!);
  });
}

/// 🔹 Main Function (App Entry Point)
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print("🔥 Starting app...");
  print("🔄 Initializing Firebase...");

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: "AIzaSyDjE8hCWicn3udW7qrBhtOYpbff4Che8Ow",
        appId: "1:429487185236:android:8220cec5a849f7fb58fcc1",
        messagingSenderId: "429487185236",
        projectId: "savieshclubvendor",
      ),
    );
    print("✅ Firebase Initialized Successfully!");

  }

  // Register Background Message Handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize Firebase Messaging Listeners
  initFirebaseMessaging();

  // Request Permissions at App Startup
  await requestPermissions();

  try {
    String? token = await FirebaseMessaging.instance.getToken();
    print("🔥🔥 FCM TOKEN RECEIVED => $token");
  } catch (e) {
    print("❌ ERROR WHILE GETTING TOKEN => $e");
  }


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => LanguageViewModel()..loadSavedLanguage()),
        ChangeNotifierProvider(create: (_) => OtpProvider()),
        ChangeNotifierProvider(create: (_) => ForgotPasswordProvider()),
        ChangeNotifierProvider(create: (_) => PasswordResetProvider()),
        ChangeNotifierProvider(create: (_) => SplashViewModel()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),  // Add AuthViewModel here.
      ],
      child: const MyApp(),
    ),
  );
}

/// 🔹 MyApp Class
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageViewModel>(
      builder: (context, languageViewModel, child) {
        return GetMaterialApp(
          title: 'Savish Club',
          debugShowCheckedModeBanner: false,
          locale: languageViewModel.currentLocale ?? const Locale('en', ''), // Use currentLocale or default to English.
          fallbackLocale: const Locale('en', ''), // Fallback locale for translations.
          translations: AppTranslations(), // Use GetX translations.
          supportedLocales: const [
            Locale('en', ''),
            Locale('hi', ''),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          navigatorKey: AppNavigator.navigatorKey,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.generateRoute, // Ensure generateRoute is implemented correctly
        );
      },
    );
  }
}
