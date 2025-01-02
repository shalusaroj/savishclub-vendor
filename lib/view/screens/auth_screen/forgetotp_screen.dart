import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../core/provider/otp_provider.dart';
import 'login_screen.dart';
// Import OtpProvider

class ForgotOtpScreen extends StatefulWidget {
  final String email;

  const ForgotOtpScreen({
    Key? key,
    required this.email,
  }) : super(key: key);

  @override
  State<ForgotOtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<ForgotOtpScreen> {
  @override
  void initState() {
    super.initState();
    // Start the timer when the screen is loaded
    Provider.of<OtpProvider>(context, listen: false).startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OtpProvider>(
      builder: (context, otpProvider, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7871B),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 80),
              Text(
                'verify'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 240),
              Text(
                'verify1'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 25),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (i) {
                    return Container(
                      width: 50.0,
                      height: 50.0,
                      margin: const EdgeInsets.symmetric(horizontal: 8.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange, width: 2),
                      ),
                      child: TextField(
                        controller: otpProvider.otpControllers[i],
                        focusNode: otpProvider.focusNodes[i],
                        maxLength: 1,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18.0, color: Colors.black),
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty && i < 5) {
                            FocusScope.of(context).nextFocus();
                          } else if (value.isEmpty && i > 0) {
                            FocusScope.of(context).previousFocus();
                          }

                          if (i == 5 && _isOtpFilled(otpProvider)) {
                            final otp = otpProvider.otpControllers
                                .map((controller) => controller.text)
                                .join();
                            _verifyOtp(otpProvider, otp);
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: otpProvider.timerCountdown > 0
                    ? null
                    : () {
                  otpProvider.startTimer();
                  // Resend OTP logic here
                },
                child: Text(
                  otpProvider.timerCountdown > 0
                      ? "verify2 ${otpProvider.timerCountdown} seconds".tr
                      : "verify3".tr,
                  style: TextStyle(
                    color: Colors.white,
                    decoration: otpProvider.timerCountdown > 0
                        ? TextDecoration.none
                        : TextDecoration.underline,
                    decorationColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isOtpFilled(OtpProvider otpProvider) {
    return otpProvider.otpControllers.every((controller) => controller.text.isNotEmpty);
  }

  Future<void> _verifyOtp(OtpProvider otpProvider, String otp) async {
    final result = await otpProvider.verifyOtp(widget.email, otp);

    if (result == 'success') {
      _showSuccessDialog();
    } else {
      _showErrorDialog(result);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Success"),
          content: const Text(
            "OTP verified successfully.",
            style: TextStyle(color: Colors.green),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Get.offAll(() => AuthLoginScreen()); // Navigate to login screen
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Error"),
          content: Text(message, style: const TextStyle(color: Colors.red)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the error dialog
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    Provider.of<OtpProvider>(context, listen: false).disposeTimer();
    super.dispose();
  }
}
