import 'package:flutter/material.dart';
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../view/screens/auth_screen/forgot_password_screen.dart';
import '../view/screens/auth_screen/sinup_screen.dart';
import 'AuthRedirectText.dart';
import 'custombutton.dart';
import 'custompassword.dart';
import 'package:savishclub_vendor/widgets/textfield.dart';

class LoginFormFields extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;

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
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50.0, bottom: 80),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 33),
        decoration: BoxDecoration(
          color: AppColors.charcoalDark,
          border: Border.all(color: AppColors.yellowHead, width: 0.5),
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

            // EMAIL
            CustomDarkTextField(
              controller: widget.emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              obscureText: false,
              focusNode: _emailFocusNode,
              validator: (value) {
                if (value == null || value.isEmpty) return "Enter email";
                return null;
              },
            ),

            const SizedBox(height: 24),

            // PASSWORD
            PasswordTextField(
              controller: widget.passwordController,
              focusNode: _passwordFocusNode,
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ForgotPasswordScreen()),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(
                      color: AppColors.yellowHead,
                      fontSize: AppFontSizes.small,
                      fontWeight: AppFontWeights.buttonBold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 90),

            GradientButton(
              text: 'Login',
              onTap: () {
                print("🔥 LOGIN BUTTON PRESSED");
                widget.onLogin();
              },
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
                  MaterialPageRoute(builder: (_) => SinupScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
