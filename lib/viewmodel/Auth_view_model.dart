import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/forgot_password_screen.dart';

class AuthViewModel extends ChangeNotifier {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _rememberMe = false;

  bool get obscurePassword => _obscurePassword;
  bool get rememberMe => _rememberMe;

  set obscurePassword(bool value) {
    _obscurePassword = value;
    notifyListeners();
  }

  set rememberMe(bool value) {
    _rememberMe = value;
    _saveRememberMePreference(value);
    notifyListeners();
  }

  // Method to handle user login
  Future<void> login(BuildContext context) async {
    if (formKey.currentState?.validate() ?? false) {
      // Show loading dialog
      _showLoadingDialog(context);

      String email = emailController.text;
      String password = passwordController.text;

      try {
        // API request
        final response = await http.post(
          Uri.parse('https://www.savieshclub.com/restapi/login.php'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'email': email, 'password': password}),
        );

        Navigator.of(context).pop(); // Close loading dialog

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = json.decode(response.body);

          if (data['message'] == 'Login successful') {
            // Store token in SharedPreferences
            SharedPreferences prefs = await SharedPreferences.getInstance();
            String token = data['token'];
            prefs.setString('token', token);

            // Save credentials if remember me is checked
            if (_rememberMe) {
              _saveCredentials(email, password);
            }

            // Navigate to DashBoardScreen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => DashBoardScreen()),
            );

            // Show success dialog
            _showSuccessDialog(context);
          } else if (data['message'] == 'Wrong Password') {
            _showErrorDialog(context, 'Oops! Your password is incorrect.');
          } else if (data['message'] == 'This Email is Not Registered.') {
            _showErrorDialog(context, 'Oops! User not registered.');
          } else {
            _showErrorSnackbar(context, 'Login failed. Please try again.');
          }
        } else {
          _showErrorSnackbar(context, 'Error occurred. Please try again.');
        }
      } catch (e) {
        Navigator.of(context).pop(); // Close loading dialog
        _showErrorSnackbar(context, 'Failed to login. Please try again.');
      }
    }
  }

  // Helper method to save user credentials
  void _saveCredentials(String email, String password) {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('email', email);
      prefs.setString('password', password);
    });
  }

  // Helper method to save rememberMe preference
  void _saveRememberMePreference(bool value) {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('rememberMe', value);
    });
  }

  // Helper method to load credentials
  Future<void> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool('rememberMe') ?? false;
    if (_rememberMe) {
      emailController.text = prefs.getString('email') ?? '';
      passwordController.text = prefs.getString('password') ?? '';
    }
    notifyListeners();
  }

  // Helper methods for dialogs and snackbars
  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(child: CircularProgressIndicator());
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.of(context).pop(); // Close dialog after 2 seconds
        });
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: EdgeInsets.all(16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green, size: 50),
              SizedBox(height: 12),
              Text(
                'Congratulations!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              SizedBox(height: 8),
              Text(
                'You have successfully logged in.',
                style: TextStyle(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.of(context).pop(); // Close dialog after 2 seconds
        });
        return AlertDialog(
          backgroundColor: Colors.redAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          contentPadding: EdgeInsets.all(16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded, size: 50, color: Colors.white),
              SizedBox(height: 12),
              Text(message, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
