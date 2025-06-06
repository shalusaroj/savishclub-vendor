import 'package:flutter/material.dart';

class Locationwidget extends StatelessWidget {
  final VoidCallback onTap;

  const Locationwidget({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap, // Trigger the callback
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: ShapeDecoration(
          color: const Color(0xFF151616),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 4,
              color: const Color(0xFFB27B2B),
            ),
            borderRadius: BorderRadius.circular(40),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFFB27B2B)),
              const SizedBox(width: 30),
              const Text(
                'Select your location',
                style: TextStyle(
                  color: Color(0xFFB27B2B),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
