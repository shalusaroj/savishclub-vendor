import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../core/provider/PasswordResetProvider.dart';
import '../../../widgets/NoInternetScreen.dart';
import '../../../widgets/chnage_form_fileds.dart';
import '../../../widgets/header_container.dart';
import '../helper/hasInternetConnection.dart';

class ConfirmPasswordScreen extends StatefulWidget {
  final String? email;
  final String? otp;

  const ConfirmPasswordScreen({
    super.key,
    this.email,
    this.otp,
  });

  @override
  _ConfirmPasswordScreenState createState() => _ConfirmPasswordScreenState();
}

class _ConfirmPasswordScreenState extends State<ConfirmPasswordScreen> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _submitPasswordChange() async {
    final email = widget.email?.trim() ?? '';
    final otp = widget.otp?.trim() ?? '';
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    // 🔌 Internet Check
    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);         // Close no internet screen
              _submitPasswordChange();        // Retry submission
            },
          ),
        ),
      );
      return;
    }

    final String apiUrl = "https://www.savieshclub.com/restapi/vendor/verifyotp.php";

    final Map<String, String> requestBody = {
      "email": email,
      "otp": otp,
      "password": newPassword,
    };

    print('Request Body: ${json.encode(requestBody)}');

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['status'] == 'success') {
          Navigator.pushReplacementNamed(context, '/login');
          return;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'] ?? 'Verification failed')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to verify. Try again later.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PasswordResetProvider>(
      builder: (context, provider, child) {
        return WillPopScope(
          onWillPop: () async {
            // Prevent the user from going back to the OTP screen
            return false; // Returning false prevents the back navigation
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false, // Prevent keyboard from overlapping UI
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
                          reverse: true, // ensures focus fields stay visible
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
                                      LoginHeaderContainer(title: 'Change Password'),
                                      Form(
                                        key: _formKey,
                                        child: ChangeFormFields(
                                          newPasswordController: newPasswordController,
                                          confirmPasswordController: confirmPasswordController,
                                          onSubmit: () {
                                            if (_formKey.currentState?.validate() ?? false) {
                                              _submitPasswordChange();
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 40),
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
          ),
        );
      },
    );
  }
}
