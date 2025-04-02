import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_common/get_reset.dart';
import 'package:savishclub_vendor/view/screens/Seo_screen.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';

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
              backgroundColor: Colors.white,
              title:  Text("AlertDialog".tr),
              content:  Text("AlertDialog1".tr),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    SystemNavigator.pop();
                  },
                  child:  Text("AlertDialog3".tr),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child:  Text("AlertDialog2".tr),
                ),
              ],
            );
          },
        );
        return false;
      },
      child: Scaffold(
        body: Center(
          child: _screens.isNotEmpty
              ? _screens.elementAt(_selectedIndex)
              : const CircularProgressIndicator(), // Show a loader until screens are initialized
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.category_rounded), label: 'Orders'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'NEWS'),
            BottomNavigationBarItem(icon: Icon(Icons.account_circle_outlined), label: 'Profile'),

          ],
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xff967906),
          unselectedItemColor:  Colors.black,
          unselectedLabelStyle:  TextStyle(color: Colors.black,),
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
