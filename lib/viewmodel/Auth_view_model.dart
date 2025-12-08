import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../view/screens/dashbord.dart';

class AuthViewModel extends ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool rememberMe = false;

  // ------------------------- LOGIN API ----------------------------
  Future<void> login(BuildContext context) async {
    print("🔐 Login Started");

    // ❗ IMPORTANT:
    // Form validation AuthLoginScreen me hoti hai.
    // ViewModel ko dobara validate nahi karna chahiye.

    _showLoading(context);

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // GET FCM TOKEN
    String? fcm;
    try {
      fcm = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      print("🔥 FCM ERROR => $e");
      fcm = "ABC"; // fallback
    }

    final reqBody = {
      "email": email,
      "password": password,
      "device_id": fcm ?? "ABC",
    };

    print("📤 REQUEST BODY => ${jsonEncode(reqBody)}");

    try {
      final response = await http.post(
        Uri.parse("https://www.savieshclub.com/restapi/vendor/login.php"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(reqBody),
      );

      // Close loading dialog
      Navigator.pop(context);

      print("📥 RESPONSE => ${response.body}");

      final data = json.decode(response.body);

      if (data["status"] == "success") {
        SharedPreferences prefs = await SharedPreferences.getInstance();

        prefs.setString("vendor_id", data["vendor_id"].toString());
        prefs.setString("email", email);
        prefs.setString("password", password);
        prefs.setString("device_id", fcm ?? "ABC");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashBoardScreen()),
        );
      } else {
        _showError(context, data["message"] ?? "Invalid credentials");
      }

    } catch (e) {
      Navigator.pop(context);
      print("❌ LOGIN ERROR => $e");
      _showError(context, "Something went wrong, please try again");
    }
  }

  // ---------------- UI HELPERS ---------------- //
  void _showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>  Center(child: CircularProgressIndicator(color:AppColors.yellowHead)),
    );
  }


  void _showError(BuildContext context, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(msg),
      ),
    );
  }

  Future<void> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    rememberMe = prefs.getBool("rememberMe") ?? false;

    if (rememberMe) {
      emailController.text = prefs.getString("email") ?? "";
      passwordController.text = prefs.getString("password") ?? "";
    }

    notifyListeners();
  }
}
