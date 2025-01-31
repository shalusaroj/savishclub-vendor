import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:savishclub_vendor/view/screens/Premium.dart';
import 'package:savishclub_vendor/view/screens/about_us.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_screen.dart';
import 'package:savishclub_vendor/view/screens/address_screen.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';
import 'package:savishclub_vendor/view/screens/transaction_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'langauage_change/language_change.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _selectedImage;

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      // Handle any errors during image selection
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token'); // Clear only the token from SharedPreferences
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthLoginScreen()),
          (route) => false, // Remove all previous routes
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.3), // Adjust the height based on screen size
                  Center(
                    child: Text(
                      "John Doe", // Replace with dynamic username
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Center(
                    child: Text(
                      "test9@gmail.com", // Replace with dynamic email
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Poppins',
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04), // Adjusted spacing
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Use flexible widgets and dynamic padding
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => AboutUsScreen()),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.account_circle_outlined,
                                    size: 27,
                                    color: const Color(0xFFF7871B),
                                  ),
                                  SizedBox(width: screenWidth * 0.05),
                                  Text(
                                    "profile1".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_outlined,
                                size: 21,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.015),
                      InkWell(
                        onTap: () {
                          print("Tapped!");  // Debugging the onTap
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => AddressScreen()),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_off_sharp,
                                    size: 27,
                                    color: const Color(0xFFF7871B),
                                  ),
                                  SizedBox(width: screenWidth * 0.05),
                                  Text(
                                    "profile3".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_outlined,
                                size: 21,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),


                      SizedBox(height: screenHeight * 0.015),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => TransactionScreen()),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.donut_large_rounded,
                                    size: 27,
                                    color: const Color(0xFFF7871B),
                                  ),
                                  SizedBox(width: screenWidth * 0.05),
                                  Text(
                                    "profile4".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_outlined,
                                size: 21,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.015),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const LanguageChangeScreen()),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.sign_language,
                                    size: 27,
                                    color: const Color(0xFFF7871B),
                                  ),
                                  SizedBox(width: screenWidth * 0.05),
                                  Text(
                                    "profile6".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_outlined,
                                size: 21,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.025),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                        child: Text(
                          "profile7".tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Divider(
                        thickness: 0.5,
                        color: Colors.grey,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.share, size: 27, color: Color(0xFFF7871B)),
                                  onPressed: () {
                                    Share.share(
                                      'Check out this amazing app: [Your App Name]! Download it now: https://example.com',
                                      subject: 'Share the app!',
                                    );
                                  },
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Share.share(
                                      'Check out this amazing app: [Your App Name]! Download it now: https://example.com',
                                      subject: 'Share the app!',
                                    );
                                  },
                                  child: Text(
                                    "profile8".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                        thickness: 0.6,
                        color: Colors.grey,
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => AccountScreen()),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.privacy_tip, size: 27, color: const Color(0xFFF7871B)),
                                  SizedBox(width: screenWidth * 0.05),
                                  Text(
                                    "profile9".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Divider(
                        thickness: 0.6,
                        color: Colors.grey,
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      GestureDetector(
                        onTap: _logout,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.logout, size: 27, color: Color(0xFFF7871B)),
                                  SizedBox(width: screenWidth * 0.05),
                                  Text(
                                    "profile10".tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_outlined,
                                size: 21,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(
                        thickness: 0.6,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ],
              ),
              // Profile Image and Camera Icon
              Positioned(
                top: screenHeight * 0.18 - 60, // Adjust based on your layout
                left: screenWidth * 0.5 - 60, // Centered horizontally
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.white, // Bottom half white
                            Colors.grey, // Top half grey
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.circular(60), // Makes it a circle
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: _selectedImage != null
                            ? FileImage(_selectedImage!) as ImageProvider
                            : const AssetImage('assets/images/profileimge.png'),
                      ),
                    ),
                    // Camera Icon on the Circle Avatar
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: const CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0xFFF7871B),
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
