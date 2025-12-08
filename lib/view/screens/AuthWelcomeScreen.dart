import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';

import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/AuthButtonLabel.dart';
import '../../widgets/CreateAccountButton.dart';
import '../../widgets/coloors.dart';
import 'auth_screen/sinup_screen.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with WidgetsBindingObserver {
  bool _dialogShown = false;
  bool _isRequesting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // You may enable this if you want to ask permission on the first visit.
    // requestPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  //  FIXED: No more repeated requests on resume
  // ---------------------------------------------------------------------------
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      recheckPermissionsAfterSettings();
    }
  }

  // ---------------------------------------------------------------------------
  // FIXED: Safe single permission request (no multiple dialogs)
  // ---------------------------------------------------------------------------
  Future<void> requestPermissions() async {
    if (_isRequesting) return; // prevents multiple calls at once
    _isRequesting = true;

    final prefs = await SharedPreferences.getInstance();
    final hasAsked = prefs.getBool('hasAskedPermissions') ?? false;

    // First-time request only
    if (hasAsked) {
      _isRequesting = false;
      return;
    }

    final statuses = await [
      Permission.location,
      Permission.storage,
      Permission.notification,
      Permission.contacts,
    ].request();

    await prefs.setBool('hasAskedPermissions', true);

    if (statuses.values.any((s) => s.isDenied)) {
      showPermissionDeniedDialog();
    }

    _isRequesting = false;
  }

  // ---------------------------------------------------------------------------
  // FIXED: DO NOT request permissions again after returning from settings
  // Just check status, close dialog if granted.
  // ---------------------------------------------------------------------------
  Future<void> recheckPermissionsAfterSettings() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final statuses = {
      Permission.location: await Permission.location.status,
      Permission.storage: await Permission.storage.status,
      Permission.notification: await Permission.notification.status,
      Permission.contacts: await Permission.contacts.status,
    };

    final allGranted = statuses.values.every((s) => s.isGranted);

    if (allGranted && _dialogShown && Navigator.canPop(context)) {
      Navigator.pop(context);
      _dialogShown = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Permission Denied Dialog
  // ---------------------------------------------------------------------------
  void showPermissionDeniedDialog() {
    if (_dialogShown) return;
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

  // ---------------------------------------------------------------------------
  // UI (unchanged)
  // ---------------------------------------------------------------------------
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

        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 50),

                        const Text(
                          'Welcome',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: AppFontSizes.heading1,
                            fontFamily: 'Urbanist',
                            fontWeight: AppFontWeights.heading1,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Your all-in-one destination for dining, fitness\nrelaxation, and premium shopping.\nthis is a masterpiece!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.greyLight,
                            fontSize: AppFontSizes.heading2,
                            fontFamily: 'Urbanist',
                            fontWeight: AppFontWeights.buttonBold,
                          ),
                        ),

                        const SizedBox(height: 30),

                        Image.asset(
                          'assets/images/welcome.png',
                          fit: BoxFit.cover,
                          width: MediaQuery.of(context).size.width * 0.8,
                        ),

                        const SizedBox(height: 20),

                        /// --- THIS SPACER PUSHES BUTTONS TO THE BOTTOM ---
                        Spacer(),

                        // CREATE ACCOUNT button at bottom
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: GradientIconButton(
                            label: 'Create an account',
                            icon: Icons.person_outline,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SinupScreen(),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 14),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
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
                                  MaterialPageRoute(
                                    builder: (context) => const AuthLoginScreen(),
                                  ),
                                );
                              },
                              child: const AuthButtonLabel(text: 'Login'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

}
