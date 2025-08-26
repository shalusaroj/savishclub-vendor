import 'package:flutter/material.dart';


class GradientBorderButton extends StatefulWidget {
  final VoidCallback onPressed;
  const GradientBorderButton({Key? key, required this.onPressed}) : super(key: key);

  @override
  _GradientBorderButtonState createState() => _GradientBorderButtonState();
}

class _GradientBorderButtonState extends State<GradientBorderButton> {
  bool _isPressed = false;

  void _togglePressed() {
    setState(() {
      _isPressed = !_isPressed;
    });
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePressed,
      child: Container(
        width: 100,
        height: 33,
        alignment: Alignment.center,
        decoration: _isPressed
            ? ShapeDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 1,
              color: Color(0xFFB27B2B),
            ),
            borderRadius: BorderRadius.circular(7),
          ),
        )
            : ShapeDecoration(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 1,
              color: Color(0xFFB27B2B),
            ),
            borderRadius: BorderRadius.circular(7),
          ),
        ),
        child: Text(
          'Add product',
          style: TextStyle(
            color: _isPressed ? const Color(0xFF545454) : const Color(0xFFB27B2B),
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
