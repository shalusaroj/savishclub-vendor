import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/crossbranding_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VendorListScreen extends StatefulWidget {
  final List<dynamic> vendors;
  final String couponCode; // ✅ Accept Coupon Code


  const VendorListScreen({Key? key, required this.vendors,required this.couponCode}) : super(key: key);

  @override
  _VendorListScreenState createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen> {
  Map<String, bool> invitedVendors = {}; // Track invited vendors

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

    print("📤 Sending Request: $requestBody"); // Log request body

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',  // ✅ Change to form-encoded
        },
        body: requestBody, // ✅ Send as a Map (not JSON)
      );

      print("🔄 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}"); // ✅ Log response body

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print("✅ Parsed Response: ${json.encode(responseData)}"); // ✅ Log parsed response

        if (responseData['status'] == 'success') {
          setState(() {
            invitedVendors[approvedByVendorId] = true;
          });
          print("✅ Invitation successfully sent to: $approvedByVendorId");
        } else {
          print("❌ Error: ${responseData['message']}");
        }
      } else {
        print("❌ Failed to send invitation. Status Code: ${response.statusCode}");
      }
    } catch (error) {
      print("⚠️ Error in inviteVendor API: $error");
    }
  }


  @override
  void initState() {
    super.initState();
    print("🔍 Coupon Code: ${widget.couponCode}");

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Invite Vendors",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white24, Colors.white38],
          ),
        ),
        child: Column(
          children: [
            // Animated Text at the Top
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
                        color: Colors.black,
                      ),
                      speed: Duration(milliseconds: 80),
                    ),
                    TypewriterAnimatedText(
                      "Find and invite your nearest vendors!",
                      textStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      speed: Duration(milliseconds: 80),
                    ),
                  ],
                  repeatForever: true, // Makes animation loop
                ),
              ),
            ),
            Expanded(
              child: widget.vendors.isEmpty
                  ? Center(
                child: Text(
                  "No vendors available",
                  style: TextStyle(color: Colors.white60, fontSize: 16),
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: widget.vendors.length,
                itemBuilder: (context, index) {
                  var vendor = widget.vendors[index];
                  String vendorId = vendor['id'].toString();
                  bool isInvited = invitedVendors[vendorId] ?? false;

                  return Card(
                    elevation: 5,
                    margin: EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: Colors.grey.shade800,
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      title: Text(
                        vendor['name'],
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      trailing: ElevatedButton(
                        onPressed: isInvited
                        ? null // Disable button if already invited
                        : () async {
                  print("🔄 Sending invite to: ${vendor['name']} (Vendor ID: $vendorId) with Coupon: ${widget.couponCode}");

                  await inviteVendor(vendorId); // ✅ Pass Vendor ID only, Coupon Code is inside inviteVendor

                  print("✅ Invitation sent to: ${vendor['name']}");
                  },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isInvited ? Colors.grey : Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      elevation: 3,
                    ),
                    child: Text(
                      isInvited ? "Invited" : "Invite",
                      style: TextStyle(color: Colors.white, fontSize: 14),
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

      bottomNavigationBar: Container(
        padding: EdgeInsets.all(12),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CrossBrandingHome()), // Navigate to next screen
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            padding: EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            "Done",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),



    );
  }
}
