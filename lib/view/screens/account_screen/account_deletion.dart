import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_delete.dart';
import '../../../widgets/backbutton.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({Key? key}) : super(key: key);

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  void navigateToAccountDelete(String reason) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AccountDeleteScreen(reason: reason),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reasons = [
      "deletelist1".tr,
      "list2".tr,
      "list3".tr,
      "list4".tr,
      "list5".tr,
      "list6".tr,
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 20.0,right: 20),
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
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "list7".tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE6E6E6),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "list8".tr,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE6E6E6),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            const SizedBox(height: 50),

            // Expanded to handle flexible height and scrolling
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF2C2C2E), // charcoal
                      Color(0xFF1C1C1E), // charcoalDark
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ListView.separated(
                    itemCount: reasons.length,
                    separatorBuilder: (context, index) => Column(
                      children: const [
                        SizedBox(height: 10),
                        Divider(thickness: 0.9, color: Colors.white24),
                        SizedBox(height: 10),
                      ],
                    ),
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () => navigateToAccountDelete(reasons[index]),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              reasons[index],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.white, // Changed for contrast
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_outlined,
                              size: 22,
                              color: Colors.white, // Changed for contrast
                            ),
                          ],
                        ),
                      );
                    },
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
