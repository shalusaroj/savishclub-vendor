import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../viewmodel/Languageview.dart';
import '../../widgets/LanguageOption.dart';

class LanguageChangeScreen extends StatelessWidget {
  const LanguageChangeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageViewModel = Provider.of<LanguageViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 25,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Language".tr,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: languageViewModel.localizedTexts.entries.map((entry) {
            return LanguageOptionWidget(
              languageCode: entry.key,
              languageDetails: entry.value,
              isSelected: languageViewModel.selectedLanguage == entry.key,
              onTap: () async {
                // Change the language in the view model
                await languageViewModel.changeLanguage(entry.key);

                // Update the app's locale
                Get.updateLocale(Locale(entry.key));

                // Save the selected language to SharedPreferences
                final prefs = await SharedPreferences.getInstance();
                prefs.setString('language', entry.key);

                // Debugging: Print selected language
                print('Language changed to: ${entry.key}');
              },
            );
          }).toList(),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(bottom: 13, left: 12, right: 12),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ElevatedButton(
          onPressed: () async {
            // Get the selected language from the language view model
            String selectedLanguage = languageViewModel.selectedLanguage;

            // Save the selected language to SharedPreferences
            final prefs = await SharedPreferences.getInstance();
            prefs.setString('language', selectedLanguage);

            // Update the app's locale
            Get.updateLocale(Locale(selectedLanguage));

            // Debugging: Print confirmation
            print('Finalized language: $selectedLanguage');

            // Navigate to the home screen or previous screen
            Navigator.pushReplacementNamed(context, '/');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          child: Text(
            'CONTINUE'.tr,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
