import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/custombutton.dart';
import '../view/screens/auth_screen/resetpassword_screen.dart';
import '../view/screens/helper/hasInternetConnection.dart';
import 'NoInternetScreen.dart';
import 'ResendOtpTimer.dart';
import 'otptextfield.dart';

class OtpFormCard extends StatefulWidget {
  final String email;
  const OtpFormCard({super.key, required this.email});

  @override
  State<OtpFormCard> createState() => _OtpFormCardState();
}

class _OtpFormCardState extends State<OtpFormCard> {
  final GlobalKey<OtpTextFieldRowState> otpKey = GlobalKey<OtpTextFieldRowState>();
  bool _isVerifying = false;
  bool _canVerify = true;

  Future<bool> _verifyOtp(String otp) async {
    if (otp.isEmpty) {
      _showGradientErrorDialog(context, "OTP is required");
      return false;
    }

    // 🔌 Internet Check
    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);     // Close NoInternetScreen
              _verifyOtp(otp);            // Retry OTP verification
            },
          ),
        ),
      );
      return false;
    }

    final String apiUrl = "https://www.savieshclub.com/restapi/vendor/verifyotp.php";
    final requestBody = {
      "email": widget.email.trim().toLowerCase(),
      "otp": otp,
    };

    try {
      print("Sending OTP verification request to $apiUrl");
      print("Request Body: ${json.encode(requestBody)}");

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        return true;
      } else {
        _showGradientErrorDialog(context, responseData['message'] ?? 'Verification failed');
        return false;
      }
    } catch (e) {
      print("Error during OTP verification: $e");
      _showGradientErrorDialog(context, 'Something went wrong. Please try again.');
      return false;
    }
  }

  void _showGradientErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
            ),
            padding:  EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Urbanist',
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.charcoalDark,
                    backgroundColor: AppColors.yellowHead,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onOtpChanged() {
    if (!_canVerify) {
      setState(() {
        _canVerify = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50.0, left: 16, right: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        decoration: BoxDecoration(
          color: AppColors.charcoalDark,
          border: Border.all(color: AppColors.yellowHead, width: 0.5),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'OTP verification',
              style: TextStyle(
                fontSize: AppFontSizes.subheading,
                fontWeight: AppFontWeights.heading1,
                fontFamily: 'Urbanist',
                color: AppColors.greyGradientStart,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Please check your registered email for the verification code",
              style: TextStyle(
                fontSize: AppFontSizes.heading2,
                fontWeight: AppFontWeights.bottomText,
                fontFamily: 'Urbanist',
                color: AppColors.greyLight,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Enter 4 digit Passcode',
              style: TextStyle(
                color: const Color(0xFF999999),
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            OtpTextFieldRow(
              key: otpKey,
              onChanged: _onOtpChanged,
            ),
            const SizedBox(height: 16),
            ResendOtpTimer(email: widget.email, isVerifying: _isVerifying),
            const SizedBox(height: 110),
            GradientButton(
              text: 'Verify',
              onTap: (_isVerifying || !_canVerify)
                  ? null
                  : () async {
                setState(() => _isVerifying = true);
                final otp = otpKey.currentState?.getOtp() ?? '';
                final verified = await _verifyOtp(otp);

                if (verified && mounted) {
                  _showDialog(
                    context,
                    title: 'OTP Verified!',
                    content: 'OTP verified successfully. You can now reset your password.',
                    onOkay: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ConfirmPasswordScreen(
                            email: widget.email,
                            otp: otp,
                          ),
                        ),
                      );
                    },
                  );
                } else {
                  setState(() {
                    _isVerifying = false;
                    _canVerify = false;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent tap outside to dismiss
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 265,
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
                      Navigator.of(context).pop();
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
          ),
        );
      },
    );
  }
}
