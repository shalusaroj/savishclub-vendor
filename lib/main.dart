import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savishclub_vendor/core/provider/AppProvider.dart';
import 'package:savishclub_vendor/core/provider/login_provider.dart';
import 'package:savishclub_vendor/core/provider/otp_provider.dart';
import 'core/provider/PasswordResetProvider.dart';
import 'core/provider/forgot_password_provider.dart';
import 'routes/AppNavigator.dart'; // For navigation management
import 'routes/app_routes.dart';
import 'viewmodel/LanguageProvider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => OtpProvider()), // Add OtpProvider here
        ChangeNotifierProvider(create: (_) => ForgotPasswordProvider()), // Add ForgotPasswordProvider here
        ChangeNotifierProvider(create: (_) => PasswordResetProvider()), // Add PasswordResetProvider here





        // Add other providers as needed
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          title: 'Savish Club',
          supportedLocales: const [
            Locale('en', ''), // English
            Locale('hi', ''), // Hindi
          ],
          navigatorKey: AppNavigator.navigatorKey, // Navigation key for app-wide routing
          initialRoute: AppRoutes.splash, // Initial route (Splash Screen)
          onGenerateRoute: AppRoutes.generateRoute, // Dynamic route generation
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
