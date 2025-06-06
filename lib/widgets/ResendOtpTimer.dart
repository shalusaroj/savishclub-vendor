import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'coloors.dart';

class ResendOtpTimer extends StatefulWidget {
  final String email; // ✅ Use String instead of TextEditingController

  const ResendOtpTimer({super.key, required this.email});

  @override
  State<ResendOtpTimer> createState() => _ResendOtpTimerState();
}

class _ResendOtpTimerState extends State<ResendOtpTimer> {
  int _secondsRemaining = 60;
  late Timer _timer;
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    print('ResendOtpTimer initialized with email: ${widget.email}'); // ✅ Log email
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        setState(() {
          _isButtonEnabled = true;
          _timer.cancel();
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _resendOtp() async {
    final email = widget.email.trim(); // ✅ Use the passed email

    print('🔁 Resending OTP to: $email');

    const url = 'https://www.savieshclub.com/restapi/vendor/forgotpassword.php';

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      Navigator.of(context).pop(); // Close loading indicator

      print('📨 OTP API Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['message'] == 'OTP sent to your email') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('saved_email', email);

          _showThemedDialog(
            icon: Icons.check_circle,
            iconColor: Colors.green,
            title: 'Success',
            message: data['message'],
            buttonText: 'Proceed',
            onPressed: () {
              Navigator.of(context).pop();
              _restartTimer();
            },
          );
        } else {
          _showThemedDialog(
            icon: Icons.error_outline,
            iconColor: Colors.red,
            title: 'Error',
            message: data['message'],
            buttonText: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          );
        }
      } else {
        _showThemedDialog(
          icon: Icons.error_outline,
          iconColor: Colors.red,
          title: 'Error',
          message: 'Failed to send OTP. Please try again.',
          buttonText: 'OK',
          onPressed: () => Navigator.of(context).pop(),
        );
      }
    } catch (e) {
      Navigator.of(context).pop();
      _showThemedDialog(
        icon: Icons.error_outline,
        iconColor: Colors.red,
        title: 'Error',
        message: 'An error occurred: $e',
        buttonText: 'OK',
        onPressed: () => Navigator.of(context).pop(),
      );
    }
  }

  void _restartTimer() {
    setState(() {
      _secondsRemaining = 60;
      _isButtonEnabled = false;
    });
    _startTimer();
  }

  void _showThemedDialog({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: ShapeDecoration(
            color: const Color(0xFF101010),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 0.5, color: Color(0xFFFEEB89)),
              borderRadius: BorderRadius.circular(22),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, 4),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 80, color: iconColor),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFEEB89),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEEB89),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Text(buttonText, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: _isButtonEnabled ? _resendOtp : null,
        child: Text(
          _isButtonEnabled ? "Resend OTP" : "Resend in $_secondsRemaining s",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Urbanist',
            color: _isButtonEnabled
                ? AppColors.yellowHead
                : const Color(0xFF999999),
          ),
        ),
      ),
    );
  }
}
