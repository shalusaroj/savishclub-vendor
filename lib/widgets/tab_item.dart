import 'package:flutter/material.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';

class TabItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final double height;
  final bool isActive;
  final ValueChanged<int> onTap;

  const TabItem({
    super.key,
    required this.index,
    required this.icon,
    required this.label,
    required this.height,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color activeColor = AppColors.activeColor;
    Color inactiveColor = AppColors.inactiveColor;
    double iconSize = height * 0.20;
    double labelFont = height * 0.08;
    double circleSize = height * 0.6;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(50), // makes the whole area tappable
        splashColor: Colors.yellow.withOpacity(0.2), // optional: visual feedback
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: height * 0.05, horizontal: height * 0.03),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            transform: Matrix4.translationValues(0, isActive ? -height * 0.05 : 0, 0),
            child: isActive
                ? Container(
              width: circleSize,
              height: circleSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFB27B2B),
                    Color(0xFFFFEC8A),
                    Color(0xFFB37C2C),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: iconSize, color: activeColor),
                  SizedBox(height: height * 0.01),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: labelFont,
                      color: activeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: iconSize, color: inactiveColor),
                SizedBox(height: height * 0.02),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: labelFont,
                    color: inactiveColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
