import 'package:flutter/material.dart';

import 'coloors.dart';

class SubmitButtonBar extends StatelessWidget {
  final bool isSubmitting;
  final bool isUpdate;
  final String selectedType;
  final VoidCallback onPressed;

  const SubmitButtonBar({
    super.key,
    required this.isSubmitting,
    required this.isUpdate,
    required this.selectedType,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return isSubmitting
        ? Center(
        child: const CircularProgressIndicator(color: AppColors.yellowHead))
        : InkWell(
      onTap: onPressed,
      child: Container(
        width: 344,
        height: 49,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          ),
          borderRadius: BorderRadius.circular(80),
        ),
        alignment: Alignment.center,
        child: Text(
          isUpdate ? "Update $selectedType" : "Add $selectedType",
          style: const TextStyle(
            color: Color(0xFF545454),
            fontSize: 16,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
