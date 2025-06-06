import 'package:flutter/material.dart';

import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';


class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 55,
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin:  Alignment(0.50, -1.64),
              end:  Alignment(0.50, 1.00),
              colors: [
                AppColors.greyGradientEnd,
                AppColors.charcoalDark,
              ],
            ),
            shape: RoundedRectangleBorder(
              side:  BorderSide(
                width: 0.5,
                color: AppColors.greenStrokeTransparent,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
         Positioned(
          left: 16,
          top: 12,
          child: Image.asset("assets/images/Google.png"),
        ),
         Positioned(
          left: 89,
          top: 13,
          child: SizedBox(
            width: 188,
            child: Text(
              'Continue with google',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.greyLight,
                fontSize: AppFontSizes.heading2,
                fontFamily: 'Urbanist',
                fontWeight: AppFontWeights.heading2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
