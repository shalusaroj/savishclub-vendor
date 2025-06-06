import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savishclub_vendor/view/screens/account_screen/delete.dart';

import '../../../widgets/backbutton.dart';

class AccountDeleteScreen extends StatefulWidget {
  final String reason;

  const AccountDeleteScreen({Key? key,required this.reason}) : super(key: key);

  @override
  State<AccountDeleteScreen> createState() => _AccountDeleteScreenState();
}

class _AccountDeleteScreenState extends State<AccountDeleteScreen> {
  final TextEditingController reasonController = TextEditingController();

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            Row(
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
            const SizedBox(height: 30),
            SizedBox(height: 8,),
             Text(
              widget.reason,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE6E6E6),
              ),
            ),
            SizedBox(height: 16,),

             Text(
              "input".tr,
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFFE6E6E6),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 35),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2C2C2E), // charcoal
                    Color(0xFF1C1C1E), // charcoalDark
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: TextField(
                controller: reasonController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white), // Input text color
                decoration: InputDecoration(
                  hintText: "reasons".tr,
                  hintStyle: const TextStyle(color: Colors.white60), // Hint color
                  helperStyle: const TextStyle(fontSize: 10, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide.none, // Remove the default border
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Colors.white24),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ),


            const SizedBox(height: 40),

            Center(
              child: Container(
                width: 270,
                height: 50,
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
                child: ElevatedButton(
                  onPressed: () {
                    // Perform login logic here
                    bool isLoginSuccessful = true; // Example logic

                    if (isLoginSuccessful) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AccountDeletedScreen()),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Login failed. Please try again."),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(80),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'accoundelete'.tr,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black, // Use black or adjust based on visibility
                    ),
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
