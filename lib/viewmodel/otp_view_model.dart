import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OtpViewModel extends ChangeNotifier {
  final String email;
  bool isProcessing = false;
  int _timerCountdown = 30;
  Timer? _timer;

  int get timerCountdown => _timerCountdown;

  OtpViewModel({required this.email});

  void startTimer() {
    _timerCountdown = 30;
    notifyListeners();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerCountdown > 0) {
        _timerCountdown--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  Future<String> verifyOtp(String otp) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/verify_otp.php');
    final body = json.encode({"email": email, "otp": otp});

    isProcessing = true;
    notifyListeners();

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      isProcessing = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        return responseBody['message'] ?? 'Error';
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (error) {
      isProcessing = false;
      notifyListeners();
      return 'An error occurred: $error';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
