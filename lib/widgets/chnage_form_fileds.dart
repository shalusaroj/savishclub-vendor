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

  String? _newPwdError;
  String? _confirmPwdError;

  @override
  void initState() {
    super.initState();
    widget.newPasswordController.addListener(_validateForm);
    widget.confirmPasswordController.addListener(_validateForm);
    _validateForm();
  }

  void _validateForm() {
    final newPwd = widget.newPasswordController.text;
    final confirmPwd = widget.confirmPasswordController.text;

    setState(() {
      _newPwdError = newPwd.isEmpty || newPwd.length >= 6
          ? null
          : 'Password must be at least 6 characters long.';
      _confirmPwdError = confirmPwd.isEmpty || confirmPwd.length >= 6
          ? null
          : 'Password must be at least 6 characters long.';

      isButtonEnabled = newPwd.length >= 6 && confirmPwd.length >= 6;
      if (!isButtonEnabled) _isProcessing = false;
    });
  }

  @override
  void dispose() {
    widget.newPasswordController.removeListener(_validateForm);
    widget.confirmPasswordController.removeListener(_validateForm);
    super.dispose();
  }



  void _showGradientErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    color: Colors.red,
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
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.charcoalDark,
                    backgroundColor: AppColors.yellowHead,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 265,
              padding: const EdgeInsets.all(20),
              decoration: ShapeDecoration(
                color: const Color(0xFF101010),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(
                    width: 0.5,
                    color: Color(0xFFFEEB89),
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Color(0xFFFEEB89),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onOkay != null) onOkay();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: const Color(0xFFFEEB89),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Future<void> _handleContinue() async {
    if (_isProcessing) return;

    final newPwd = widget.newPasswordController.text;
    final confirmPwd = widget.confirmPasswordController.text;

    if (newPwd.length < 6 || confirmPwd.length < 6) {
      _showGradientErrorDialog(context, 'Password must be at least 6 characters long.');
      return;
    }

    if (newPwd != confirmPwd) {
      _showGradientErrorDialog(context, 'Passwords do not match! Please enter the same New Password and Confirm Password.');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 600));
       widget.onSubmit();

      if (mounted) {
        _showSuccessDialog(
          context,
          title: 'Success',
          content: 'Your password has been changed successfully!',
        );
      }
    } catch (e) {
      if (mounted) {
        _showGradientErrorDialog(context, 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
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

            PasswordTextField(
              controller: widget.newPasswordController,
              hintText: 'Enter new password',
              errorText: _newPwdError,
              isRequired: true,
            ),
            const SizedBox(height: 8),
            PasswordTextField(
              controller: widget.confirmPasswordController,
              hintText: 'Confirm new password',
              errorText: _confirmPwdError,
              isRequired: true,

            ),

            const SizedBox(height: 60),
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
