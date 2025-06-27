import 'package:flutter/material.dart';
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/textfield.dart';
import '../../widgets/custombutton.dart';

class PasswordFormCard extends StatefulWidget {
  final TextEditingController emailController;
  final Future<void> Function() onSubmit; // ✅ Async type
  final GlobalKey<FormState> formKey;

  const PasswordFormCard({
    super.key,
    required this.emailController,
    required this.onSubmit,
    required this.formKey,
  });

  @override
  State<PasswordFormCard> createState() => _PasswordFormCardState();
}

class _PasswordFormCardState extends State<PasswordFormCard> {
  bool _isLoading = false; // ✅ Track button state
  final FocusNode _emailFocusNode = FocusNode(); // Create a FocusNode


  Future<void> _handleSubmit() async {
    if (_isLoading) return; // ✅ Prevent double tap

    if (widget.formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true); // Disable button

      try {
        await widget.onSubmit(); // ✅ Await async callback
      } finally {
        if (mounted) {
          setState(() => _isLoading = false); // Re-enable if needed
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        decoration: BoxDecoration(
          color: AppColors.charcoalDark,
          border: Border.all(
            color: AppColors.yellowHead,
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reset Password',
              style: TextStyle(
                fontSize: AppFontSizes.subheading,
                fontWeight: AppFontWeights.heading1,
                fontFamily: 'Urbanist',
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Enter your registered email, and we'll send you a reset code.",
              style: TextStyle(
                fontSize: AppFontSizes.heading2,
                fontWeight: AppFontWeights.bottomText,
                fontFamily: 'Urbanist',
                color: AppColors.greyLight,
              ),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 40),

            Form(
              key: widget.formKey,
              child: CustomDarkTextField(
                controller: widget.emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                obscureText: false,
                focusNode: _emailFocusNode, // Assign the FocusNode
                isRequired: true,


                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
            ),

            const SizedBox(height: 195),

            _isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.yellowHead))
                : GradientButton(
              text: 'Next',
              onTap: _handleSubmit, // ✅ Use guarded handler
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
