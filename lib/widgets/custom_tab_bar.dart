import 'package:flutter/material.dart';

import 'coloors.dart';

class CustomTabBar extends StatelessWidget {
  final TabController tabController;

  CustomTabBar({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        shape: RoundedRectangleBorder(
          side: BorderSide(
            width: 0.5,
            color: const Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(45),
        ),
      ),
      child: Theme(
        data: ThemeData(
          tabBarTheme: TabBarTheme(
            dividerColor: Colors.transparent,
          ),
        ),
        child: TabBar(
          controller: tabController,
          labelColor: Color(0xFFB27B2B),
          unselectedLabelColor: Colors.white,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(color: Color(0xFFB27B2B), width: 2.0),
            insets: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 8.0), // bottom = 5
          ),
          tabs: const [
            Tab(child: Text('CUSTOMERS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
            Tab(child: Text('SUPPLIERS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}
