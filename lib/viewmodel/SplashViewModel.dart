import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashViewModel extends ChangeNotifier {
  String? _language;
  String? _email;
  String? _password;

  String? get language => _language;
  String? get email => _email;
  String? get password => _password;

  bool get isLanguageSelected => _language != null;
  bool get isUserLoggedIn => _email != null && _password != null;

  Future<void> initializeState(BuildContext context) async {
    await _loadData(); // Load saved data from SharedPreferences
    await Future.delayed(const Duration(seconds: 2)); // Animation delay
    _navigateBasedOnState(context); // Navigate based on the loaded data
  }

  // Load language, email, and password from SharedPreferences
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString('language'); // Get the saved language
    _email = prefs.getString('email'); // Get the saved email
    _password = prefs.getString('password'); // Get the saved password
    notifyListeners(); // Notify listeners that the data has been loaded
  }

  // Navigate based on whether the language is selected and user is logged in
  void _navigateBasedOnState(BuildContext context) {
    if (_language == null || _language!.isEmpty) {
      // If language is not selected, navigate to the language change screen
      Navigator.pushReplacementNamed(context, '/languageChange');
    } else if (_email != null && _password != null) {
      // If both email and password are available (user logged in), navigate to the dashboard
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      // If no email and password found, navigate to the welcome screen
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }
}
