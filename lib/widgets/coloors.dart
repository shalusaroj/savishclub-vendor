import 'package:flutter/material.dart';

class AppColors {
  static const Color greyDark = Color(0xFF545454);
  static const Color greyLight = Color(0xFF999999);
  static const Color yellowHead = Color(0xFFFEEB89);
  static const Color greenStrokeTransparent = Color(0x5BD4AD55); // 36% opacity
  static const Color greenSolid = Color(0xFF03B60C);
  static const Color redSolid = Color(0xFFEA0003);
  static const Color brownDark = Color(0xFFB27B2B);
  static const Color yellowLight = Color(0xFFFFEC8A);
  static const Color brownLight = Color(0xFFB37C2C);
  static const Color blackSolid = Color(0xFF101010);
  static const Color greyGradientStart = Color.fromARGB(153, 255, 255, 255); // white with alpha
  static const Color greyGradientEnd = Color(0x19676767); // 10% opacity gray
  static const Color charcoal = Color(0xFF3E4040);
  static const Color charcoalDark = Color(0xFF111111);
  static const Color activeColor = const Color(0xff967906);
  static const Color inactiveColor = const Color(0xFF545454);

  static const LinearGradient goldenGradient = LinearGradient(
    begin: Alignment(0.00, 0.50),
    end: Alignment(1.00, 0.50),
    colors: [brownDark, yellowLight, brownLight],
  );

  static const LinearGradient whiteToGreyGradient = LinearGradient(
    begin: Alignment(0.50, -1.64),
    end: Alignment(0.50, 1.00),
    colors: [greyGradientStart, greyGradientEnd],
  );

  static const LinearGradient darkCharcoalGradient = LinearGradient(
    begin: Alignment(0.50, -1.64),
    end: Alignment(0.50, 1.00),
    colors: [charcoal, charcoalDark],
  );

  static const LinearGradient progressgradient = LinearGradient(
    begin: Alignment(0.50, -1.64),
    end: Alignment(0.50, 1.00),
    colors: [const Color(0xFFB27B2B), const Color(0xFFFFEC8A), const Color(0xFFB37C2C)],
  );

}
