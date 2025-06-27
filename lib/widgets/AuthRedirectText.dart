import 'package:flutter/material.dart';
import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class AuthRedirectText extends StatelessWidget {
  final String questionText;
  final String actionText;
  final VoidCallback onTap;
  final Color questionColor;
  final Color actionColor;

  const AuthRedirectText({
    super.key,
    required this.questionText,
    required this.actionText,
    required this.onTap,
    this.questionColor = AppColors.greyLight,
    this.actionColor = AppColors.yellowHead,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          questionText,
          style: TextStyle(
            fontSize: AppFontSizes.small,
            fontFamily: "Urbanist",
            fontWeight: AppFontWeights.bottomText,
            color: questionColor,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          behavior: HitTestBehavior.translucent, // 👈 allow tap on padding
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10.0), // 👈 increases tappable area
            child: Text(
              actionText,
              style: TextStyle(
                fontSize: AppFontSizes.small,
                fontFamily: "Urbanist",
                fontWeight: AppFontWeights.buttonBold,
                color: actionColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
