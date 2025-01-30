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

import 'view/screens/langauage_change/AppTranslations.dart'; // Import translations.

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => LanguageViewModel()..loadSavedLanguage()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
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
