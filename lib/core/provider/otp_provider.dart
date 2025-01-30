import 'dart:async';
import 'package:flutter/material.dart';

import '../services/otp_service.dart';

class OtpProvider with ChangeNotifier {
  List<TextEditingController> otpControllers =
  List.generate(6, (index) => TextEditingController());
  List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

  bool _isProcessing = false;
  int _timerCountdown = 30;
  Timer? _timer;

  bool get isProcessing => _isProcessing;
  int get timerCountdown => _timerCountdown;

  final OtpService _otpService = OtpService(); // Service instance

  // Starts or resets the OTP timer
  void startTimer() {
    _timer?.cancel();
    _timerCountdown = 30;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerCountdown > 0) {
        _timerCountdown--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  // Cancels the timer when the provider is disposed
  void disposeTimer() {
    _timer?.cancel();
  }

  // Verifies the OTP entered by the user
  Future<String> verifyOtp(String email, String otp) async {
    _isProcessing = true;
    notifyListeners();

    final result = await _otpService.verifyOtp(email, otp);
    _isProcessing = false;
    notifyListeners();

    return result['message'] ?? 'Error verifying OTP';
  }

  // Clears OTP input fields
  void clearOtpFields() {
    for (var controller in otpControllers) {
      controller.clear();
    }
    for (var node in focusNodes) {
      node.requestFocus();
    }
  }
}
