import 'package:flutter/material.dart';

InputDecoration customInputDecoration(String label,
    {String? hint, bool isRequired = false, bool useRichLabel = true}) {
  return InputDecoration(
    label: useRichLabel
        ? RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Color(0xFF999999),
          fontSize: 14,
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w500,
        ),
        children: isRequired
            ? const [
          TextSpan(
            text: ' *',
            style: TextStyle(
              color: Colors.red,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ]
            : [],
      ),
    )
        : null,
    hintText: hint,
    hintStyle: const TextStyle(
      color: Color(0xFF999999),
      fontSize: 14,
      fontFamily: 'Urbanist',
      fontWeight: FontWeight.w400,
    ),
    filled: true,
    fillColor: Colors.transparent,
    counterText: "",
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
    ),
  );
}
