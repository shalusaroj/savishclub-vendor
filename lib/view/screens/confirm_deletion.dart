import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_delete.dart';
import '../../../widgets/backbutton.dart';

class ConfirmDeletionScreen extends StatefulWidget {
  final String reason;

  const ConfirmDeletionScreen({Key? key, required this.reason}) : super(key: key);

  @override
  State<ConfirmDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<ConfirmDeletionScreen> {
  String? selectedReason;
  final TextEditingController otherReasonController = TextEditingController();

  void navigateToAccountDelete(String reason) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AlrtDeletionScreen(reason: reason),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: const [
                  BackButtonWidget(),
                  SizedBox(width: 40),
                  Text(
                    'Account Deletion',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 45),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF2C2C2E),
                      Color(0xFF1C1C1E),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ListView(
                    children: [
                      const SizedBox(height: 30),
                      const Text(
                        'Permanently delete account',
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "We're sorry to see you go. Before you delete your account, please let us know why you're leaving.",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Before you delete',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Delete your information box
                      Container(
                        width: 343,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: ShapeDecoration(
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(width: 1, color: Color(0x5BD4AD55)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 15),
                            const Text(
                              'Delete your information',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
                              style: TextStyle(
                                color: Color(0xFFD2D2D2),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: () {
                                // TODO: Add your download logic here
                              },
                              child: Container(
                                height: 40,
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(width: 1, color: Color(0xFFFEEB89)),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Download info',
                                  style: TextStyle(
                                    color: Color(0xFFFEEB89),
                                    fontSize: 13,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Transfer info box
                      Container(
                        width: 343,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: ShapeDecoration(
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(width: 1, color: Color(0x5BD4AD55)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 15),
                            const Text(
                              'Transfer a copy of your information',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
                              style: TextStyle(
                                color: Color(0xFFD2D2D2),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: () {
                                // TODO: Add your transfer logic here
                              },
                              child: Container(
                                height: 40,
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(width: 1, color: Color(0xFFFEEB89)),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Transfer info',
                                  style: TextStyle(
                                    color: Color(0xFFFEEB89),
                                    fontSize: 13,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 55),

                      // Continue Button with GestureDetector
                      GestureDetector(
                        onTap: () {
                          navigateToAccountDelete(widget.reason);
                        },
                        child: Container(
                          width: double.infinity,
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
                            borderRadius: BorderRadius.circular(30),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              color: Color(0xFF303030),
                              fontSize: 16,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
