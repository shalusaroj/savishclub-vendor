import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/add_party_screen.dart';
import 'package:savishclub_vendor/view/screens/khata_book_screen.dart';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ProfileDetailsScreen extends StatefulWidget {
  final String userId; // Accept userId instead of phoneNumber

  const ProfileDetailsScreen({super.key, required this.userId});

  @override
  _ProfileDetailsScreenState createState() => _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends State<ProfileDetailsScreen> {
  String partyName = "Loading...";
  String userType = "Loading...";
  String phoneNumber = "Loading...";
  String gstin = "N/A";
  String pincode = "N/A";
  String city = "N/A";
  String state = "N/A";
  String address1 = "N/A";
  String address2 = "N/A";

  bool isLoading = true; // To manage loading state
  int? userId; // API se aane wala user_id


  @override
  void initState() {
    super.initState();
    fetchKhatabookUser();
  }

  Future<void> fetchKhatabookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUser.php?user_id=${widget.userId}&vendor_id=$vendorId';

    print("🔹 Request URL: $url");

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      print("✅ Response Status: ${response.statusCode}");
      print("📌 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          userId = data['user_id']; // ✅ user_id store ho raha hai
          partyName = data['name'] ?? "N/A";
          userType = data['customer_type'] ?? "N/A";
          phoneNumber = data['phone_number'] ?? "N/A";
          gstin = data['GSTIN'] ?? "N/A";
          pincode = data['pincode'] ?? "N/A";
          city = data['city'] ?? "N/A";
          state = data['state'] ?? "N/A";
          address1 = data['address1'] ?? "N/A";
          address2 = data['address2'] ?? "N/A";
          isLoading = false;
        });

        print("✅ Stored user_id: $userId, vendor_id: $vendorId"); // Debug ke liye
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ Exception: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (userId == null || vendorId == null) {
      print("❌ Error: user_id or vendor_id is null, cannot delete");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: Unable to delete user")),
      );
      return;
    }

    final String url = 'https://www.savieshclub.com/restapi/vendor/khatabookDelete.php';

    print("🗑️ Attempting to delete user with ID: $userId and vendor ID: $vendorId");

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({"user_id": userId, "vendor_id": vendorId}),
      );

      print("✅ Response Status: ${response.statusCode}");
      print("📌 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        bool isSuccess = data['success'] ?? false;

        if (isSuccess) {
          print("🎉 User Deleted Successfully: ID $userId");

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("User deleted successfully")),
          );

          // ✅ Navigate to KhataBookScreen after deletion
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => KhataBookScreen()), // 👈 Navigate here
          );
        } else {
          String errorMessage = data['message'] ?? "Failed to delete user";
          print("❌ Deletion Failed: $errorMessage");

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        }
      } else {
        print("❌ API Error: ${response.statusCode}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      print("❌ Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("An error occurred")),
      );
    }
  }

  void confirmDelete() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id'); // ✅ Fetch vendorId

    if (userId == null || vendorId == null) {
      print("❌ Error: Missing user_id or vendor_id");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: Unable to delete user")),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Deletion"),
          content: const Text("Are you sure you want to delete this user?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                deleteUser(); // ✅ `userId` aur `vendorId` automatically pass honge
              },
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${userType.isNotEmpty ? userType[0].toUpperCase() + userType.substring(1) : ''} Profile",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator()) // Show loader while fetching data
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blueGrey,
                  child:
                  Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                profileInfo("Name", partyName),
                profileInfo("Phone Number", phoneNumber),
                profileInfo("GSTIN", gstin),
                profileInfo("pincode", pincode),
                profileInfo("city", city),
                profileInfo("state", state),
                profileInfo("address1", address1),
                profileInfo("address2", address2),

                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddPartyScreen(
                              userId: widget.userId, // ✅ Pass only if available
                            ), // ✅ Pass phone number
                          ),
                        );

                      },
                      icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                      label: const Text("Edit Profile"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black45,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: confirmDelete, // Call delete function
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.red, size: 16),
                      label: const Text("Delete"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(
                              color: Colors.red, width: 1.5), // Red border
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget profileInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey)),
          Flexible(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
