// auth_welcome_widgets.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../screens/auth_screen/login_screen.dart';
import '../screens/auth_screen/sinup_screen.dart';

Widget buildHeaderText(String text, {double fontSize = 25, Color color = Colors.black}) {
  return Text(
    text,
    style: TextStyle(
      fontSize: fontSize,
      color: color,
      fontFamily: 'Poppins',
      fontWeight: FontWeight.w600,
    ),
  );
}

Widget buildDescriptionText(String text) {
  return Text(
    text,
    style: TextStyle(
      fontSize: 15,
      color: Colors.grey,
      fontFamily: 'Poppins',
      fontWeight: FontWeight.w500,
    ),
  );
}

Widget buildGoogleLoginButton() {
  return SizedBox(
    width: 380,
    height: 61,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset("assets/images/googleicon.png"),
            Padding(
              padding: EdgeInsets.only(left: 60.0, right: 40),
              child: Text(
                'login'.tr,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget buildCreateAccountButton(BuildContext context) {
  return SizedBox(
    width: 380,
    height: 60,
    child: Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF7871B), // First color
            Color(0xFFE7AF7A), // Second color
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ElevatedButton(
        onPressed: () {
          // Navigate to the SignUpScreen when the button is clicked
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SinupScreen()), // Replace SignUpScreen() with your actual SignUpScreen widget
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 26,
              color: Colors.white,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 50.0, right: 20),
              child: Text(
                'Account'.tr, // This is the translated text
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

}

Widget buildAlreadyHaveAccountText(BuildContext context) {
  return Center(
    child: RichText(
      text: TextSpan(
        text: 'account'.tr,
        style: const TextStyle(
          fontSize: 15,
          color: Colors.grey,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w300,
        ),
        children: [
          TextSpan(
            text: 'Loginauth'.tr, // This is the text to display, depending on the language
            style: const TextStyle(
              color: Colors.black, // Text color
              fontWeight: FontWeight.bold, // Bold text
              fontSize: 15, // Font size
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Navigate to the login screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AuthLoginScreen()), // Replace LoginScreen() with your actual login screen widget
                );
              },
          ),

        ],
      ),
    ),
  );
}
