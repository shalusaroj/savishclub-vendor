// auth_welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/AuthWelcomeViewModel.dart';
import '../widgets/welcomewidget.dart';


class AuthWelcomeScreen extends StatelessWidget {
  const AuthWelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthWelcomeViewModel(),
      child: Consumer<AuthWelcomeViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            body: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.height,
                      child: Image.asset(
                        "assets/images/auth_wel.png",
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      left: 8,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).size.height * 0.55,
                      left: 0,
                      right: 0,
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF4F5F9),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(22),
                            topRight: Radius.circular(22),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 17.0, right: 17),
                          child: Column(
                            children: [
                              const SizedBox(height: 18),
                              buildHeaderText('welcomeauth'.tr),
                              const SizedBox(height: 20),
                              buildDescriptionText('fitauth'.tr),
                              buildDescriptionText('relaxationauth'.tr),
                              buildDescriptionText('dishauth'.tr),
                              const SizedBox(height: 18),
                              buildGoogleLoginButton(),
                              const SizedBox(height: 20),
                              buildCreateAccountButton(context),
                              SizedBox(height: 12),
                              buildAlreadyHaveAccountText(context),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
