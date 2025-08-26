import 'package:flutter/material.dart';

class BottomBarPainter extends CustomPainter {
  final double bumpCenterX;
  final double bumpRadius;

  BottomBarPainter({required this.bumpCenterX, this.bumpRadius = 25});

  @override
  void paint(Canvas canvas, Size size) {
    final bumpY = size.height * 0.47 -20;
    final bumpWidth = bumpRadius * 1.5;
    final startX = bumpCenterX - bumpWidth / 1.6;
    final endX = bumpCenterX + bumpWidth / 1.6;

    final path = Path()
      ..moveTo(0, bumpY)
      ..lineTo(startX, bumpY)
      ..quadraticBezierTo(
        bumpCenterX,
        bumpY - bumpRadius,
        endX,
        bumpY,
      )
      ..lineTo(size.width, bumpY)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);

    final borderPaint = Paint()
      ..color = const Color(0xFFB27B2B)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final topBorderPath = Path()
      ..moveTo(0, bumpY)
      ..lineTo(startX, bumpY)
      ..quadraticBezierTo(
        bumpCenterX,
        bumpY - bumpRadius,
        endX,
        bumpY,
      )
      ..lineTo(size.width, bumpY);

    canvas.drawPath(topBorderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant BottomBarPainter oldDelegate) {
    return oldDelegate.bumpCenterX != bumpCenterX ||
        oldDelegate.bumpRadius != bumpRadius;
  }
}
