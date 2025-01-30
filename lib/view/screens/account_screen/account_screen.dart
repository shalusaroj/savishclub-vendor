import 'package:flutter/material.dart';
import 'package:get/get_common/get_reset.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_deletion.dart';
import 'package:savishclub_vendor/view/screens/account_screen/descliamer.dart';
import 'package:savishclub_vendor/view/screens/account_screen/faq.dart';
import 'package:savishclub_vendor/view/screens/account_screen/privcy_policy.dart';
import 'package:savishclub_vendor/view/screens/account_screen/resturn.dart';
import 'package:savishclub_vendor/view/screens/account_screen/terms_screen.dart';


class AccountScreen extends StatefulWidget {
  const AccountScreen({Key? key}) : super(key: key);

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 26,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context); // Navigates back to the previous screen
          },
        ),
        title:  Text(
          "Accountp1".tr,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon:  Icon(
              Icons.shopping_cart_outlined,
              size: 26,
              color: Colors.white,
            ),
            onPressed: () {
              print("Cart icon pressed");
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 20.0,right: 20),
        child: Column(
          children: [
            SizedBox(height: 35,),
            GestureDetector(
              onTap: () {
                // Replace 'NextScreen()' with the widget for your next screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) =>  TermsScreen()),
                );
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 20), // Add padding before the first icon
                        const Icon(
                          Icons.event_note_outlined,
                          size: 28,
                          color: Colors.black,
                        ),
                        const SizedBox(width: 22), // Space between icon and text
                         Text(
                          "accountp2".tr,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 20), // Padding for the last icon
                      child: const Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18,),
            GestureDetector(
              onTap: () {
                // Replace 'NextScreen()' with the widget for your next screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrivcyPolicyScreen()),
                );
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child:  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 20), // Add padding before the first icon
                        Icon(
                          Icons.privacy_tip_outlined,
                          size: 28,
                          color: Colors.black,
                        ),
                        SizedBox(width: 22), // Space between icon and text
                        Text(
                          "Accountp3".tr,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 20), // Padding for the last icon
                      child: Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18,),
            GestureDetector(
              onTap: () {
                // Replace 'NextScreen()' with the widget for your next screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ResturnScreen()),
                );
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child:  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 20), // Add padding before the first icon
                        Icon(
                          Icons.assignment_return_outlined,
                          size: 28,
                          color: Colors.black,
                        ),
                        SizedBox(width: 22), // Space between icon and text
                        Text(
                          "accountp4".tr,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 20), // Padding for the last icon
                      child: Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18,),
            GestureDetector(
              onTap: () {
                // Replace 'NextScreen()' with the widget for your next screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DescliamerScreen()),
                );
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child:  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 20), // Add padding before the first icon
                        Icon(
                          Icons.change_circle_outlined,
                          size: 28,
                          color: Colors.black,
                        ),
                        SizedBox(width: 22), // Space between icon and text
                        Text(
                          "Accountp5".tr,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 20), // Padding for the last icon
                      child: Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18,),
            GestureDetector(
              onTap: () {
                // Replace 'NextScreen()' with the widget for your next screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FaqScreen()),
                );
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child:  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 20), // Add padding before the first icon
                        Icon(
                          Icons.theater_comedy_outlined,
                          size: 28,
                          color: Colors.black,
                        ),
                        SizedBox(width: 22), // Space between icon and text
                        Text(
                          "accountp6".tr,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 20), // Padding for the last icon
                      child: Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18,),
            GestureDetector(
              onTap: () {
                // Replace 'NextScreen()' with the widget for your next screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AccountDeletionScreen()),
                );
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child:  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 20), // Add padding before the first icon
                        Icon(
                          Icons.delete_outline,
                          size: 28,
                          color: Colors.black,
                        ),
                        SizedBox(width: 22), // Space between icon and text
                        Text(
                          "Accountb".tr,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 20), // Padding for the last icon
                      child: Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),




          ],
        ),
      ),
    );
  }
}
