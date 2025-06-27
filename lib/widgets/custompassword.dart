import 'package:flutter/material.dart';
import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? errorText; // ✅ Shows red validation message
  final String hintText; // e.g., "Enter new password"
  final bool isRequired; // ✅ To show red asterisk

  const PasswordTextField({
    super.key,
    required this.controller,
    this.focusNode,
    this.errorText,
    this.hintText = 'Enter your password',
    this.isRequired = false, // ✅ Default false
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
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          obscureText: _obscureText,
          focusNode: widget.focusNode,
          cursorColor: AppColors.yellowHead,
          style: TextStyle(
            fontSize: AppFontSizes.small,
            color: AppColors.greyLight,
            fontWeight: AppFontWeights.buttonBold,
            fontFamily: 'Urbanist',
          ),
          decoration: InputDecoration(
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
            errorText: widget.errorText,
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
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: hasError ? Colors.redAccent : AppColors.greyLight,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: hasError ? Colors.redAccent : AppColors.yellowHead,
                width: 2,
              ),
            ),
            errorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.redAccent, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
