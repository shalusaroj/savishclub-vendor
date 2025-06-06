import 'package:flutter/material.dart';

import 'coloors.dart';

class VerificationBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final IconData icon;
  final bool isEmail;

  const VerificationBanner({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.icon,
    required this.isEmail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color iconColor = isEmail ? Colors.red : const Color(0xFFFEEB89);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: Container(
          height: 57,
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(0.50, -1.64),
              end: Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
            shape: RoundedRectangleBorder(
              side: BorderSide(width: 0.2, color: color),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          child: Stack(
            children: [
              // Left icon container
              Positioned(
                left: 12,
                top: 16,
                child: Icon(
                  icon,
                  size: 22,
                  color: iconColor,
                ),
              ),

              // Title & subtitle
              Positioned(
                left: 51,
                top: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Urbanist',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF999999),
                        decoration: TextDecoration.underline,
                        fontFamily: 'Urbanist',
                      ),
                    ),
                  ],
                ),
              ),

              // Right arrow icon
              Positioned(
                right: 12,
                top: (57 - 24) / 2,
                child: Icon(
                  Icons.arrow_forward,
                  size: 20,
                  color: const Color(0xFF999999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
