import 'package:flutter/material.dart';
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/custompassword.dart';
import '../../widgets/custombutton.dart';

class ChangeFormFields extends StatefulWidget {
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final VoidCallback onSubmit;

  const ChangeFormFields({
    super.key,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.onSubmit,
  });

  @override
  State<ChangeFormFields> createState() => _ChangeFormFieldsState();
}

class _ChangeFormFieldsState extends State<ChangeFormFields> {
  bool isButtonEnabled = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    widget.newPasswordController.addListener(_validateForm);
    widget.confirmPasswordController.addListener(_validateForm);
  }

  void _validateForm() {
    final newPwd = widget.newPasswordController.text;
    final confirmPwd = widget.confirmPasswordController.text;

    final isValid = newPwd.isNotEmpty &&
        confirmPwd.isNotEmpty &&
        newPwd.length >= 6 &&
        confirmPwd.length >= 6;

    setState(() {
      isButtonEnabled = isValid;
      if (!isValid) _isProcessing = false; // re-enable if form becomes invalid
    });
  }

  @override
  void dispose() {
    widget.newPasswordController.removeListener(_validateForm);
    widget.confirmPasswordController.removeListener(_validateForm);
    super.dispose();
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [AppColors.charcoal, AppColors.charcoalDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.yellowHead,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Urbanist',
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.yellowHead,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(100, 40),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      color: AppColors.charcoalDark,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Urbanist',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleContinue() {
    if (_isProcessing) return;

    final newPwd = widget.newPasswordController.text;
    final confirmPwd = widget.confirmPasswordController.text;

    if (newPwd.length < 6 || confirmPwd.length < 6) {
      _showDialog('Error', 'Password must be at least 6 characters long.');
      return;
    }

    if (newPwd != confirmPwd) {
      _showDialog('Error', 'Passwords do not match');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    widget.onSubmit();
    _showDialog('Success', 'Your password has been changed successfully!');
  }

  @override
  Widget build(BuildContext context) {
    final shouldEnableButton = isButtonEnabled && !_isProcessing;

    return Padding(
      padding: const EdgeInsets.only(top: 50.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        decoration: BoxDecoration(
          color: AppColors.charcoalDark,
          border: Border.all(color: AppColors.yellowHead, width: 0.5),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reset your Password',
              style: TextStyle(
                fontSize: AppFontSizes.subheading,
                fontWeight: AppFontWeights.heading1,
                fontFamily: 'Urbanist',
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 60),
            Text(
              'New Password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.greyLight,
              ),
            ),
            const SizedBox(height: 8),
            PasswordTextField(controller: widget.newPasswordController),
            const SizedBox(height: 20),
            Text(
              'Confirm Password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.greyLight,
              ),
            ),
            const SizedBox(height: 8),
            PasswordTextField(controller: widget.confirmPasswordController),
            const SizedBox(height: 90),
            GradientButton(
              text: _isProcessing ? 'Processing...' : 'Continue',
              onTap: shouldEnableButton ? _handleContinue : null,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
