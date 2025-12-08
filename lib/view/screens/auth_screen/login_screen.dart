import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodel/Auth_view_model.dart';
import '../../../widgets/coloors.dart';
import '../../../widgets/header_container.dart';
import '../../../widgets/login_form_card.dart';

class AuthLoginScreen extends StatefulWidget {
  const AuthLoginScreen({super.key});

  @override
  State<AuthLoginScreen> createState() => _AuthLoginScreenState();
}

class _AuthLoginScreenState extends State<AuthLoginScreen> {
  // ⭐ FIX: Local formKey (NO MORE GlobalKey duplication)
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    // Load saved login credentials once
    Future.microtask(() {
      if (mounted) {
        context.read<AuthViewModel>().loadCredentials();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ⭐ FULL SCREEN BACKGROUND IMAGE FIX
          SizedBox.expand(
            child: Image.asset(
              'assets/images/Login.png',
              fit: BoxFit.cover,
            ),
          ),

          // ⭐ MAIN CONTENT
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 42),

              child: Form(
                key: _formKey, // ⭐ FIX: Local form key used here
                child: Column(
                  children: [
                    // APP LOGO
                    Image.asset('assets/images/logo.png', width: 120),
                    const SizedBox(height: 20),

                    // LOGIN HEADER + CARD
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        LoginHeaderContainer(title: 'Login'),

                        LoginFormFields(
                          emailController: viewModel.emailController,
                          passwordController: viewModel.passwordController,

                          onLogin: () {
                            if (_formKey.currentState!.validate()) {
                              viewModel.login(context);
                            }
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
