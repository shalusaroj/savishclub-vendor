import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_delete.dart';
import '../../../widgets/backbutton.dart';
import '../confirm_deletion.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({Key? key}) : super(key: key);

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  String? selectedReason;
  final TextEditingController otherReasonController = TextEditingController();

  void navigateToAccountDelete(String reason) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmDeletionScreen(reason: reason),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reasons = [
      "I no longer run a business",
      'I’m switching to another platform',
      "I had technical issues using the app",
      "I'm not getting enough orders",
      "Customer support was unhelpful",
      'App interface is confusing',
      "Other",
    ];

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
                        'Deleting your account',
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
                      const SizedBox(height: 45),
                      Container(
                        width: 343,
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 12),
                        decoration: ShapeDecoration(
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                              width: 1,
                              color: Color(0x5BD4AD55),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: reasons.length,
                          separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final reason = reasons[index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedReason = reason;
                                    });
                                  },
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          reason,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedReason = reason;
                                          });
                                        },
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: selectedReason == reason
                                                ? const LinearGradient(
                                              colors: [
                                                Color(0xFFB27B2B),
                                                Color(0xFFFFEC8A),
                                                Color(0xFFB37C2C),
                                              ],
                                            )
                                                : null,
                                            border: Border.all(
                                              color: selectedReason == reason
                                                  ? Colors.transparent
                                                  : Colors.white54,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: selectedReason == reason
                                              ? Center(
                                            child: Container(
                                              width: 10,
                                              height: 10,
                                              decoration:
                                              const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Color(0xFFFFEC8A),
                                              ),
                                            ),
                                          )
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Show TextField immediately after "Other"
                                if (reason == "Other" && selectedReason == "Other")
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: TextField(
                                      controller: otherReasonController,
                                      style: const TextStyle(color: Colors.white, fontSize: 14),
                                      maxLines: 1,
                                      decoration: const InputDecoration(
                                        hintText: 'Type here...',
                                        hintStyle: TextStyle(
                                          color: Color(0xFFB27B2B),
                                          fontSize: 14,
                                          fontFamily: 'Urbanist',
                                        ),
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(vertical: 4),
                                        enabledBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(color: Color(0xFFB27B2B), width: 0.7),
                                        ),
                                        focusedBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(color: Color(0xFFB27B2B), width: 0.7),
                                        ),
                                      ),
                                    ),
                                  ),

                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 55),
                      if (selectedReason != null)
                        GestureDetector(
                          onTap: () {
                            final reasonToSend = selectedReason == "Other"
                                ? otherReasonController.text.trim()
                                : selectedReason!;
                            if (reasonToSend.isNotEmpty) {
                              navigateToAccountDelete(reasonToSend);
                            }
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
                                fontFamily: 'Urbanist',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        )
                      else
                        Opacity(
                          opacity: 0.5,
                          child: Container(
                            width: double.infinity,
                            height: 49,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade800,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Continue',
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white54,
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
