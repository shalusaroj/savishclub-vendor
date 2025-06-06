import 'package:flutter/material.dart';

import 'AppFontSizes.dart';
import 'AppFontWeights.dart';

class GradientIconButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const GradientIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Centered Text
            Text(
              label,
              style:  TextStyle(
                color: Color(0xFF545454),
                fontSize: AppFontSizes.heading2,
                fontFamily: 'Urbanist',
                fontWeight: AppFontWeights.heading2,
              ),
            ),
            // Positioned Icon (left side, vertically centered)
            Positioned(
              left: 16,
              child: Icon(icon, color: Color(0xFF545454)),
            ),
          ],
        ),
      ),
    );
  }
}
