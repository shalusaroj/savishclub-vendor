import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'coloors.dart';

class ResendOtpTimer extends StatefulWidget {
  final String email;
  final bool isVerifying;

  const ResendOtpTimer({
    super.key,
    required this.email,
    required this.isVerifying,
  });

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
    final email = widget.email.trim();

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

      if (mounted) {
        Navigator.of(context).pop(); // Close loader
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['message'] == 'OTP sent to your email') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('saved_email', email);

          if (mounted) {
            _showDialog(
              context,
              title: 'Success',
              content: data['message'],
              onOkay: _restartTimer, // No extra pop here
            );
          }
        } else {
          if (mounted) {
            _showDialog(
              context,
              title: 'Error',
              content: data['message'],
            );
          }
        }
      } else {
        if (mounted) {
          _showDialog(
            context,
            title: 'Error',
            content: 'Failed to send OTP. Please try again.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loader
        _showDialog(
          context,
          title: 'Error',
          content: 'An error occurred: $e',
        );
      }
    }
  }

  void _restartTimer() {
    setState(() {
      _secondsRemaining = 60;
      _isButtonEnabled = false;
    });
    _startTimer();
  }

  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 265,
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
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 60,
                  color: Color(0xFFFEEB89),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Closes dialog
                    if (onOkay != null) onOkay();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: const Color(0xFFFEEB89),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontWeight: FontWeight.bold),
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
    final bool canResend = _isButtonEnabled && !widget.isVerifying;

    return Center(
      child: TextButton(
        onPressed: canResend ? _resendOtp : null,
        child: Text(
          _isButtonEnabled ? "Resend OTP" : "Resend in $_secondsRemaining s",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Urbanist',
            color: canResend ? AppColors.yellowHead : const Color(0xFF999999),
          ),
        ),
      ),
    );
  }
}
