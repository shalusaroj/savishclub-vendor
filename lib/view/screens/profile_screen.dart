import 'dart:io';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/about_us.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';
import 'package:savishclub_vendor/view/screens/shop_profile.dart';
import 'package:savishclub_vendor/view/screens/transaction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/SettingsCardList.dart';
import '../../widgets/profileicon.dart';
import '../../widgets/settingbarprofile.dart';
import 'TeamManagement.dart';
import 'account_screen/account_deletion.dart';
import 'langauage_change/language_change.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _savedEmail;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedEmail = prefs.getString('email') ?? 'No email found';
    });
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF101010),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Logout Confirmation',
          style: TextStyle(
            color: Color(0xFFFEEB89),
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Yes', style: TextStyle(color: Color(0xFFFEEB89))),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('email');
      await prefs.remove('password');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AuthLoginScreen()),
            (route) => false,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 20),

              Center(
                child: Text(
                  'Profile',
                  style: TextStyle(
                    color: const Color(0xFFFEEB89),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Center(child: Profileicon(imagePath: 'assets/images/person.png')),

              const SizedBox(height: 10),

              Center(
                child: Text(
                  _savedEmail ?? 'Loading...',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              SettingsActionBar(onLogout: _logout),

              const SizedBox(height: 30),

              SettingsCardList(
                items: [
                  SettingsItem(
                    title: 'About us',
                    leading: Image.asset('assets/images/person.png', width: 24, height: 24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AboutUsScreen())),
                  ),
                  SettingsItem(
                    title: 'Shop profile',
                    leading: Image.asset('assets/images/shopprofile.png', width: 24, height: 24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopProfileScreen())),
                  ),
                  SettingsItem(
                    title: 'Team Management',
                    leading: Image.asset('assets/images/Layer.png', width: 24, height: 24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamManagement())),
                  ),
                  SettingsItem(
                    title: 'Transaction',
                    leading: Image.asset('assets/images/Transaction.png', width: 24, height: 24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionScreen())),
                  ),
                  SettingsItem(
                    title: 'Change language',
                    leading: Image.asset('assets/images/change.png', width: 24, height: 24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LanguageChangeScreen())),
                  ),
                  SettingsItem(
                    title: 'Delete Account',
                    leading: Image.asset('assets/images/delete.png', width: 24, height: 24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDeletionScreen())),
                  ),

                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

}
