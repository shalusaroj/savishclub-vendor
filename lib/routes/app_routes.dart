import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/AuthWelcomeScreen.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/forgetotp_screen.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/forgot_password_screen.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/sinup_screen.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';
import 'package:savishclub_vendor/view/screens/splash_screen.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';

import '../view/screens/auth_screen/otp_screen.dart';
import '../view/screens/auth_screen/resetpassword_screen.dart';
import '../view/screens/langauage_change/language_change.dart';

class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String signup = '/signup'; // Fixed typo
  static const String resetPassword = '/resetPassword';
  static const String otp = '/otp';
  static const String login = '/login';
  static const String forgotPassword = '/forgotPassword';
  static const String forgotOtp = '/forgotOtp';
  static const String languageChange = '/languageChange';
  static const String dashboard = '/dashboard';

  // Routes for Notifications
  static const String ordersScreen = '/ordersScreen';
  static const String profileScreen = '/profileScreen';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case welcome:
        return MaterialPageRoute(builder: (_) => AuthWelcomeScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => SinupScreen());
      case resetPassword:
        return MaterialPageRoute(builder: (_) => ConfirmPasswordScreen());
      case otp:
        return MaterialPageRoute(builder: (_) => OtpScreen());
      case login:
        return MaterialPageRoute(builder: (_) => AuthLoginScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => ForgotPasswordScreen());

      case forgotOtp:
        if (settings.arguments is String) {
          final email = settings.arguments as String;
          return MaterialPageRoute(builder: (_) => ForgotOtpScreen(email: email));
        }
        return _errorRoute("Invalid arguments for ForgotOtp screen.");

      case languageChange:
        return MaterialPageRoute(builder: (_) => LanguageChangeScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => DashBoardScreen());

    // Handling Notifications Redirection
      case ordersScreen:
        return MaterialPageRoute(builder: (_) => MyOrder());
      case profileScreen:
        return MaterialPageRoute(builder: (_) => ProfileScreen());

      default:
        return _errorRoute("No route defined for ${settings.name}");
    }
  }

  static Route<dynamic> _errorRoute(String errorMessage) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: Center(
          child: Text(
            errorMessage,
            style: const TextStyle(color: Colors.red, fontSize: 18),
          ),
        ),
      ),
    );
  }
}
