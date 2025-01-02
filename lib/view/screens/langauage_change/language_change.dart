import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savishclub_vendor/view/widgets/LanguageOption.dart';
import 'package:savishclub_vendor/viewmodel/LanguageProvider.dart';



class LanguageSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0), // Add padding to the body
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Title
            const Text(
              "Please choose your preferred language:",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40), // Space between title and options

            // Language Options
            LanguageOption(
              language: "English",
              locale: Locale('en'),
              onTap: () {
                languageProvider.setLocale(Locale('en'));
                Navigator.of(context).pushReplacementNamed('/login');
              },
            ),

            SizedBox(height: 20), // Space between options
            LanguageOption(
              language: "हिंदी",
              locale: Locale('hi'),
              onTap: () {
                languageProvider.setLocale(Locale('hi'));
                Navigator.of(context).pushReplacementNamed('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}