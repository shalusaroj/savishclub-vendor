import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savishclub_vendor/core/provider/forgot_password_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ForgotPasswordProvider>(
      builder: (context, forgotPasswordProvider, child) {
        return Scaffold(
          appBar: AppBar(title: Text('Forgot Password')),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: 'Enter your email'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  if (forgotPasswordProvider.isLoading)
                    CircularProgressIndicator(),
                  if (forgotPasswordProvider.errorMessage != null)
                    Text(
                      forgotPasswordProvider.errorMessage!,
                      style: TextStyle(color: Colors.red),
                    ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: forgotPasswordProvider.isLoading
                        ? null
                        : () {
                      if (_formKey.currentState!.validate()) {
                        forgotPasswordProvider.sendOtp(_emailController.text.trim());
                      }
                    },
                    child: Text('Send OTP'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
