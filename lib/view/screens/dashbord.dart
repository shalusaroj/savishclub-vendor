import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart'; // Assuming GetX is used for .tr
import 'package:savishclub_vendor/view/screens/Seo_screen.dart'; // Assuming InstagramPage is Seo_screen
import 'package:savishclub_vendor/view/screens/my_orders.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';
import '../../widgets/CustomBottomBar.dart';
import 'Billing_software.dart';
import 'Home_screen.dart';

class DashBoardScreen extends StatefulWidget {
  final int initialIndex;
  const DashBoardScreen({super.key, this.initialIndex = 0}); // 👈 Add this
  @override
  State<DashBoardScreen> createState() => _DashBoardScreen();
}

class _DashBoardScreen extends State<DashBoardScreen> {
  int _selectedIndex = 0; // This is the problematic line if not updated
  late List<Widget> _screens;
  bool _screensInitialized = false; // Not strictly needed if _screens is late and initialized properly

  @override
  void initState() {
    super.initState();
    // --- FIX START HERE ---
    _selectedIndex = widget.initialIndex; // Initialize with the passed index
    // --- FIX END HERE ---
    _initializeScreens();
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
      InstagramPage(), // Assuming InstagramPage is Seo_screen
      const BillingSoftwareScreen(),
      const ProfileScreen(),
    ];
    _screensInitialized = true; // This flag isn't strictly necessary with late, but can remain.
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: const Color(0xFF101010),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(
                    color: Color(0xFFFEEB89),
                    width: 2.0,
                  ),
                ),
                title: Text(
                  "AlertDialog".tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: Text(
                  "AlertDialog1".tr,
                  style: const TextStyle(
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
                      style: const TextStyle(
                        color: Color(0xFFFEEB89),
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
                      style: const TextStyle(
                        color: Color(0xFFFEEB89),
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
          extendBody: true,
          backgroundColor: Colors.transparent,
          body: Center(
            // Ensure _screens is initialized before accessing elements
            child: _screensInitialized
                ? _screens.elementAt(_selectedIndex)
                : const CircularProgressIndicator(), // Fallback loader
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