import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/invitescreen.dart';
import 'package:savishclub_vendor/view/screens/requestscreen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/BottomPopContent.dart';
import '../../widgets/RejectReasonBottomSheet.dart';
import '../../widgets/coloors.dart';
import 'dashbord.dart';

class CrossBrandingHome extends StatefulWidget {
  const CrossBrandingHome({super.key});

  @override
  _CrossBrandingHomeState createState() => _CrossBrandingHomeState();
}

class _CrossBrandingHomeState extends State<CrossBrandingHome> with SingleTickerProviderStateMixin {

  late TabController _tabController;
  late ScrollController _requestsReceivedController = ScrollController();
  late ScrollController _myRequestsController = ScrollController();
  late ScrollController _runningCouponsController = ScrollController();
  late ScrollController _myActiveCouponsController = ScrollController();
  late ScrollController _pendingApprovalController = ScrollController();

  List<Map<String, dynamic>> runningCoupons = [];
  List<Map<String, dynamic>> pendingCoupons = [];
  List<Map<String, dynamic>> myRequests = [];
  List<Map<String, dynamic>> requestsReceived = [];
  List<Map<String, dynamic>> runningOtherVendors = [];
  bool isLoading = true; //
  int limit = 5;
  int offset = 0;
  bool hasMoreData = true;
  bool isLoadingMore = false;
  String _searchQuery = '';
  String _selectedStatusFilter = 'all';
  bool _isInviteProcessing = false;

  void cancelInviteForRequest(int index) {
    String approvalId = myRequests[index]['id'].toString();
    print("📤 Canceling Invite for Approval ID: $approvalId");
    cancelInvite(approvalId, index); // Pass the index too
  }

  Future<void> cancelInvite(String approvalId, int index) async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/cancel_invite.php';

    final Map<String, String> requestBody = {
      'approval_id': approvalId,
    };

    print("📤 Sending Cancel Invite Request...");
    print("📦 Request Body: $requestBody");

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

        // Remove locally from myRequests
        setState(() {
          if (index >= 0 && index < myRequests.length) {
            myRequests.removeAt(index);
            print("✅ Invite removed from myRequests at index $index");
          }
        });

      } else {
        print("❌ Failed to cancel invite. Status Code: ${response.statusCode}");
        print("❌ Error Response Body: ${response.body}");
      }
    } catch (error) {
      print("⚠️ Error in cancelInvite API: $error");
    }
  }


  Future<bool> deleteCoupon(String couponId) async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/deleteCoupon.php';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'coupon_id': couponId,
        },
      );

      if (response.statusCode == 200) {
        print("✅ Coupon deleted successfully");
        return true;
      } else {
        print("❌ Failed to delete coupon. Status Code: ${response.statusCode}");
        print("Response body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("⚠️ Exception occurred while deleting coupon: $e");
      return false;
    }
  }

  Future<void> fetchVendorCoupons({int? newOffset}) async {
    if (isLoadingMore) return;

    setState(() {
      isLoadingMore = true;
      if (newOffset == 0 || newOffset == null) {
        isLoading = true;
        myRequests.clear();
        runningCoupons.clear();
        pendingCoupons.clear();
        requestsReceived.clear();
        runningOtherVendors.clear();

        print('running::::$runningCoupons');

      }
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
      return;
    }

    int currentOffset = newOffset ?? offset;

    final String apiUrl =
        "https://www.savieshclub.com/restapi/vendor/get_vendor_coupons.php?vendor_id=$vendorId&limit=$limit&offset=$currentOffset";
    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    print("requestURL :: $apiUrl");

    try {
      final response = await http.get(Uri.parse(apiUrl),
        headers: headers,

      );

      // <-- Add print statement here
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        final requestsMadeData = responseData["requests_made"]?["data"] ?? [];
        final runningCouponsData = responseData["running_coupons"]?["data"] ?? [];
        final pendingCouponsData = responseData["pending_admin_approval"]?["data"] ?? [];
        final requestsReceivedData = responseData["requests_received"]?["data"] ?? [];
        final runningOtherVendorsData = responseData["running_other_vendors"]?["data"] ?? [];




        setState(() {
          if (currentOffset == 0) {
            myRequests = List<Map<String, dynamic>>.from(requestsMadeData);
            requestsReceived = List<Map<String, dynamic>>.from(requestsReceivedData);
            runningOtherVendors = List<Map<String, dynamic>>.from(runningOtherVendorsData);
            runningCoupons = List<Map<String, dynamic>>.from(runningCouponsData);
            pendingCoupons = List<Map<String, dynamic>>.from(pendingCouponsData);
            print('requestsReceived Data: $runningCoupons');
            print('runningOtherVendors Data: $pendingCoupons');

          } else {
            myRequests.addAll(List<Map<String, dynamic>>.from(requestsMadeData));
            runningCoupons.addAll(List<Map<String, dynamic>>.from(runningCouponsData));
            pendingCoupons.addAll(List<Map<String, dynamic>>.from(pendingCouponsData));
            requestsReceived.addAll(List<Map<String, dynamic>>.from(requestsReceivedData));
            runningOtherVendors.addAll(List<Map<String, dynamic>>.from(runningOtherVendorsData));
          }

          offset = currentOffset + limit;
          hasMoreData = (requestsMadeData.length + runningCouponsData.length + pendingCouponsData.length +
              requestsReceivedData.length + runningOtherVendorsData.length) >= limit;

          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    } catch (error) {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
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

  Future<void> rejectInvite(int approvalId, String rejectionReason) async {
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
      'rejection_reason': rejectionReason,
    };

    // 🟡 Log the request body for debugging
    print("📤 Sending Reject Invite Request:");
    print("➡️ URL: $url");
    print("➡️ Body: $requestBody");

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
    _tabController = TabController(length: 5, vsync: this);
    offset = 0;
    fetchVendorCoupons(newOffset: 0);

    _requestsReceivedController =ScrollController();
    _myRequestsController = ScrollController();
    _runningCouponsController =ScrollController();
    _pendingApprovalController =ScrollController();
    _myActiveCouponsController= ScrollController();
    // Attach scroll listeners to controllers
    _requestsReceivedController.addListener(() => _scrollListener(_requestsReceivedController));
    _myRequestsController.addListener(() => _scrollListener(_myRequestsController));
    _runningCouponsController.addListener(() => _scrollListener(_runningCouponsController));
    _myActiveCouponsController.addListener(() => _scrollListener(_myActiveCouponsController));
    _pendingApprovalController.addListener(() => _scrollListener(_pendingApprovalController));
  }

  void _scrollListener(ScrollController controller) {
    if (!hasMoreData || isLoadingMore) return;

    if (controller.position.pixels >= controller.position.maxScrollExtent - 200) {
      // When scrolled near bottom, load more data
      fetchVendorCoupons(newOffset: offset);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _requestsReceivedController.dispose();
    _myRequestsController.dispose();
    _runningCouponsController.dispose();
    _myActiveCouponsController.dispose();
    _pendingApprovalController.dispose();
    super.dispose();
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
       return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashBoardScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF101010),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0,right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 60,),
                Center(
                  child: const Text(
                    'Cross Branding',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 35,),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.toLowerCase();
                          });
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search by shop name',
                          hintStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: const Color(0xFF303030),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                          prefixIcon: const Icon(Icons.search, color: Color(0xFFB27B2B)),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      color: const Color(0xFF101010),
                      onSelected: (value) {
                        setState(() {
                          _selectedStatusFilter = value;
                        });
                      },
                      itemBuilder: (BuildContext context) => [
                        PopupMenuItem(
                          value: 'all',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('All', style: TextStyle(color: Color(0xFFB27B2B))),
                              Divider(color: Color(0xFFB27B2B)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'pending',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Pending', style: TextStyle(color: Color(0xFFB27B2B))),
                              Divider(color: Color(0xFFB27B2B)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'approved',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Approved', style: TextStyle(color: Color(0xFFB27B2B))),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'rejected',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Rejected', style: TextStyle(color: Color(0xFFB27B2B))),
                            ],
                          ),
                        ),
                      ],
                      child: Container(
                        width: 47,
                        height: 47,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: const ShapeDecoration(
                          color: Color(0xFF303030),
                          shape: OvalBorder(),
                        ),
                        child: const Icon(Icons.filter_list, color: Color(0xFFB27B2B)),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height:10),

                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: Color(0xFFB27B2B),
                  labelColor: Color(0xFFB27B2B),
                  unselectedLabelColor: Colors.white,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: "Requests Received"),
                    Tab(text: "Requests Sent"),
                    Tab(text: "Accepted By Others"),
                    Tab(text: "Admin Approved"),
                    Tab(text: "Pending Admin Approval"),
                  ],
                ),

                const SizedBox(height:20),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildRequestsTab(),
                      _buildMyRequestsTab(),
                      _buildCouponsTab(),
                      _buildCouponList(),
                      _buildPendingApprovalTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        bottomNavigationBar: Container(
          height: 112,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 18),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, -2),
                spreadRadius: 0,
              )
            ],
          ),
          child: Center(
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CreateRequestScreen()),
                );
              },
              child: Container(
                width: 344,
                height: 49,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(80),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "Create Request",
                  style: TextStyle(
                    color: Color(0xFF545454),
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequestsTab() {
    List<Map<String, dynamic>> filteredRequests = requestsReceived.where((request) {
      final shopName = (request["requested_by_vendor"] ?? "").toString().toLowerCase();
      final status = (request["status"] ?? "").toString().toLowerCase();

      final matchesSearch = shopName.contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedStatusFilter == 'all' || status == _selectedStatusFilter.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();

    // Show "No requests made yet" if original list is empty and not loading more
    if (requestsReceived.isEmpty && !isLoadingMore) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          Text(
            "No requests made yet",
            style: TextStyle(color: AppColors.yellowHead, fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      );
    }

    // Show "No data found" if filtered list is empty and not loading more
    if (filteredRequests.isEmpty && !isLoadingMore) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          Text(
            "No data found",
            style: TextStyle(color: AppColors.yellowHead.withOpacity(0.7), fontSize: 16, fontStyle: FontStyle.italic),
          ),
        ],
      );
    }

    // Show list of filtered requests (with loading indicator if loading more)
    return ListView.builder(
      controller: _requestsReceivedController,
      padding: const EdgeInsets.all(10),
      itemCount: filteredRequests.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == filteredRequests.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFB27B2B)),
            ),
          );
        }

        Map<String, dynamic> request = filteredRequests[index];
        String status = request["status"]?.toLowerCase() ?? "pending";

        bool isApproved = status == "approved";
        bool isRejected = status == "rejected";

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          width: double.infinity,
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
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x5BA57100),
                blurRadius: 0,
                offset: Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Shop Name: ${request["requested_by_vendor"] ?? "Unknown Shop"}",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  "Coupon Code: ${request["code"] ?? "N/A"}",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Status: ',
                        style: TextStyle(
                          color: Color(0xFFE6E6E6),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(
                        text: request["status"] ?? "N/A",
                        style: const TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "Requested At: ${request["requested_at"] ?? "N/A"}",
                  style: TextStyle(
                    color: const Color(0xFF999999),
                    fontSize: 12,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isRejected)
                  Text(
                    "Rejection Reason: ${request["rejection_reason"] ?? "N/A"}",
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                const SizedBox(height: 13),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (isApproved)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: Colors.green, width: 2),
                        ),
                        child: const Text(
                          "Approved",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else if (!isRejected)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () async {
                              String vendorId = "";
                              SharedPreferences prefs = await SharedPreferences.getInstance();
                              vendorId = prefs.getString('vendor_id') ?? "";

                              if (vendorId.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Vendor ID not found. Please log in again.')),
                                );
                                return;
                              }

                              int approvalId = request["id"];

                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                ),
                                builder: (context) {
                                  return BottomPopContent(approvalId: approvalId);
                                },
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFB27B2B),
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            ),
                            child: const Text(
                              "Accept",
                              style: TextStyle(color: Colors.green),
                            ),
                          ),

                          SizedBox(width: 70,),
                          OutlinedButton(
                            onPressed: () {
                              int approvalId = request["id"];

                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                ),
                                builder: (context) {
                                  return RejectReasonBottomSheet(
                                    approvalId: approvalId,
                                    onReject: (reason) {
                                      setState(() {
                                        requestsReceived[index]["status"] = "rejected";
                                        requestsReceived[index]["rejection_reason"] = reason;
                                      });
                                    },
                                  );
                                },
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFB27B2B),
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            ),
                            child: const Text(
                              "Reject",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    if (isRejected)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: Colors.red, width: 2),
                        ),
                        child: const Text(
                          "Rejected",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
    // Filtered list based on search and status filter (case insensitive)
    List<Map<String, dynamic>> filteredRequests = myRequests.where((request) {
      final shopName = (request["approved_by_vendor"] ?? "").toString().toLowerCase();
      final status = (request["status"] ?? "").toString().toLowerCase();

      final matchesSearch = shopName.contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedStatusFilter == 'all' || status == _selectedStatusFilter.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();

    // Show "No requests sent yet" if original list is empty
    if (myRequests.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          Text(
            "No requests sent yet",
            style: TextStyle(color: AppColors.yellowHead, fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      );
    }

    // Show "No data found" if search/filter returns no results
    if (filteredRequests.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No data found",
            style: TextStyle(color: AppColors.yellowHead, fontSize: 16, fontStyle: FontStyle.italic),
          ),
        ],
      );
    }

    // Show filtered requests list
    return ListView.builder(
      controller: _myRequestsController,
      padding: const EdgeInsets.all(10),
      itemCount: filteredRequests.length,
      itemBuilder: (context, index) {
        final request = filteredRequests[index];
        String status = (request["status"] ?? "Pending").toString().toLowerCase();
        Color statusColor;

        if (status == "approved") {
          statusColor = Colors.green;
        } else if (status == "rejected") {
          statusColor = Colors.red;
        } else {
          statusColor = Colors.orange; // Pending or other statuses
        }

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          width: double.infinity,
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
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x5BA57100),
                blurRadius: 0,
                offset: Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Shop Name: ${request["approved_by_vendor"] ?? "N/A"}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                    Text(
                      "Requested At",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Coupon Code: ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: request["code"] ?? "N/A",
                            style: TextStyle(
                              color: const Color(0xFFFEEB89),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "${request["requested_at"] ?? "N/A"}",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Status: ',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          TextSpan(
                            text: status,
                            style: TextStyle(
                              fontSize: 16,
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (status == "rejected")
                  Text(
                    "Rejection Reason: ${request["rejection_reason"] ?? "N/A"}",
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => cancelInviteForRequest(myRequests.indexOf(request)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        width: 2,
                        color: Color(0xFFB27B2B),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      foregroundColor: Colors.red,
                    ),
                    child: const Text("Cancel", textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCouponsTab() {
    // Filter runningOtherVendors locally by shop name (case insensitive)
    final filteredVendors = runningOtherVendors.where((vendor) {
      final shopName = (vendor["original_vendor_name"] ?? "").toString().toLowerCase();
      return shopName.contains(_searchQuery.toLowerCase());
    }).toList();

    if (runningOtherVendors.isEmpty) {
      // No coupons at all
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No Accepted Requests Yet",
            style: TextStyle(color: Colors.white),
          ),
        ],
      );
    } else if (filteredVendors.isEmpty) {
      // Coupons exist but none matched the search query
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No data found",
            style: TextStyle(
              color: AppColors.yellowHead,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    // Show filtered list
    return ListView.builder(
      controller:_runningCouponsController,
      padding: const EdgeInsets.all(10),
      itemCount: filteredVendors.length,
      itemBuilder: (context, index) {
        final vendor = filteredVendors[index];
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          width: double.infinity,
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
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x5BA57100),
                blurRadius: 0,
                offset: Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Shop Name: ${vendor["original_vendor_name"] ?? "N/A"}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                    Text(
                      "Expiry Date",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Coupon Code: ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: " ${vendor["code"]}",
                            style: TextStyle(
                              color: const Color(0xFFFEEB89),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "${vendor["expiry_date"] ?? "N/A"}",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Available Coupons : ${vendor["available_coupons"]}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "${vendor["discount_value"]} Rs",
                          style: TextStyle(
                            color: const Color(0xFF03B60C),
                            fontSize: 20,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          "Discount",
                          style: TextStyle(
                            color: const Color(0xFFE6E6E6),
                            fontSize: 12,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed:(){
                      cancelInviteForRequest(runningOtherVendors.indexOf(vendor));
                      setState(() {
                        // Remove from both lists
                        runningOtherVendors.removeAt(index);
                        if (index < runningOtherVendors.length) {
                          runningOtherVendors.removeAt(index);
                        }
                      });
                      },
                    // onPressed: () => ,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        width: 2,
                        color: Color(0xFFB27B2B),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      foregroundColor: Colors.red,
                    ),
                    child: const Text("Cancel", textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCouponList() {
    final filteredCoupons = runningCoupons.where((coupon) {
      final int index = runningCoupons.indexOf(coupon);
      final vendorName = (index < runningCoupons.length
          ? runningCoupons[index]["original_vendor_name"] ?? ""
          : "")
          .toString()
          .toLowerCase();
      return vendorName.contains(_searchQuery.toLowerCase());
    }).toList();

    if (runningCoupons.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No Coupons Active yet",
            style: TextStyle(color: Colors.white),
          ),
        ],
      );
    } else if (filteredCoupons.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No data found",
            style: TextStyle(
              color: AppColors.yellowHead,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller:_myActiveCouponsController,
      padding: const EdgeInsets.all(10),
      itemCount: filteredCoupons.length,
      itemBuilder: (context, index) {
        final coupon = filteredCoupons[index];
        String id = coupon["id"].toString();

        final vendorIndex = runningCoupons.indexOf(coupon);
        final vendorName = vendorIndex < runningCoupons.length
            ? runningCoupons[vendorIndex]["original_vendor_name"] ?? "N/A"
            : "N/A";

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          width: double.infinity,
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
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x5BA57100),
                blurRadius: 0,
                offset: Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Shop Name: ${index < runningCoupons.length ? runningCoupons[index]["original_vendor_name"] ?? "N/A" : "N/A"}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                    Text(
                      "Expiry Date",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Coupon Code: ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: " ${runningCoupons[index]["code"]}",
                            style: TextStyle(
                              color: const Color(0xFFFEEB89),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "${runningCoupons[index]["expiry_date"] ?? "N/A"}",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Available Coupons : ${runningCoupons[index]["available_coupons"]}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "${runningCoupons[index]["discount_value"]}%",
                          style: TextStyle(
                            color: const Color(0xFF03B60C),
                            fontSize: 20,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          "Discount",
                          style: TextStyle(
                            color: const Color(0xFFE6E6E6),
                            fontSize: 12,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  "Discount value  : ${runningCoupons[index]["discount_value"]}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 154,
                      height: 38,
                      decoration: ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(width: 2, color: Color(0xFFB27B2B)),
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: TextButton(
                        onPressed: _isInviteProcessing
                            ? null
                            : () async {
                          setState(() => _isInviteProcessing = true);
                          try {
                            List<dynamic>? vendors = await fetchNearbyVendors(context);
                            if (vendors != null && vendors.isNotEmpty) {
                              if (mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VendorListScreen(
                                      vendors: vendors,
                                      couponCode: id,
                                    ),
                                  ),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("No vendors found.")),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Something went wrong.")),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isInviteProcessing = false);
                            }
                          }
                        },
                        child: Text(
                          "Invite Merchants",
                          style: TextStyle(
                            color: _isInviteProcessing ? Colors.grey : Colors.green,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 154,
                      height: 38,
                      decoration: ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(width: 2, color: Color(0xFFB27B2B)),
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: TextButton(
                        onPressed: () async {
                          final couponId = coupon['id'].toString();
                          final success = await deleteCoupon(couponId);

                          if (success) {
                            setState(() {
                              // Remove from both lists
                              runningCoupons.removeAt(index);
                              if (index < runningCoupons.length) {
                                runningCoupons.removeAt(index);
                              }
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Coupon deleted successfully')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to delete coupon')),
                            );
                          }
                        },
                        child: const Text(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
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

  Widget _buildPendingApprovalTab() {

    final filteredPendingCoupons = pendingCoupons.where((coupon) {
      final int index = pendingCoupons.indexOf(coupon);
      final vendorName = (index < pendingCoupons.length
          ? pendingCoupons[index]["original_vendor_name"] ?? ""
          : "")
          .toString()
          .toLowerCase();
      return vendorName.contains(_searchQuery.toLowerCase());
    }).toList();

    if (pendingCoupons.isEmpty) {
      // No pending coupons at all
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No Pending Coupons yet",
            style: TextStyle(color: Colors.white),
          ),
        ],
      );
    } else if (filteredPendingCoupons.isEmpty) {
      // Pending coupons exist but none matched the filter
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
          ),
          const SizedBox(height: 10),
          const Text(
            "No data found",
            style: TextStyle(
              color: AppColors.yellowHead,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    // Show filtered list
    return ListView.builder(
      controller:_pendingApprovalController,
      padding: const EdgeInsets.all(10),
      itemCount: filteredPendingCoupons.length,
      itemBuilder: (context, index) {
        final coupon = filteredPendingCoupons[index];

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          width: double.infinity,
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
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x5BA57100),
                blurRadius: 0,
                offset: Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Expiry Date",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Coupon Code: ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: " ${coupon["code"]}",
                            style: TextStyle(
                              color: const Color(0xFFFEEB89),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      "${coupon["expiry_date"] ?? "N/A"}",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Available Coupons : ${coupon["available_coupons"]}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "${coupon["discount_percentage"]} %",
                          style: TextStyle(
                            color: const Color(0xFF03B60C),
                            fontSize: 20,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          "Discount",
                          style: TextStyle(
                            color: const Color(0xFFE6E6E6),
                            fontSize: 12,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                Text(
                  "Discount value  : ${coupon["discount_value"]}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      final couponId = coupon['id'].toString();
                      final success = await deleteCoupon(couponId);

                      if (success) {
                        setState(() {
                          // Remove the coupon from both lists
                          int originalIndex = pendingCoupons.indexOf(coupon);
                          pendingCoupons.removeAt(originalIndex);
                          if (originalIndex < pendingCoupons.length) {
                            pendingCoupons.removeAt(originalIndex);
                          }
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Coupon deleted successfully')),
                        );
                      } else {

                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        width: 2,
                        color: Color(0xFFB27B2B),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      foregroundColor: Colors.red,
                    ),
                    child: const Text("Cancel", textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }




}


