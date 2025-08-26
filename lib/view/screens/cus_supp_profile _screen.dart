import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/add_party_screen.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/NoInternetScreen.dart';
import '../../widgets/coloors.dart';
import 'helper/hasInternetConnection.dart';
import 'khata_book_screen.dart';

class ProfileDetailsScreen extends StatefulWidget {
  final String userId;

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

  bool isLoading = true;
  int? userId;

  @override
  void initState() {
    super.initState();
    fetchKhatabookUser();
  }

  Future<void> fetchKhatabookUser({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchKhatabookUser();   // Retry this method
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUser.php?user_id=${widget.userId}&vendor_id=$vendorId';

    print("🔹 Request URL: $url");

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      print("✅ Response Status: ${response.statusCode}");
      print("📌 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          userId = data['user_id'];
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

        print("✅ Stored user_id: $userId, vendor_id: $vendorId");
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ Exception while fetching user: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (userId == null || vendorId == null) {
      print("❌ Error: user_id or vendor_id is null, cannot delete");
      showErrorDialog("Error: Unable to delete user");
      return;
    }

    final String url = 'https://www.savieshclub.com/restapi/vendor/khatabookDelete.php';
    final Map<String, dynamic> requestBody = {
      "user_id": userId.toString(),
      "vendor_id": vendorId,
    };

    print("🗑️ Attempting DELETE");
    print("📤 Request Body: ${json.encode(requestBody)}");

    try {
      final uri = Uri.parse(url);
      final request = http.Request("DELETE", uri)
        ..headers.addAll({'Content-Type': 'application/json'})
        ..body = json.encode(requestBody);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("✅ Response Status: ${response.statusCode}");
      print("📌 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        bool isSuccess = data['success'] ?? false;

        if (isSuccess) {
          _showDialog(
            context,
            title: "Success",
            content: "User deleted successfully!",
            onOkay: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const KhataBookScreen(reload: true),
                ),
              );
            },
          );

              } else {
          print("❌ Delete failed: ${data['message']}");
          showErrorDialog(data['message'] ?? "You need to delete Transactions before deleting a user.");
        }
      } else {
        showErrorDialog("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Exception during delete: $e");
      showErrorDialog("An error occurred while deleting");
    }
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

  void showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text("Error"),
          content: Text(message),
          backgroundColor: Colors.black,
          titleTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
          contentTextStyle: const TextStyle(fontSize: 16, color: Colors.grey),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:  Text("OK", style: TextStyle(fontSize: 16, color:AppColors.yellowHead),),
            ),
          ],
        );
      },
    );
  }

  void confirmDelete() async {
    bool confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.black,
          title: const Text("Confirm Deletion", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.grey)),
          content: const Text("Are you sure you want to delete this user?", style: TextStyle(fontSize: 16, color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child:  Text("Cancel",style: TextStyle(color: AppColors.yellowHead)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      deleteUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "${userType.isNotEmpty ? userType[0].toUpperCase() + userType.substring(1) : ''} Profile",
          style: const TextStyle(color: AppColors.yellowHead, fontSize: 18, fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.yellowHead, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ?  Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
          : Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16, top: 50),
        child: Card(
          elevation: 5,
          color: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0.5, -1.64),
                end: Alignment(0.5, 1.0),
                colors: [AppColors.charcoal, AppColors.charcoalDark],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment(0.50, -1.64),
                        end: Alignment(0.50, 1.00),
                        colors: [Colors.white.withAlpha(153), const Color(0x19676767)],
                      ),
                      border: Border.all(width: 0.5, color: const Color(0x5BD4AD55)),
                    ),
                    child: const Center(
                      child: Icon(Icons.person_outline, size: 50, color: AppColors.yellowHead),
                    ),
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
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddPartyScreen(userId: widget.userId),
                            ),
                          );
                          if (result == true) {
                            await fetchKhatabookUser();
                            setState(() {});
                          }
                        },
                        icon: const Icon(Icons.edit, color: AppColors.yellowHead, size: 16),
                        label: const Text("Edit Profile", style: TextStyle(color: AppColors.yellowHead)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black45,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: const BorderSide(color: AppColors.yellowHead, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: confirmDelete,
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                        label: const Text("Delete"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: const BorderSide(color: Colors.red, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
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
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
