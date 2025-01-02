import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();

    // Save the language choice in SharedPreferences
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    // await prefs.setString('language', locale.languageCode);
  }

  Future<void> checkFirstRun() async {
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    // String? language = prefs.getString('language');
    // if (language != null) {
    //   _locale = Locale(language);
    // }
    notifyListeners();
  }

  // Call checkFirstRun in the constructor
  LanguageProvider() {
    checkFirstRun();
  }

  bool isFirstRun() {
    return _locale == null; // Returns true if no locale is set
  }
}
