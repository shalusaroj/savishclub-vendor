import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/custombutton.dart';
import '../view/screens/auth_screen/resetpassword_screen.dart';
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

  Future<bool> _verifyOtp(String otp) async {
    if (otp.isEmpty) {
      _showSnackBar("OTP is required");
      return false;
    }

    final String apiUrl = "https://www.savieshclub.com/restapi/vendor/verifyotp.php";
    final requestBody = {
      "email": widget.email.trim().toLowerCase(),
      "otp": otp,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        return true;
      } else {
        _showSnackBar(responseData['message'] ?? 'Verification failed');
        return false;
      }
    } catch (e) {
      _showSnackBar('Something went wrong. Please try again.');
      return false;
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _onOtpChanged() {
    if (_isVerifying) {
      setState(() {
        _isVerifying = false;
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
              "Please check your email to see the verification code",
              style: TextStyle(
                fontSize: AppFontSizes.heading2,
                fontWeight: AppFontWeights.bottomText,
                fontFamily: 'Urbanist',
                color: AppColors.greyLight,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'OTP code',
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
            ResendOtpTimer(email: widget.email),
            const SizedBox(height: 110),

            GradientButton(
              text: 'Verify',
              onTap: _isVerifying
                  ? null
                  : () async {
                setState(() => _isVerifying = true);
                final otp = otpKey.currentState?.getOtp() ?? '';
                final verified = await _verifyOtp(otp);
                if (verified && mounted) {
                  _showSuccessDialog(otp);
                } else {
                  setState(() => _isVerifying = false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(String otp) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFFEEB89), width: 0.5),
          ),
          backgroundColor: const Color(0xFF101010),
          child: Container(
            width: 265,
            height: 350,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 0,
                  child: Container(
                    width: 63,
                    height: 63,
                    decoration: const ShapeDecoration(
                      shape: OvalBorder(),
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  child: Icon(
                    Icons.check,
                    size: 34,
                    color: Colors.black.withOpacity(0.7),
                  ),
                ),
                Positioned.fill(
                  top: 80,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        "Success",
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Urbanist',
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "OTP verified successfully!\nYou can now change your password.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFD9D9D9),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Urbanist',
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: 150,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFEEB89),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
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
                          child: const Text(
                            "Continue",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Urbanist',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
