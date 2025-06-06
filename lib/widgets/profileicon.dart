import 'package:flutter/material.dart';

class Profileicon extends StatelessWidget {
  final String imagePath;
  final double size;

  const Profileicon({
    Key? key,
    required this.imagePath,
    this.size = 100,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            Colors.white.withAlpha(153),
            const Color(0x19676767),
          ],
        ),
        shape: const OvalBorder(
          side: BorderSide(
            width: 0.5,
            color: Color(0x5BD4AD55),
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: Image.asset(
              imagePath,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),

        ],
      ),
    );
  }
}
