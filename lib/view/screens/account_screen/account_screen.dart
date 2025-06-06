import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_deletion.dart';
import 'package:savishclub_vendor/view/screens/account_screen/descliamer.dart';
import 'package:savishclub_vendor/view/screens/account_screen/faq.dart';
import 'package:savishclub_vendor/view/screens/account_screen/privcy_policy.dart';
import 'package:savishclub_vendor/view/screens/account_screen/resturn.dart';
import 'package:savishclub_vendor/view/screens/account_screen/terms_screen.dart';
import '../../../widgets/GradientAccountTile.dart';
import '../../../widgets/backbutton.dart';
import 'package:get/get.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Row(
              children: [
                const BackButtonWidget(),
                const SizedBox(width: 40),
                const Text(
                  'Account Privacy',
                  style: TextStyle(
                    color: Color(0xFFFEEB89),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 45),
            GradientAccountTile(
              icon: Icons.event_note_outlined,
              text: 'accountp2'.tr,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsScreen())),
            ),
            GradientAccountTile(
              icon: Icons.privacy_tip_outlined,
              text: 'Accountp3'.tr,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivcyPolicyScreen())),
            ),
            GradientAccountTile(
              icon: Icons.assignment_return_outlined,
              text: 'accountp4'.tr,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResturnScreen())),
            ),
            GradientAccountTile(
              icon: Icons.change_circle_outlined,
              text: 'Accountp5'.tr,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DescliamerScreen())),
            ),
            GradientAccountTile(
              icon: Icons.theater_comedy_outlined,
              text: 'accountp6'.tr,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FaqScreen())),
            ),
            GradientAccountTile(
              icon: Icons.delete_outline,
              text: 'Accountb'.tr,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountDeletionScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
