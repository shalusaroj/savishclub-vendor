import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../viewmodel/AuthWelcomeViewModel.dart';
import '../widgets/welcomewidget.dart';

class AuthWelcomeScreen extends StatefulWidget {
  const AuthWelcomeScreen({Key? key}) : super(key: key);

  @override
  _AuthWelcomeScreenState createState() => _AuthWelcomeScreenState();
}

class _AuthWelcomeScreenState extends State<AuthWelcomeScreen> {
  @override
  void initState() {
    super.initState();
    requestPermissions(); // Request permissions as soon as the screen loads
  }

  Future<void> requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.storage,
      Permission.notification,
      Permission.contacts,
    ].request();

    statuses.forEach((permission, status) {
      print("$permission: $status"); // Log status for debugging
    });

    // Optional: Show a dialog if any permission is denied
    if (statuses.values.any((status) => status.isDenied)) {
      showPermissionDeniedDialog();
    }
  }

  void showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Permissions Required"),
        content: Text("Some permissions are denied. Please allow them in settings."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
          TextButton(
            onPressed: () => openAppSettings(), // Open device settings
            child: Text("Open Settings"),
          ),
        ],
      ),
    );
  }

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
                    // Background Image
                    Container(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.height,
                      child: Image.asset(
                        "assets/images/auth_wel.png",
                        fit: BoxFit.cover,
                      ),
                    ),

                    // Back Button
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

                    // Content Container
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

                              // Google Login Button
                              buildGoogleLoginButton(),

                              const SizedBox(height: 20),

                              // Create Account Button
                              buildCreateAccountButton(context),

                              SizedBox(height: 12),
                              buildAlreadyHaveAccountText(context),

                              const SizedBox(height: 20),

                              // Button to Manually Request Permissions
                              ElevatedButton(
                                onPressed: requestPermissions,
                                child: Text("Allow Permissions"),
                              ),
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
