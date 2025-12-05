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
  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().loadCredentials();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/Login.png', fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 42),
              child: Form(
                key: viewModel.formKey,                  // ✅ IMPORTANT
                child: Column(
                  children: [
                    Image.asset('assets/images/logo.png', width: 120),
                    const SizedBox(height: 20),

                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        LoginHeaderContainer(title: 'Login'),
                        LoginFormFields(
                          emailController: viewModel.emailController,
                          passwordController: viewModel.passwordController,
                          onLogin: () => viewModel.login(context),
                        ),
                      ],
                    ),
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
