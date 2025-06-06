import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savishclub_vendor/view/screens/khata_book_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../view/screens/cus_supp_profile _screen.dart';

class HeaderSection extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController nameController;
  final String userType;
  final String phoneNumber;
  final String partyName;
  final String userId; // ✅ Add userId



  const HeaderSection({
    required this.nameController,
    required this.userType,
    required this.phoneNumber,
    required this.partyName,
    required this.userId, // ✅ Initialize it


  });

  // 📞 Function to request CALL permission before making a call
  Future<bool> requestPhonePermission() async {
    var status = await Permission.phone.status;
    if (status.isGranted) {
      return true; // ✅ Permission already granted
    } else if (status.isDenied) {
      status = await Permission.phone.request();
      return status.isGranted;
    } else if (status.isPermanentlyDenied) {
      print("⚠️ Permission permanently denied. Redirecting to settings.");
      openAppSettings(); // Redirect user to app settings
      return false;
    }
    return false;
  }

  String _getInitials(String name) {
    List<String> words = name.trim().split(" ");

    if (words.length == 1) {
      return words[0][0].toUpperCase(); // If only one word, return the first letter
    } else {
      String firstLetter = words[0][0].toUpperCase(); // First letter of first name
      String secondLetter = words.length > 1 ? words[1][0].toUpperCase() : ""; // First letter of second name
      return "$firstLetter$secondLetter"; // Combine first letters
    }
  }

  // 📞 Function to launch a phone call
  void _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    print("☎️ Attempting to launch dialer: $phoneNumber");

    try {
      var status = await Permission.phone.status;

      if (status.isDenied) {
        print("⚠️ Requesting CALL_PHONE permission...");
        status = await Permission.phone.request();
      }

      if (status.isPermanentlyDenied) {
        print("⚠️ Permission permanently denied. Redirecting to settings.");
        openAppSettings();
        return;
      }

      if (status.isGranted) {
        bool launched = await launchUrl(
          phoneUri,
          mode: LaunchMode.externalApplication,
        );

        if (launched) {
          print("✅ Successfully launched dialer!");
        } else {
          print("❌ Failed to launch dialer!");
        }
      } else {
        print("❌ Permission Denied! Cannot make a call.");
      }
    } catch (e) {
      print("🚨 Exception while launching dialer: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Color(0xFF303030),
      toolbarHeight: 80,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, size: 24, color: Color(0xFFD4AD55)),
        onPressed: () {
          // Navigate to Khatabook screen when the back button is pressed
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => KhataBookScreen()), // Replace with your Khatabook screen
          );
        },
      ),

      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileDetailsScreen(
                      userId: userId, // Pass userId instead of phoneNumber

                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment(0.50, -1.64),
                        end: Alignment(0.50, 1.00),
                        colors: [
                          Colors.white.withAlpha(153),
                          const Color(0x19676767),
                        ],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      partyName.isNotEmpty ? partyName[0].toUpperCase() : '?',
                      style: TextStyle(
                        color: const Color(0xFFFEEB89), // head
                        fontSize: 19.20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      partyName,
                      style: TextStyle(
                        color:  Colors.white /* head */,
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      ),
                    ),
                    child: Text(
                      userType,
                      style: const TextStyle(
                        color: Color(0xFF545454),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.call, color: Color(0xFFB27B2B), size: 22),
            onPressed: () => _makePhoneCall(phoneNumber), // ✅ Calls function when tapped
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80);
}
