import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';

class AccountDeletedScreen extends StatelessWidget {
  const AccountDeletedScreen({Key? key}) : super(key: key);

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text(
          'Exit or Sign Up'.tr,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Would you like to exit the app or go to the signup screen?'.tr,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              exit(0); // Exit app
            },
            child: Text(
              'Exit'.tr,
              style: const TextStyle(color: Color(0xFFFEEB89)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacementNamed(context, '/signup'); // Navigate to signup
            },
            child: Text(
              'Sign Up'.tr,
              style: const TextStyle(color: Color(0xFFFEEB89)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Disable back navigation
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success Box
                Container(
                  width: 265,
                  height: 226,
                  decoration: ShapeDecoration(
                    color: const Color(0xFF101010),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 0.5, color: Color(0xFFFEEB89)),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x3F000000),
                        blurRadius: 4,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Gradient Check Circle
                      Container(
                        width: 63,
                        height: 63,
                        decoration: const ShapeDecoration(
                          shape: OvalBorder(),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFFB27B2B),
                              Color(0xFFFFEC8A),
                              Color(0xFFB37C2C),
                            ],
                          ),
                        ),
                        child: const Icon(Icons.check, color: Colors.black, size: 35),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Deleted".tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE6E6E6),
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "pdeleted".tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFE6E6E6),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Gradient Button
                Container(
                  width: 270,
                  height: 50,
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
                    borderRadius: BorderRadius.circular(80),
                  ),
                  child: ElevatedButton(
                    onPressed: () => _showExitDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(80),
                      ),
                    ),
                    child: Text(
                      'nextscreen'.tr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
