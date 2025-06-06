import 'package:flutter/material.dart';
import 'coloors.dart';

class Ellipseappbar extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap; // <-- Add onTap

  const Ellipseappbar({
    Key? key,
    required this.icon,
    this.iconColor = Colors.white,
    this.onTap, // <-- Add to constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // <-- Handle the tap
      child: Container(
        width: 39,
        height: 39,
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              AppColors.charcoalDark,
            ],
          ),
          shape: const OvalBorder(
            side: BorderSide(
              width: 0.5,
              color: Color(0x5BD4AD55),
            ),
          ),
        ),
        child: Center(
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
      ),
    );
  }
}
