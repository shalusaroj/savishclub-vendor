import 'package:flutter/material.dart';

import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class AuthButtonLabel extends StatelessWidget {
  final String text;

  const AuthButtonLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.yellowHead,
          fontSize: AppFontSizes.heading2,
          fontFamily: 'Urbanist',
          fontWeight: AppFontWeights.heading2,
        ),
      ),
    );
  }
}
