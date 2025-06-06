import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:savishclub_vendor/view/screens/Seo_screen.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';
import '../../widgets/CustomBottomBar.dart';
import 'Billing_software.dart';
import 'Home_screen.dart';


class DashBoardScreen extends StatefulWidget {
  const DashBoardScreen({super.key});

  @override
  State<DashBoardScreen> createState() => _DashBoardScreen();
}


class _DashBoardScreen extends State<DashBoardScreen> {
  int _selectedIndex = 0;
  late List<Widget> _screens; // Declare the list
  bool _screensInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeScreens(); // Ensure the screens are initialized here
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _initializeScreens() {
    _screens = <Widget>[
      const HomeScreen(),
      const MyOrder(),
       InstagramPage(),
      const BillingSoftwareScreen(),

      const ProfileScreen(),
    ];

    _screensInitialized = true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF101010), // Dark background matching Group3602
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22), // Optional: Set border radius if you want rounded corners
                side: BorderSide(
                  color: const Color(0xFFFEEB89), // Golden border color
                  width: 2.0, // Border width
                ),
              ),
              title: Text(
                "AlertDialog".tr,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                "AlertDialog1".tr,
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    SystemNavigator.pop();
                  },
                  child: Text(
                    "AlertDialog3".tr,
                    style: TextStyle(
                      color: const Color(0xFFFEEB89), // Golden color for consistency
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    "AlertDialog2".tr,
                    style: TextStyle(
                      color: const Color(0xFFFEEB89), // Golden color for consistency
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );


        return false;
      },
      child: Scaffold(
        extendBody: true, // 👈 Important
        backgroundColor: Colors.transparent,
        body: Center(
          child: _screens.isNotEmpty
              ? _screens.elementAt(_selectedIndex)
              : const CircularProgressIndicator(), // Show a loader until screens are initialized
        ),
        bottomNavigationBar: SizedBox(
          height: MediaQuery.of(context).size.height * 0.1 + 20,
          child: CustomBottomBar(
            selectedIndex: _selectedIndex,
            onItemTapped: _onItemTapped,
          ),
        ),
      )
    );
  }
}
