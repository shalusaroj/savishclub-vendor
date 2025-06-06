import 'package:flutter/material.dart';

class EmailSentPopup extends StatelessWidget {
  const EmailSentPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 265,
      height: 226,
      decoration: ShapeDecoration(
        color: const Color(0xFF101010),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 0.50,
            color: Color(0xFFFEEB89),
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x3F000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Gradient Circle Background
          Positioned(
            left: 101,
            top: 20,
            child: Container(
              width: 63,
              height: 63,
              decoration: const ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFFB27B2B),
                    Color(0xFFFFEC8A),
                    Color(0xFFB37C2C),
                  ],
                ),
                shape: OvalBorder(),
              ),
            ),
          ),

          // Center Icon Circle (Gray Box as placeholder)
          Positioned(
            left: 115.89,
            top: 34.89,
            child: Container(
              width: 34.36,
              height: 34.36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF545454),
              ),
              // You can replace this with an icon if desireds
              child: Icon(Icons.email, color: Colors.grey, size: 18),
            ),
          ),

          // Title Text
          const Positioned(
            left: 71,
            top: 110,
            child: Text(
              'Check your email',
              style: TextStyle(
                color: Color(0xFFE6E6E6),
                fontSize: 16,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Subtitle Text
          const Positioned(
            left: 49,
            top: 140,
            child: Text(
              'We have sent a code on your \nregistered email',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF999999),
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
