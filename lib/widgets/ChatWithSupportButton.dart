import 'package:flutter/material.dart';

class ChatWithSupportButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ChatWithSupportButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 325,
        height: 40,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 2,
              color: Color(0xFFB27B2B),
            ),
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: const Text(
          'Chat with support',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFB27B2B),
            fontSize: 16,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
