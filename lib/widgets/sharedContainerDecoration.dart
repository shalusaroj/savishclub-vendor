import 'package:flutter/material.dart';

import 'coloors.dart';


BoxDecoration sharedContainerDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment(0.5, -1.64),
      end: Alignment(0.5, 1.0),
      colors: [
        AppColors.charcoal,
        AppColors.charcoalDark,     // Grey shade
      ],
    ),
    border: Border.all(
      width: 1.2,
      color: const Color(0x5BD4AD55),  // Border color
    ),
    borderRadius: BorderRadius.circular(14),  // Rounded corners
  );
}
