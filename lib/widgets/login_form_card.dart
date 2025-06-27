import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';
import 'package:savishclub_vendor/widgets/textfield.dart';
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../view/screens/auth_screen/forgot_password_screen.dart';
import '../view/screens/auth_screen/sinup_screen.dart';
import 'AuthRedirectText.dart';
import 'custombutton.dart';
import 'custompassword.dart';

class LoginFormFields extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final void Function(String email, String password) onLogin;

  const LoginFormFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
  });

  @override
  State<LoginFormFields> createState() => _LoginFormFieldsState();
}

class _LoginFormFieldsState extends State<LoginFormFields> {
  bool _isLoading = false;
  final FocusNode _emailFocusNode = FocusNode(); // Create a FocusNode
  final FocusNode _PasswordFocusNode = FocusNode();

  void _showGradientErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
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
                  style: TextStyle(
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
                    minimumSize: Size(100, 40),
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

  void _handleLogin(BuildContext context) {
    String email = widget.emailController.text.trim();
    String password = widget.passwordController.text.trim();

    if (email.isEmpty && password.isEmpty) {
      _showGradientErrorDialog(
        context,
        'All fields required. Please enter email and password',
      );
      return;
    } else if (email.isEmpty) {
      _showGradientErrorDialog(
        context,
        'Please enter email',
      );
      return;
    } else if (password.isEmpty) {
      _showGradientErrorDialog(
        context,
        'Please enter password',
      );
      return;
    }

    widget.onLogin(email, password);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50.0, bottom: 80),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 33),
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
              'Hello, welcome back!',
              style: TextStyle(
                fontSize: AppFontSizes.subheading,
                fontWeight: AppFontWeights.heading1,
                fontFamily: 'Urbanist',
                color: AppColors.greyGradientStart,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Login to continue',
              style: TextStyle(
                fontSize: AppFontSizes.subheading1,
                fontWeight: AppFontWeights.buttonBold,
                fontFamily: 'Urbanist',
                color: AppColors.greyLight,
              ),
            ),
            const SizedBox(height: 30),

            CustomDarkTextField(
              controller: widget.emailController,
              label: 'Username or email',
              keyboardType: TextInputType.emailAddress,
              obscureText: false,
              focusNode: _emailFocusNode, // Assign the FocusNode

            ),
            const SizedBox(height: 24),

            PasswordTextField(
              controller: widget.passwordController,
              focusNode: _PasswordFocusNode, // Pass the FocusNode
            ),
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ForgotPasswordScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(8), // Optional ripple radius
                child: Padding(
                  padding: const EdgeInsets.all(10.0), // 👈 Enlarged tappable area
                  child: Text(
                    'Forgot password',
                    style: TextStyle(
                      color: AppColors.yellowHead,
                      fontSize: AppFontSizes.small,
                      fontWeight: AppFontWeights.buttonBold,
                      fontFamily: 'Urbanist',
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 90),

            _isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.yellowHead))
                : GradientButton(
              text: 'Login',
              onTap: () => _handleLogin(context),
            ),

            const SizedBox(height: 20),

            AuthRedirectText(
              questionText: 'Do not have account?',
              actionText: 'Sign up',
              questionColor: AppColors.greyLight,
              actionColor: AppColors.yellowHead,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SinupScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
