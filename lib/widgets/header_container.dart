import 'package:flutter/material.dart';


import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart'; // if you have AppFontSizes and AppFontWeights here

class LoginHeaderContainer extends StatelessWidget {
  final String title;

  const LoginHeaderContainer({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 91,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.charcoal, AppColors.charcoal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(23),
            topRight: Radius.circular(23),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center, // Align horizontally at the start (left)
          mainAxisAlignment: MainAxisAlignment.start,  // Align vertically centered
          children: [
            SizedBox(height: 14,),
            Text(
              title,
              style: TextStyle(
                fontSize: AppFontSizes.subheading,
                fontWeight: AppFontWeights.buttonBold,
                color: Colors.white,
              ),
            ),
          ],
        ),

      ),
    );
  }
}
