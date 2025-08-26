import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../viewmodel/Languageview.dart';
import '../../widgets/LanguageOption.dart';
import '../../../widgets/backbutton.dart';

class LanguageChangeScreen extends StatelessWidget {
  const LanguageChangeScreen({Key? key}) : super(key: key);

  IconData getLanguageIcon(String code) {
    switch (code) {
      case 'en':
        return Icons.language;
      case 'hi':
        return Icons.translate;
      case 'fr':
        return Icons.flag;
      case 'es':
        return Icons.g_translate;
      case 'de':
        return Icons.public;
      default:
        return Icons.g_translate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageViewModel = Provider.of<LanguageViewModel>(context);

    return Scaffold(
      backgroundColor: Colors.black,

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: const [
                  BackButtonWidget(),
                  SizedBox(width: 40),
                  Text(
                    'Language',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: languageViewModel.localizedTexts.entries.map((entry) {
                    return LanguageOptionWidget(
                      languageCode: entry.key,
                      languageDetails: entry.value,
                      isSelected: languageViewModel.selectedLanguage == entry.key,
                      onTap: () async {
                        await languageViewModel.changeLanguage(entry.key);
                        Get.updateLocale(Locale(entry.key));
                        final prefs = await SharedPreferences.getInstance();
                        prefs.setString('language', entry.key);
                        print('Language changed to: ${entry.key}');
                      },
                      icon: getLanguageIcon(entry.key),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 15, left: 20, right: 20),
        child: GestureDetector(
          onTap: () async {
            String selectedLanguage = languageViewModel.selectedLanguage;
            final prefs = await SharedPreferences.getInstance();
            prefs.setString('language', selectedLanguage);
            Get.updateLocale(Locale(selectedLanguage));
            print('Finalized language: $selectedLanguage');
            Navigator.pushReplacementNamed(context, '/');
          },
          child: Container(
            width: double.infinity,
            height: 49,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            alignment: Alignment.center,
            child: Text(
              'CONTINUE'.tr,
              style: const TextStyle(
                color: Color(0xFF303030),
                fontSize: 16,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
