import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/invitescreen.dart';
import 'package:savishclub_vendor/view/screens/requestscreen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CrossBrandingHome extends StatefulWidget {
  const CrossBrandingHome({super.key});

  @override
  _CrossBrandingHomeState createState() => _CrossBrandingHomeState();
}

class _CrossBrandingHomeState extends State<CrossBrandingHome> {
  final List<Map<String, String>> shopData = [
    {"name": "Shop A", "minOrder": "₹200", "coupon": "SAVE50", "discount": "₹50", "ExpiryDate":"1/03/2025"},
    {"name": "Shop B", "minOrder": "₹300", "coupon": "OFF30", "discount": "₹30", "ExpiryDate":"1/03/2025"},
    {"name": "Shop C", "minOrder": "₹150", "coupon": "DEAL20", "discount": "₹20", "ExpiryDate":"1/03/2025"},
    {"name": "Shop D", "minOrder": "₹250", "coupon": "SHOP10", "discount": "₹10", "ExpiryDate":"1/03/2025"},
    {"name": "Shop E", "minOrder": "₹350", "coupon": "LUCKY100", "discount": "₹100", "ExpiryDate":"1/03/2025"},
  ];

  List<Map<String, dynamic>> runningCoupons = [];
  List<Map<String, dynamic>> pendingCoupons = [];
  List<Map<String, dynamic>> myRequests = [];
  List<Map<String, dynamic>> requestsReceived = [];
  List<Map<String, dynamic>> runningOtherVendors = [];
  bool isLoading = true; //


  final List<Map<String, String>> coupons = [
    {"coupon": "SAVE50", "discount": "₹50","ExpiryDate":"1/03/2025"},
    {"coupon": "OFF30", "discount": "₹30", "ExpiryDate":"1/03/2025"},
    {"coupon": "DEAL20", "discount": "₹20", "ExpiryDate":"1/03/2025"},
  ];

  void cancelInviteForRequest(int index) {
    String approvalId = myRequests[index]['id'].toString(); // Extracting 'id' from the list
    print("📤 Canceling Invite for Approval ID: $approvalId");
    cancelInvite(approvalId); // Calling API with extracted ID
  }



  Future<void> cancelInvite(String approvalId) async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/cancel_invite.php';

    final Map<String, String> requestBody = {
      'approval_id': approvalId,  // Sending approval_id as form-data
    };

    print("📤 Sending Cancel Invite Request...");
    print("📦 Request Body: ${requestBody.toString()}"); // ✅ Log request body

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: requestBody,
      );

      print("🔄 Response Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        print("✅ Response Body: ${response.body}");
      } else {
        print("❌ Failed to cancel invite. Status Code: ${response.statusCode}");
        print("❌ Error Response Body: ${response.body}");
      }
    } catch (error) {
      print("⚠️ Error in cancelInvite API: $error");
    }
  }

  Future<void> fetchVendorCoupons() async {
    setState(() {
      isLoading = true; // ✅ Start loading
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      setState(() {
        isLoading = false; // ✅ Stop loading on error
      });
      return;
    }

    final String apiUrl = "https://www.savieshclub.com/restapi/vendor/get_vendor_coupons.php?vendor_id=$vendorId";

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        setState(() {
          myRequests = List<Map<String, dynamic>>.from(responseData["requests_made"] ?? []);
          runningCoupons = List<Map<String, dynamic>>.from(responseData["running_coupons"] ?? []);
          pendingCoupons = List<Map<String, dynamic>>.from(responseData["pending_admin_approval"] ?? []);
          requestsReceived = List<Map<String, dynamic>>.from(responseData["requests_received"] ?? []);
          runningOtherVendors = List<Map<String, dynamic>>.from(responseData["running_other_vendors"] ?? []);
          isLoading = false; // ✅ Stop loading when data is fetched
        });

        // ✅ Log the data received for debugging
        print("✅ Coupons Data Loaded:");
        print("My Requests: $myRequests");
        print("Running Coupons: $runningCoupons");
        print("Pending Coupons: $pendingCoupons");
        print("Requests Received: $requestsReceived");
        print("Running Other Vendors Coupons: $runningOtherVendors");

      } else {
        print("❌ Failed to load coupons. Status Code: ${response.statusCode}");
        setState(() {
          isLoading = false; // ✅ Stop loading on failure
        });
      }
    } catch (error) {
      print("⚠️ Error fetching coupons: $error");
      setState(() {
        isLoading = false; // ✅ Stop loading on exception
      });
    }
  }

  Future<List<dynamic>?> fetchNearbyVendors(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return null;
    }

    final String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/locateNearByVendors.php?vendorid=$vendorId';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        print("Response Body: ${json.encode(responseData)}");
        return responseData; // ✅ Returns full data
      } else {
        print("Failed to fetch data. Status Code: ${response.statusCode}");
        return null;
      }
    } catch (error) {
      print("Error fetching nearby vendors: $error");
      return null;
    }
  }

  Future<void> acceptInvite(int approvalId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final String url = 'https://www.savieshclub.com/restapi/vendor/accept_invite.php';
    final Map<String, String> requestBody = {
      'approval_id': approvalId.toString(),
      'approved_by_vendor_id': vendorId,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: requestBody,
      );

      print("✅ Accept Response for ID $approvalId: ${response.statusCode} - ${response.body}");
    } catch (error) {
      print("❌ Error Accepting Invite: $error");
    }
  }

  Future<void> rejectInvite(int approvalId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final String url = 'https://www.savieshclub.com/restapi/vendor/reject_invite.php';
    final Map<String, String> requestBody = {
      'approval_id': approvalId.toString(),
      'approved_by_vendor_id': vendorId,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: requestBody,
      );

      print("✅ Reject Response for ID $approvalId: ${response.statusCode} - ${response.body}");
    } catch (error) {
      print("❌ Error Rejecting Invite: $error");
    }
  }


  @override
  void initState() {
    super.initState();
    fetchVendorCoupons();
  }


  void updateRequest(Map<String, String> request) {
    setState(() {
      int index = myRequests.indexWhere((r) => r['name'] == request['name']);
      if (index >= 0) {
        myRequests[index] = request;
      } else {
        myRequests.add(request);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, size: 22, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop(); // This will navigate back to the previous screen
            },
          ),
          title:  Text("Cross Branding",
            style: TextStyle(fontSize: 19,fontWeight:
            FontWeight.w800,color: Colors.white),),
            backgroundColor: Colors.black,
            bottom: const TabBar(
            isScrollable: true, // Allows tabs to take full space they need
            indicatorColor: Colors.white, // Active tab indicator color
            labelColor: Colors.white, // Active tab text color
            unselectedLabelColor: Colors.grey, // Inactive tab text color
            tabs: [
              Tab(text: "Requests Received"),
              Tab(text: "Requests Sent"),
              Tab(text: "Accepted Coupons"),
              Tab(text: "My Active Coupons"),
              Tab(text: "Pending Approval"),

            ],
          ),


        ),
        body:  isLoading
            ? Center(child: CircularProgressIndicator()) // ✅ Show loader while loading
            :
        TabBarView(
          children: [
            _buildRequestsTab(),
            _buildMyRequestsTab(),
            _buildCouponsTab(),
            _buildCouponList(runningCoupons, "No Running Coupons"),
            _buildPendingApprovalTab(),

          ],
        ),

        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(10.0),
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CreateRequestScreen()), // Change NextScreen to your actual screen
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "Create Request",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ),


      ),
    );
  }

  Widget _buildRequestsTab() {
    return requestsReceived.isEmpty
        ? const Center(child: Text("No requests made yet"))
        : ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: requestsReceived.length,
      itemBuilder: (context, index) {
        Map<String, dynamic> request = requestsReceived[index];

        String status = request["status"] ?? "Pending";
        Color statusColor;

        // Set color based on status
        if (status == "approved") {
          statusColor = Colors.green;
        } else if (status == "rejected") {
          statusColor = Colors.red;
        } else {
          statusColor = Colors.orange; // Pending status
        }

        bool isAccepted = status == "accepted";
        bool isRegretted = status == "rejected";

        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Shop Name: ${request["requested_by_vendor"] ?? "Unknown Shop"}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Coupon Code: ${request["code"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16, color: Colors.deepPurple),
                ),
                Text(
                  "Status: ${request["status"] ?? "N/A"}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: statusColor),
                ),
                Text(
                  "Requested At: ${request["requested_at"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),
                if (status == "rejected") // Show rejection reason if rejected
                  Text(
                    "Rejection Reason: ${requestsReceived[index]["rejection_reason"] ?? "N/A"}",
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                const SizedBox(height: 13),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: isAccepted
                          ? null
                          : () async {
                        int approvalId = requestsReceived[index]["id"];

                        await acceptInvite(approvalId); // Call API with ID

                        setState(() {
                          requestsReceived[index]["status"] = "accepted";
                          isAccepted = true;
                          isRegretted = true; // Disable Reject button
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAccepted ? Colors.grey : Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Accept", style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton(
                      onPressed: isRegretted
                          ? null
                          : () async {
                        int approvalId = requestsReceived[index]["id"]; // Get the approval ID
                        String rejectionReason = "Not interested"; // You can change this dynamically

                        await rejectInvite(approvalId,);

                        setState(() {
                          requestsReceived[index]["status"] = "rejected";
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegretted ? Colors.grey : Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Reject", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMyRequestsTab() {
    return myRequests.isEmpty
        ? const Center(child: Text("No requests made yet"))
        : ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: myRequests.length,
      itemBuilder: (context, index) {
        String status = myRequests[index]["status"] ?? "Pending";
        Color statusColor;

        // Set color based on status
        if (status == "approved") {
          statusColor = Colors.green;
        } else if (status == "rejected") {
          statusColor = Colors.red;
        } else {
          statusColor = Colors.orange; // Pending status
        }

        return Card(
          elevation: 4,
          margin: EdgeInsets.symmetric(vertical: 10),
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Shop Name: ${myRequests[index]["approved_by_vendor"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Status: $status",
                      style: TextStyle(fontSize: 16, color: statusColor),
                    ),

                    ElevatedButton(
                      onPressed: () => cancelInviteForRequest(index), // ✅ Send extracted ID
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Cancel", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
                Text(
                  "Coupon Code: ${myRequests[index]["code"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16, color: Colors.deepPurple),
                ),
                Text(
                  "Requested At: ${myRequests[index]["requested_at"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),

                if (status == "rejected") // Show rejection reason if rejected
                  Text(
                    "Rejection Reason: ${myRequests[index]["rejection_reason"] ?? "N/A"}",
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildCouponsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: runningOtherVendors.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  "Shop Name: ${runningOtherVendors[index]["original_vendor_name"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                Text(
                  "Coupon Code: ${runningOtherVendors[index]["code"]}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                ),
                Text(
                  "Available Coupons: ${runningOtherVendors[index]["available_coupons"]}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                ),

                Text(
                  "Expiry Date : ${runningOtherVendors[index]["expiry_date"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Discount: ${runningOtherVendors[index]["discount_value"]}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    ElevatedButton(
                      onPressed: () => _removeCoupon(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Cancel", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

// Function to remove coupon from the list
  void _removeCoupon(int index) {
    setState(() {
      coupons.removeAt(index);
    });
  }



  Widget _buildCouponList(List<Map<String, dynamic>> coupons, String emptyMessage) {
    if (coupons.isEmpty) {
      return Center(child: Text(emptyMessage));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: coupons.length,
      itemBuilder: (context, index) {
        final coupon = coupons[index];
        String couponCode = coupon["id"].toString() ?? "N/A"; // Extract coupon code

        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Coupon Code: $couponCode",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                ),
                Text(
                  "Discount: ${coupon["discount_percentage"] ?? "N/A"}%",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "Discount Value: ${coupon["discount_value"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "Expiry Date: ${coupon["expiry_date"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "Available Coupons: ${coupon["available_coupons"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        List<dynamic>? vendors = await fetchNearbyVendors(context);
                        if (vendors != null && vendors.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VendorListScreen(
                                vendors: vendors,
                                couponCode: couponCode, // ✅ Pass Coupon Code
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("No vendors found.")),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Invite Merchants", style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton(
                      onPressed: () => _removeMyCoupon(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Cancel", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  void _removeMyCoupon(int index) {
    setState(() {
      coupons.removeAt(index);
    });
  }

  Widget _buildPendingApprovalTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: pendingCoupons.length, // Use pendingCoupons from fetchVendorCoupons
      itemBuilder: (context, index) {
        final coupon = pendingCoupons[index];

        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Coupon Code: ${coupon["code"]}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                ),
                Text(
                  "Expiry Date: ${coupon["expiry_date"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "Available Coupons: ${coupon["available_coupons"]}",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "Discount value: ${_formatDiscount(coupon)}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Discount %: ${_formatDiscount(coupon)}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    ElevatedButton(
                      onPressed: () => _removePendingApproval(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text("Cancel", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

// Helper function to format the discount value
  String _formatDiscount(Map<String, dynamic> coupon) {
    if (coupon["discount_value"] != null) {
      return "₹${coupon["discount_value"]}";
    } else if (coupon["discount_percentage"] != "0.00") {
      return "${coupon["discount_percentage"]}%";
    } else {
      return "No Discount";
    }
  }

  void _removePendingApproval(int index) {
    setState(() {
      coupons.removeAt(index);
    });
  }


}


