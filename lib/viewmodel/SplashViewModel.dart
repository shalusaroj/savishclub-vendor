import 'package:flutter/material.dart';

class SplashViewModel extends ChangeNotifier {
  String? _language;

  String? get language => _language;

  bool get isLanguageSelected => _language != null;

  Future<void> initializeState(BuildContext context) async {
    await _loadLanguage();
    await Future.delayed(const Duration(seconds: 2)); // Animation delay
    _navigateBasedOnLanguage(context);
  }

  Future<void> _loadLanguage() async {
    // final prefs = await SharedPreferences.getInstance();
    // _language = prefs.getString('language');
    // notifyListeners();
  }

  void _navigateBasedOnLanguage(BuildContext context) {
    if (isLanguageSelected) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/languageChange');
    }
  }
}
