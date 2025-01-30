import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageViewModel with ChangeNotifier {
  // Default language set to English ('en').
  String _selectedLanguage = 'en';

  // Map of available languages and their details.
  final Map<String, Map<String, String>> _localizedTexts = {
    'en': {'displayText': 'English', 'language': 'English'},
    'hi': {'displayText': 'हिन्दी', 'language': 'Hindi'},
    'ta': {'displayText': 'தமிழ்', 'language': 'Tamil'},
    // Add more languages as needed.
  };

  /// Getter for the selected language code.
  String get selectedLanguage => _selectedLanguage;

  /// Getter for localized texts (available languages and their details).
  Map<String, Map<String, String>> get localizedTexts => _localizedTexts;

  /// Change the language and save it to SharedPreferences.
  Future<void> changeLanguage(String code) async {
    if (_selectedLanguage != code) {
      _selectedLanguage = code;

      // Save the selected language in SharedPreferences.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', code);

      // Notify listeners to update the UI.
      notifyListeners();
    }
  }

  /// Load the saved language from SharedPreferences during initialization.
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language') ?? 'en'; // Default to 'en'.
    if (_selectedLanguage != languageCode) {
      _selectedLanguage = languageCode;

      // Notify listeners to update the UI.
      notifyListeners();
    }
  }

  /// Get the current locale object based on the selected language.
  Locale get currentLocale {
    return Locale(_selectedLanguage, '');
  }

  /// Check if the user is logged in (optional functionality).
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false; // Default to 'false' if not set.
  }
}
