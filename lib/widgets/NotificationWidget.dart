import 'package:flutter/material.dart';

import 'coloors.dart';

class NotificationWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const NotificationWidget({
    Key? key,
    required this.title,
    required this.icon,
    required this.iconColor,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: 0.64,
        child: Container(
          height: 57,
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: Alignment(0.50, -1.64),
              end: Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
               Icon(
                  icon,
                  size: 22,
                  color: Color(0xFFFEEB89),
                ),

              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Urbanist',
                  ),
                ),
              ),
              GestureDetector(
                onTap: onTap,
                child: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 20,
                    color: Color(0xFF999999),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
