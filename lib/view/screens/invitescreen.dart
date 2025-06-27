import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/crossbranding_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';

class VendorListScreen extends StatefulWidget {
  final List<dynamic> vendors;
  final String couponCode;

  const VendorListScreen({Key? key, required this.vendors, required this.couponCode}) : super(key: key);

  @override
  _VendorListScreenState createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen> {
  Map<String, bool> invitedVendors = {};
  TextEditingController _searchController = TextEditingController();
  String searchQuery = '';
  List<dynamic> filteredVendors = [];

  @override
  void initState() {
    super.initState();
    filteredVendors = widget.vendors;
  }

  void _filterVendors(String query) {
    setState(() {
      searchQuery = query;
      filteredVendors = widget.vendors.where((vendor) {
        final name = vendor['name'].toString().toLowerCase();
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  Future<void> inviteVendor(String approvedByVendorId) async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/invite_vendor.php';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedVendorId = prefs.getString('vendor_id');

    if (savedVendorId == null || savedVendorId.isEmpty) {
      print("❌ Vendor ID not found. Please log in again.");
      return;
    }

    final Map<String, String> requestBody = {
      'coupon_id': widget.couponCode,
      'requested_by_vendor_id': savedVendorId,
      'approved_by_vendor_id': approvedByVendorId,
    };

    print("📤 Invite Request Body: $requestBody");

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: requestBody,
      );

      print("📥 Invite Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['status'] == 'success') {
          setState(() {
            invitedVendors[approvedByVendorId] = true;
          });

          // ✅ Show success dialog
          _showDialog(
            context,
            title: "Invitation Sent!",
            content: responseData['message'] ?? "Successfully invited the vendor.",
          );
        } else {
          // ❌ Show error dialog for other statuses (like "info" or "error")
          _showGradientErrorDialog(context, responseData['message'] ?? 'Something went wrong.');
        }
      } else {
        _showGradientErrorDialog(context, "Server error: ${response.statusCode}");
      }
    } catch (error) {
      _showGradientErrorDialog(context, "API error: $error");
    }
  }

  Future<void> cancelInvite(String approvalId) async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/cancel_invite.php';

    final Map<String, String> requestBody = {
      'approval_id': approvalId,
    };

    print("📤 Cancel Request Body: $requestBody");

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: requestBody,
      );

      print("📥 Cancel Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['status'] == 'success') {
          setState(() {
            invitedVendors.remove(approvalId);
          });
        } else {
          print("❌ Cancel Error: ${responseData['message']}");
        }
      } else {
        print("❌ Cancel Failed. Status Code: ${response.statusCode}");
      }
    } catch (error) {
      print("⚠️ Cancel API Error: $error");
    }
  }

  void _showGradientErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
            ),
            padding:  EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Urbanist',
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.charcoalDark,
                    backgroundColor: AppColors.yellowHead,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent tap outside to dismiss
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 265,
              padding: const EdgeInsets.all(20),
              decoration: ShapeDecoration(
                color: const Color(0xFF101010),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 0.5, color: Color(0xFFFEEB89)),
                  borderRadius: BorderRadius.circular(22),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Color(0xFFFEEB89),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onOkay != null) onOkay();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: const Color(0xFFFEEB89),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => CrossBrandingHome(initialTabIndex:3)),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white24, Colors.white38],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 60),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.04),
                child: Row(
                  children: [
                    BackButtonWidget(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => CrossBrandingHome(initialTabIndex:3)),
                        );
                      },
                    ),
                    SizedBox(width: 60),
                    Text(
                      'Invite Vendor',
                      style: TextStyle(
                        color: const Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Center(
                  child: AnimatedTextKit(
                    animatedTexts: [
                      TypewriterAnimatedText(
                        "Are you ready to send invitations?",
                        textStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF999999),
                        ),
                        speed: Duration(milliseconds: 80),
                      ),
                      TypewriterAnimatedText(
                        "Find and invite your nearest vendors!",
                        textStyle: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF999999),
                        ),
                        speed: Duration(milliseconds: 80),
                      ),
                    ],
                    repeatForever: true,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  height: 60,
                  decoration: ShapeDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(0.50, -1.64),
                      end: Alignment(0.50, 1.00),
                      colors: [AppColors.charcoal, AppColors.charcoalDark],
                    ),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(width: 1, color: const Color(0x5BD4AD55)),
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterVendors,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search vendor by name',
                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: InputBorder.none,
                      suffixIcon: const Icon(Icons.search, color: Colors.white),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: filteredVendors.isEmpty
                    ? Center(
                  child: Text(
                    "No vendors found",
                    style: TextStyle(color: AppColors.yellowHead, fontSize: 16),
                  ),
                )
                    : ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: filteredVendors.length,
                  itemBuilder: (context, index) {
                    var vendor = filteredVendors[index];
                    String vendorId = vendor['id'].toString();
                    bool isInvited = invitedVendors[vendorId] ?? false;

                    return Container(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      decoration: ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.50, -1.64),
                          end: Alignment(0.50, 1.00),
                          colors: [AppColors.charcoal, AppColors.charcoalDark],
                        ),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(width: 1, color: const Color(0x5BD4AD55)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        title: Text(
                          vendor['name'],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: GestureDetector(
                          onTap: () async {
                            if (isInvited) {
                              await cancelInvite(vendorId);
                            } else {
                              await inviteVendor(vendorId);
                            }
                          },
                          child: Opacity(
                            opacity: 1.0,
                            child: Container(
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
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text(
                                isInvited ? "Invited" : "Invite",
                                style: TextStyle(
                                  color: const Color(0xFF303030),
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}