import 'package:flutter/material.dart';

class Documentstuts extends StatelessWidget {
  final String label;
  final Color borderColor;
  final Color textColor;

  const Documentstuts({
    Key? key,
    required this.label,
    required this.borderColor,
    required this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 33,
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1, color: borderColor),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(7.0),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
