import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';

import '../../widgets/backbutton.dart';
import 'AddStaffScreen.dart';


class TeamManagement extends StatefulWidget {
  const TeamManagement({Key? key}) : super(key: key);

  @override
  State<TeamManagement> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<TeamManagement> {
  String? selectedReason;
  final TextEditingController otherReasonController = TextEditingController();


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            SizedBox(height: 60),
            // Top Row (Back button + Title) ko top par hi rehne dena hai
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Row(
                children: [
                  BackButtonWidget(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => ProfileScreen()),
                      );
                    },
                  ),
                  const SizedBox(width: 40),
                  const Text(
                    'Team management',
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

            // Yeh Expanded content ko center karega
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 114,
                      height: 110,
                      child: Image.asset("assets/images/Layer.png"),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'No Team Staff Added Yet!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Easily invite your staff to manage orders, billing, and inventory with a custom role.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF545454),
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 30),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Addstaffscreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(31),
                      child: Container(
                        width: 145,
                        height: 37,
                        decoration: ShapeDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFFB27B2B),
                              Color(0xFFFFEC8A),
                              Color(0xFFB37C2C),
                            ],
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(31),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '+Add new staff',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF303030), // black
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
          ],
        ),
      ),

    );
  }
}
