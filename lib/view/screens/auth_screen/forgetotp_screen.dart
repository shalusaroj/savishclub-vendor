import 'dart:convert'; // Import for JSON encoding/decoding
import 'dart:async'; // Add this import for Timer
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/auth_screen/resetpassword_screen.dart'; // Import the http package


class ForgotOtpScreen extends StatefulWidget {

  final String email; // Add the email field


  const ForgotOtpScreen({
    Key? key,required this.email
  }) : super(key: key);

  @override
  State<ForgotOtpScreen> createState() => _ForgotOtpScreenState();
}

class _ForgotOtpScreenState extends State<ForgotOtpScreen> {
  List<TextEditingController> otpControllers =
  List.generate(6, (index) => TextEditingController());
  List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());
  bool isProcessing = false;
  int _timerCountdown = 30; // Timer duration in seconds
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() {
      _timerCountdown = 30; // Reset the timer to 30 seconds
    });

    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerCountdown > 0) {
        setState(() {
          _timerCountdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _handleBackspace(int index) {
    if (otpControllers[index].text.isEmpty && focusNodes[index].hasFocus) {
      if (index > 0) {
        FocusScope.of(context).previousFocus();
        otpControllers[index - 1].clear(); // Clear the previous field
      }
    }
  }

  Future<void> _verifyOtp(String otp) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/verify_otp.php');
    final body = json.encode({
      "email": widget.email, // Use the email that the OTP was sent to
      "otp": otp,
    });

    setState(() {
      isProcessing = true; // Show loading while waiting for response
    });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      setState(() {
        isProcessing = false; // Hide loading indicator
      });

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        print('Response Body: $responseBody'); // Print response to console

        // Check if the message is "Successfully Registered"
        if (responseBody['message'] == 'Successfully Registered.') {
          // Show success dialog
          _showSuccessDialog(responseBody['message']);
        } else {
          // Show error dialog for invalid OTP
          _showErrorDialog('Invalid OTP');
        }
      } else {
        print('Error: ${response.statusCode}');
        _showErrorDialog('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
      _showErrorDialog('An error occurred: $error');
    }
  }

  void _showSuccessDialog(String message) {
    // Show dialog with the success message
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing the dialog
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Success"),
          content: Text(
            message,
            style: const TextStyle(color: Colors.green),
          ),
          actions: [
            TextButton(
              onPressed: () {},
              child: const Text("OK"),
            ),
          ],
        );
      },
    );

    // Wait for 2 seconds before navigating
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close the dialog
      Get.offAll(() => const ConfirmPasswordScreen()); // Navigate to the dashboard
    });
  }

  void _showErrorDialog(String message) {
    // Show error dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Error"),
          content: Text(
            message,
            style: const TextStyle(color: Colors.red),
          ),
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
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        bool? shouldExit = await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Exit"),
              content: const Text("Do you want to exit?"),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false); // User pressed No
                  },
                  child: const Text("No"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(true); // User pressed Yes
                  },
                  child: const Text("Yes"),
                ),
              ],
            );
          },
        );

        return shouldExit ?? false; // Prevent the default back button action
      },
      child: RawKeyboardListener(
        focusNode: FocusNode(), // Create an unfocused node to capture key events
        onKey: (RawKeyEvent event) {
          if (event is RawKeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace) {
            for (int i = 5; i >= 0; i--) {
              _handleBackspace(i);
            }
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF7871B),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 80),
              Text(
                'verify'.tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 240),
              Text(
                'verify1'.tr,
                style: TextStyle(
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
                  children: [
                    for (int i = 0; i < 6; i++)
                      Container(
                        width: 50.0,
                        height: 50.0,
                        margin: const EdgeInsets.symmetric(horizontal: 8.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.orange, // Box border color
                            width: 2,
                          ),
                        ),
                        child: TextField(
                          controller: otpControllers[i],
                          focusNode: focusNodes[i],
                          maxLength: 1, // Limit to 1 character
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 18.0, color: Colors.black),
                          decoration: const InputDecoration(
                            counterText: '', // Hide character counter
                            border: InputBorder.none, // Remove the default underline
                          ),
                          onChanged: (value) {
                            if (value.isNotEmpty && i < 5) {
                              FocusScope.of(context).nextFocus();
                            } else if (value.isEmpty && i > 0) {
                              otpControllers[i - 1].clear(); // Clear the previous field
                              FocusScope.of(context).previousFocus();
                            }

                            if (i == 5 && _isOtpFilled()) {
                              final otp =
                              otpControllers.map((e) => e.text).join();
                              _verifyOtp(otp); // Call the API to verify OTP
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: _timerCountdown > 0
                    ? null
                    : () {
                  _startTimer();
                  // Resend OTP logic here
                },
                child: Text(
                  _timerCountdown > 0
                      ? "verify2 $_timerCountdown seconds".tr
                      : "verify3".tr,
                  style: TextStyle(
                    color: Colors.white,
                    decoration: _timerCountdown > 0
                        ? TextDecoration.none
                        : TextDecoration.underline,
                    decorationColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isOtpFilled() {
    return otpControllers.every((controller) => controller.text.isNotEmpty);
  }

  @override
  void dispose() {
    otpControllers.forEach((controller) => controller.dispose());
    focusNodes.forEach((node) => node.dispose());
    _timer?.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }
}
