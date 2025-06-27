import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../view/screens/crossbranding_home.dart';
import 'coloors.dart';

class BottomPopContent extends StatefulWidget {
  final int approvalId;
  const BottomPopContent({super.key,
    required this.approvalId,
  });

  @override
  State<BottomPopContent> createState() => _BottomPopContentState();
}

class _BottomPopContentState extends State<BottomPopContent> {
  int _pressedButtonIndex = 0;

  final TextEditingController _minPurchaseController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage; // For red error message

  @override
  void dispose() {
    _minPurchaseController.dispose();
    super.dispose();
  }


  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      setState(() {
        _isLoading = false;
      });
      return;
    }

    String distributionStrategy = '';
    String minimumPurchaseValue = '';

    if (_pressedButtonIndex == 0) {
      setState(() {
        _errorMessage = "Please select a distribution strategy.";
      });
      return;
    } else if (_pressedButtonIndex == 1) {
      distributionStrategy = 'manual';
      minimumPurchaseValue = '';
    } else if (_pressedButtonIndex == 2) {
      distributionStrategy = ''; // For cURL
      minimumPurchaseValue = _minPurchaseController.text.trim();

      if (minimumPurchaseValue.isEmpty) {
        setState(() {
          _errorMessage = "Please enter minimum purchase value.";
        });
        return;
      }

      final value = double.tryParse(minimumPurchaseValue);
      if (value == null) {
        setState(() {
          _errorMessage = "Please enter a valid number for minimum purchase value.";
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final Map<String, String> body = {
        'approval_id': widget.approvalId.toString(),
        'approved_by_vendor_id': vendorId,
        'distribution_strategy': distributionStrategy,
        'minimum_purchase_value': minimumPurchaseValue,
      };

      print('Sending POST request with body: $body');

      final response = await http.post(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/accept_invite.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);

        if (responseBody['status'] == 'success') {
          if (mounted) {
            _showDialog(
              context,
              title: "Success",
              content: "Invitation accepted successfully.",
              onOkay: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => CrossBrandingHome()),
                );
              },
            );
          }
        } else {
          _showSnackBar("Error: ${responseBody['message'] ?? 'Unknown error occurred.'}");
        }
      } else {
        _showSnackBar("Failed to approve coupon. Please try again.");
      }
    } catch (e) {
      _showSnackBar("Error occurred: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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


  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.50, -1.64),
          end: const Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: const Border(
          top: BorderSide(
            width: 1.5,
            color: Color(0xFFD4AD55),
          ),
        ),
      ),
      child: SingleChildScrollView(
        // This lets content scroll if keyboard covers it
        physics: const BouncingScrollPhysics(),
        child: Padding(
          // Add padding at bottom equal to keyboard height
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 30),
              const Text(
                'Distribution Strategy',
                style: TextStyle(
                  color: Color(0xFFFEEB89),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              _buildStyledButton("Manual", 1),
              const SizedBox(height: 16),
              _buildStyledButton("Minimum purchase value", 2),

              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],

              if (_pressedButtonIndex == 2) ...[
                const SizedBox(height: 20),
                TextField(
                  controller: _minPurchaseController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter minimum purchase value',
                    hintStyle: const TextStyle(
                      color: Color(0xFFD4AD55),
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w400,
                    ),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFD4AD55),
                        width: 2,
                      ),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFFFC107),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  cursorColor: const Color(0xFFD4AD55),
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() {
                        _errorMessage = null;
                      });
                    }
                  },
                ),
              ],

              const SizedBox(height: 24),
              Container(
                height: 112,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 18),
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(0.50, -1.64),
                    end: const Alignment(0.50, 1.00),
                    colors: [
                      AppColors.charcoal,
                      AppColors.charcoalDark,
                    ],
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x3F000000),
                      blurRadius: 4,
                      offset: Offset(0, -2),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Center(
                  child: InkWell(
                    onTap: _isLoading ? null : _submit,
                    child: Container(
                      width: 344,
                      height: 49,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFFB27B2B),
                            Color(0xFFFFEC8A),
                            Color(0xFFB37C2C),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(80),
                      ),
                      alignment: Alignment.center,
                      child: _isLoading
                          ? const CircularProgressIndicator(
                        color: Color(0xFF545454),
                      )
                          : const Text(
                        "Submit",
                        style: TextStyle(
                          color: Color(0xFF545454),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildStyledButton(String text, int index) {
    bool isPressed = _pressedButtonIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _pressedButtonIndex = index;
          _errorMessage = null; // Clear error when selecting any option
        });
      },
      child: Container(
        height: 55,
        width: double.infinity,
        decoration: ShapeDecoration(
          gradient: isPressed
              ? const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          )
              : LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              AppColors.charcoalDark,
            ],
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 0.5,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: isPressed ? Colors.grey : const Color(0xFF6A6969), // light-grey
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
