import 'package:flutter/material.dart';
import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;

  /// If parent want to override error, they can pass errorText
  final String? errorText;

  final String hintText;
  final bool isRequired;

  const PasswordTextField({
    super.key,
    required this.controller,
    this.focusNode,
    this.errorText,
    this.hintText = 'Enter your password',
    this.isRequired = false,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscureText = true;

  void _toggleVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final manualError = widget.errorText;

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: _obscureText,
      cursorColor: AppColors.yellowHead,

      // ⭐ FIXED VALIDATOR
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Enter password";
        }
        // no error
        return null;
      },

      style: TextStyle(
        fontSize: AppFontSizes.small,
        color: AppColors.greyLight,
        fontWeight: AppFontWeights.buttonBold,
        fontFamily: 'Urbanist',
      ),

      decoration: InputDecoration(
        // LABEL WITH REQUIRED ASTERISK
        label: RichText(
          text: TextSpan(
            text: widget.hintText,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'Urbanist',
            ),
            children: widget.isRequired
                ? const [
              TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]
                : [],
          ),
        ),

        // ⭐ MANUAL ERROR + VALIDATOR ERROR BOTH SUPPORTED
        errorText: manualError,
        errorStyle: const TextStyle(
          color: Colors.redAccent,
          fontSize: 12,
          fontFamily: 'Urbanist',
        ),

        suffixIcon: IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: AppColors.greyLight,
          ),
          onPressed: _toggleVisibility,
        ),

        // Borders
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: manualError != null ? Colors.redAccent : AppColors.greyLight,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: manualError != null ? Colors.redAccent : AppColors.yellowHead,
            width: 2,
          ),
        ),
      ),
    );
  }
}
