import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';

import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/AuthButtonLabel.dart';
import '../../widgets/CreateAccountButton.dart';
import '../../widgets/GoogleButton.dart';
import '../../widgets/coloors.dart';
import 'auth_screen/sinup_screen.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with WidgetsBindingObserver {
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    //requestPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      recheckPermissionsAfterSettings();
    }
  }

  Future<void> requestPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAsked = prefs.getBool('hasAskedPermissions') ?? false;

    if (hasAsked) return;

    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.storage,
      Permission.notification,
      Permission.contacts,
    ].request();

    await prefs.setBool('hasAskedPermissions', true);

    if (statuses.values.any((status) => status.isDenied)) {
      showPermissionDeniedDialog();
    }
  }

  Future<void> recheckPermissionsAfterSettings() async {
    final statuses = await [
      Permission.location,
      Permission.storage,
      Permission.notification,
      Permission.contacts,
    ].request();

    final allGranted = statuses.values.every((status) => status.isGranted);
    if (allGranted && _dialogShown && Navigator.canPop(context)) {
      Navigator.pop(context); // Close dialog
      _dialogShown = false;
    }
  }

  void showPermissionDeniedDialog() {
    _dialogShown = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 328,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0.50, -1.64),
                end: Alignment(0.50, 1.00),
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Permissions Required',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Some permissions are denied.\nPlease allow them in settings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFB0B0B0),
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          _dialogShown = false;
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        openAppSettings();
                      },
                      child: const Text(
                        "Open Settings",
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.53, -0.73),
            end: Alignment(0.50, 1.00),
            colors: [AppColors.charcoal, AppColors.charcoalDark],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 120),
              const SizedBox(
                width: double.infinity,
                child: Text(
                  'Welcome',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppFontSizes.heading1,
                    fontFamily: 'Urbanist',
                    fontWeight: AppFontWeights.heading1,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const SizedBox(
                width: double.infinity,
                child: Text(
                  'Your all-in-one destination for dining, fitness\nrelaxation, and premium shopping.\nthis is a masterpiece!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.greyLight,
                    fontSize: AppFontSizes.heading2,
                    fontFamily: 'Urbanist',
                    fontWeight: AppFontWeights.buttonBold,
                  ),
                ),
              ),
              const SizedBox(height: 50),
              Image.asset(
                'assets/images/welcome.png',
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.only(left: 16.0,right: 16),
                child: GoogleButton(),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.only(left: 16.0,right: 16),
                child: GradientIconButton(
                  label: 'Create an account',
                  icon: Icons.person_outline,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SinupScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.greyLight,
                        fontSize: AppFontSizes.heading2,
                        fontFamily: 'Urbanist',
                        fontWeight: AppFontWeights.bottomText,
                      ),
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AuthLoginScreen()),
                        );
                      },
                      child: const AuthButtonLabel(text: 'Login'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
