import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ForgotPasswordProvider with ChangeNotifier {
  String? _email;
  String? _errorMessage;
  bool _isLoading = false;

  String? get email => _email;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  // Function to handle Forgot Password (send OTP)
  Future<void> sendOtp(String email) async {
    _email = email;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final url = Uri.parse('https://www.savieshclub.com/restapi/forgot_password.php');
    final body = json.encode({
      "email": email,
    });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        if (responseBody['message'] == 'OTP sent to your email') {
          // Handle successful OTP sent response
          _errorMessage = null;
        } else {
          // Handle error response (e.g., email not registered)
          _errorMessage = 'Email not registered';
        }
      } else {
        _errorMessage = 'Server error: ${response.statusCode}';
      }
    } catch (error) {
      _errorMessage = 'An error occurred: $error';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Reset the error message when the user starts typing a new email
  void resetErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }
}
