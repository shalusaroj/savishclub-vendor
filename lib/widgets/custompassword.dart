import 'package:flutter/material.dart';
import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;

  const PasswordTextField({super.key, required this.controller});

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        TextField(
          controller: widget.controller,
          obscureText: _obscureText,
          cursorColor: AppColors.yellowHead, // Cursor color for visibility
          style:TextStyle(
            fontSize: AppFontSizes.small,
            color: AppColors.greyLight,
            fontWeight: AppFontWeights.buttonBold,
            fontFamily: 'Urbanist',
          ),
          decoration: InputDecoration(
            labelText: 'Enter your password',
            labelStyle: TextStyle(
              color: Colors.white54,
              fontSize: 14,
              fontWeight: AppFontWeights.buttonBold,
              fontFamily: 'Urbanist',
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility_off : Icons.visibility,
                color: AppColors.greyLight,
              ),
              onPressed: _toggleVisibility,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.greyLight),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.greyLight, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
