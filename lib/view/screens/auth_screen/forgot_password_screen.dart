import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/otp_screen.dart';

import '../../../widgets/backbutton.dart';
import '../../../widgets/header_container.dart';
import '../../../widgets/password_form_card.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false; // Add a flag to show the loading state

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _showThemedDialog({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: ShapeDecoration(
            color: const Color(0xFF101010),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 0.5, color: Color(0xFFFEEB89)),
              borderRadius: BorderRadius.circular(22),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, 4),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 80, color: iconColor),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFEEB89),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEEB89),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Text(buttonText, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true; // Show loading indicator
    });

    final email = emailController.text.trim();
    const url = 'https://www.savieshclub.com/restapi/vendor/forgotpassword.php';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      setState(() {
        isLoading = false; // Hide loading indicator
      });

      print('OTP API Response: ${response.body}'); // ✅ Log response body

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['message'] == 'OTP sent to your email') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('saved_email', email);

          _showThemedDialog(
            icon: Icons.check_circle,
            iconColor: Colors.green,
            title: 'Success',
            message: data['message'],
            buttonText: 'Proceed',
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OtpScreen()),
              );
            },
          );
        } else {
          _showThemedDialog(
            icon: Icons.error_outline,
            iconColor: Colors.red,
            title: 'Error',
            message: data['message'],
            buttonText: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          );
        }
      } else {
        _showThemedDialog(
          icon: Icons.error_outline,
          iconColor: Colors.red,
          title: 'Error',
          message: 'Failed to send OTP. Please try again.',
          buttonText: 'OK',
          onPressed: () => Navigator.of(context).pop(),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false; // Hide loading indicator
      });

      _showThemedDialog(
        icon: Icons.error_outline,
        iconColor: Colors.red,
        title: 'Error',
        message: 'An error occurred: $e',
        buttonText: 'OK',
        onPressed: () => Navigator.of(context).pop(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Login.png',
              fit: BoxFit.cover,
            ),
          ),
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    reverse: true, // ✅ ensures focus fields stay visible
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 42,
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 120,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const LoginHeaderContainer(title: 'Forgot Password'),
                                PasswordFormCard(
                                  emailController: emailController,
                                  onSubmit: _sendOtp,
                                  formKey: _formKey, // ✅ Pass the formKey here
                                ),
                                if (isLoading)
                                  Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
