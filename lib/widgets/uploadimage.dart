import 'package:flutter/material.dart';

class Uploadimage extends StatelessWidget {
  final String label;
  final VoidCallback? onTap; // <-- Add callback

  const Uploadimage({
    Key? key,
    this.label = 'Upload image',
    this.onTap, // <-- Include it in constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector( // <-- Wrap with gesture detection
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 30,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          ),
          borderRadius: BorderRadius.circular(27),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF545454),
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
