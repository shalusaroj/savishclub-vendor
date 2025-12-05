// import 'package:flutter/material.dart';
// import 'package:savishclub_vendor/core/services/login_services.dart';
//
// class LoginProvider with ChangeNotifier {
//   final LoginService _loginService = LoginService();
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   String _errorMessage = '';
//   String get errorMessage => _errorMessage;
//
//   Future<bool> login(String email, String password) async {
//     _isLoading = true;
//     _errorMessage = '';
//     notifyListeners();
//
//     try {
//       final result = await _loginService.login(email, password);
//
//       if (result['message'] == 'Login successful') {
//         String token = result['token'];
//         await _loginService.saveCredentials(email, password);
//         _isLoading = false;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = result['message'];
//       }
//     } catch (e) {
//       _errorMessage = 'An error occurred. Please try again.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//
//     return false;
//   }
// }
