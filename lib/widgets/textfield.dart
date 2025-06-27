import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomDarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final bool isRequired;
  final FocusNode? focusNode; // NEW: Added FocusNode property
  final TextInputAction? textInputAction; // Added back from previous suggestion

  const CustomDarkTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.keyboardType,
    required this.obscureText,
    this.validator,
    this.maxLength,
    this.inputFormatters,
    this.isRequired = false,
    this.focusNode, // NEW: Initialized
    this.textInputAction, // Initialized
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      focusNode: focusNode, // NEW: Passed the focusNode to TextFormField
      textInputAction: textInputAction, // Passed textInputAction
      style: const TextStyle(color: Color(0xFF999999)),
      cursorColor: const Color(0xFF999999),
      decoration: InputDecoration(
        label: RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(color: Color(0xFF999999)),
            children: isRequired
                ? [
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ]
                : [],
          ),
        ),
        hintStyle: const TextStyle(color: Color(0xFF999999)),
        counterText: '',
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF999999)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF999999), width: 2),
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF999999)),
        ),
      ),
    );
  }
}