import 'package:flutter/material.dart';

class FirstPurchasePrompt extends StatelessWidget {
  final Animation<double> animation;
  final String? partyName; // Made nullable


  const FirstPurchasePrompt({required this.animation, this.partyName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            Color(0x199C9999),
            const Color(0x19939191),
          ],
        ),
        shape: RoundedRectangleBorder(

        ),
      ),
      child: Column(
        children: [
          Text(
            "Add first purchase from $partyName",
            style: TextStyle(
              color: const Color(0xFF999999),
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: 5),
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, animation.value),
                child: Icon(Icons.arrow_downward, color: Color(0xFFB27B2B), size: 24),
              );
            },
          ),
        ],
      ),
    );
  }
}
