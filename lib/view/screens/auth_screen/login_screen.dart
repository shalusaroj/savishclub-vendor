import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../viewmodel/Auth_view_model.dart';
import '../../../widgets/NoInternetScreen.dart';
import '../../../widgets/coloors.dart';
import '../../../widgets/header_container.dart';
import '../../../widgets/login_form_card.dart';
import '../dashbord.dart';
import '../helper/hasInternetConnection.dart';

class AuthLoginScreen extends StatefulWidget {
  const AuthLoginScreen({super.key});

  @override
  State<AuthLoginScreen> createState() => _AuthLoginScreenState();
}

class _AuthLoginScreenState extends State<AuthLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().loadCredentials();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _callLoginAPI(String email, String password) async {
    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context); // Close the no internet screen
              _callLoginAPI(email, password); // Retry login
            },
          ),
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: AppColors.yellowHead),
        ),
      );

      String? fcmToken = await FirebaseMessaging.instance.getToken();

      final response = await http.post(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'device_id': fcmToken,
        }),
      );

      Navigator.of(context).pop(); // Close loading spinner

      final String responseBody = response.body;
      print('Response body: $responseBody');

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);

        if (data['status'] == 'error') {
          _showGradientErrorDialog(context, data['message']);
        } else if (data['message'] == 'Login successful') {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('email', email);
          prefs.setString('password', password);
          prefs.setString('vendor_id', data['vendor_id'].toString());
          prefs.setString('fcm_token', fcmToken ?? '');

          _showLoginSuccessDialog();
        } else {
          print('Unexpected success response: $data');
        }
      } else {
        print('Login failed: ${response.statusCode}');
        _showGradientErrorDialog(context, 'Login failed. Please try again later');
      }
    } catch (e) {
      print('Login error: $e');
      _showGradientErrorDialog(
          context, 'Something went wrong. Please check your connection and try again');
    }
  }


  void _showLoginSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => WillPopScope(
        onWillPop: () async => false, // ⛔ disables back button
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 265,
            height: 226,
            padding: const EdgeInsets.all(20),
            decoration: ShapeDecoration(
              color: const Color(0xFF101010),
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 0.5,
                  color: Color(0xFFFEEB89),
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x3F000000),
                  blurRadius: 4,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.check_circle, size: 60, color: Color(0xFFFEEB89)),
                const Text(
                  'Login Successful !',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => DashBoardScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEEB89),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showGradientErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Urbanist',
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.yellowHead,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: Size(100, 40),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      color: AppColors.charcoalDark,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Urbanist',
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


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF101010), // Dark background matching Group3602
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22), // Optional: Set border radius if you want rounded corners
                side: BorderSide(
                  color: const Color(0xFFFEEB89), // Golden border color
                  width: 2.0, // Border width
                ),
              ),
              title: Text(
                "AlertDialog".tr,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                "AlertDialog1".tr,
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    SystemNavigator.pop();
                  },
                  child: Text(
                    "AlertDialog3".tr,
                    style: TextStyle(
                      color: const Color(0xFFFEEB89), // Golden color for consistency
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    "AlertDialog2".tr,
                    style: TextStyle(
                      color: const Color(0xFFFEEB89), // Golden color for consistency
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );


        return false;
      },
      child: Scaffold(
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
                                  LoginHeaderContainer(title: 'Login'),
                                  LoginFormFields(
                                    emailController: emailController,
                                    passwordController: passwordController,
                                    onLogin: _callLoginAPI,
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
          ],
        ),
      ),
    );
  }
}
