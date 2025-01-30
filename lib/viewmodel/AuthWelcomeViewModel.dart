// auth_welcome_viewmodel.dart
import 'package:flutter/material.dart';

import '../view/screens/auth_screen/login_screen.dart';
import '../view/screens/auth_screen/sinup_screen.dart';

class AuthWelcomeViewModel with ChangeNotifier {
  // Add any state management or logic you want for this screen

  // Method for handling navigation or any logic
  void onAccountButtonPressed(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SinupScreen(),
      ),
    );
  }

  void onLoginButtonPressed(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AuthLoginScreen(),
      ),
    );
  }
}
