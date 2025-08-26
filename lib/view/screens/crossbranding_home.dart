import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/invitescreen.dart';
import 'package:savishclub_vendor/view/screens/requestscreen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/BottomPopContent.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/RejectReasonBottomSheet.dart';
import '../../widgets/coloors.dart';
import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class CrossBrandingHome extends StatefulWidget {
  final int initialTabIndex;

  const CrossBrandingHome({Key? key, this.initialTabIndex = 0}) : super(key: key);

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
  int currentTabIndex = 0;

  bool isLoading = true;
  int limit = 5;
  int offset = 0;
  bool hasMoreData = true;
  bool isLoadingMore = false;
  String _searchQuery = '';
  String _selectedStatusFilter = 'all';
  bool _isInviteProcessing = false;


  Future<bool> cancelInvite(String approvalId) async {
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
        return true; // ✅ success
      } else {
        print("❌ Failed to cancel invite. Status Code: ${response.statusCode}");
        return false; // ❌ failure
      }
    } catch (error) {
      print("⚠️ Error in cancelInvite API: $error");
      return false; // ❌ failure
    }
  }


  Future<bool> deleteCoupon(String couponId) async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/deleteCoupon.php';

    final Map<String, String> body = {
      'coupon_id': couponId,
    };

    try {
      // 🔍 Log the request body
      print("📤 Sending DELETE request to: $apiUrl");
      print("🧾 Request Body: $body");

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        print("✅ Coupon deleted successfully");
        return true;
      } else {
        print("❌ Failed to delete coupon. Status Code: ${response.statusCode}");
        print("📥 Response Body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("⚠️ Exception occurred while deleting coupon: $e");
      return false;
    }
  }

  Future<void> fetchVendorCoupons({int? newOffset, bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchVendorCoupons(newOffset: newOffset); // Retry with same offset
              },
            ),
          ),
        );
      }
      return;
    }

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

    try {
      final response = await http.get(Uri.parse(apiUrl), headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      });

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
      print("❌ Exception: $error");
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<List<dynamic>?> fetchNearbyVendors(BuildContext context, {bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no internet screen
                fetchNearbyVendors(context); // Retry this method
              },
            ),
          ),
        );
      }
      return null;
    }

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
        return responseData;
      } else {
        print("❌ Failed to fetch data. Status Code: ${response.statusCode}");
        return null;
      }
    } catch (error) {
      print("❌ Error fetching nearby vendors: $error");
      return null;
    }
  }

  Future<void> rejectInvite(BuildContext context, int approvalId, String rejectionReason, int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final String url = 'https://www.savieshclub.com/restapi/vendor/reject_invite.php';
    final Map<String, String> requestBody = {
      'approval_id': approvalId.toString(),
      'approved_by_vendor_id': vendorId,
      'rejection_reason': rejectionReason,
    };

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

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          setState(() {
            requestsReceived[index]["approval_status"] = "rejected";
            requestsReceived[index]["approval_rejection_reason"] = rejectionReason;
          });

          // ✅ Show custom success dialog
          _showDialog(
            context,
            title: "Invite Rejected",
            content: "You have successfully rejected this invite.",
            onOkay: () {
              Navigator.of(context).pop(); // Close BottomSheet after dialog
            },
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'] ?? 'Failed to reject.')),
          );
        }
      }
      else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Server error. Please try again later.")),
        );
      }
    } catch (error) {
      print("❌ Error Rejecting Invite: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong. Try again.")),
      );
    }
  }


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: widget.initialTabIndex);
    currentTabIndex = widget.initialTabIndex;

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          currentTabIndex = _tabController.index;
        });
      }
    });

    offset = 0;
    fetchVendorCoupons(newOffset: 0);

    _requestsReceivedController = ScrollController();
    _myRequestsController = ScrollController();
    _runningCouponsController = ScrollController();
    _pendingApprovalController = ScrollController();
    _myActiveCouponsController = ScrollController();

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
                // Show search and filter only on tabs 0, 1, and 4
                if (currentTabIndex != 3) // Don't show anything on Tab 3
                  Row(
                    children: [
                      // ✅ Show search bar on tabs 0, 1, 2, 4 (not 3)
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

                      const SizedBox(width: 10),

                      // ✅ Show filter only on tabs 0, 1, 4 (not 2, not 3)
                      if (currentTabIndex != 2)
                        Container(
                          width: 47,
                          height: 47,
                          decoration: const ShapeDecoration(
                            color: Color(0xFF303030),
                            shape: OvalBorder(),
                          ),
                          child: PopupMenuButton<String>(
                            color: const Color(0xFF101010),
                            icon: const Icon(Icons.filter_list, color: Color(0xFFB27B2B)),
                            onSelected: (value) {
                              setState(() {
                                _selectedStatusFilter = value;
                              });
                            },
                            itemBuilder: (BuildContext context) => [
                              const PopupMenuItem(value: 'all', child: Text('All', style: TextStyle(color: Color(0xFFB27B2B)))),
                              const PopupMenuItem(value: 'pending', child: Text('Pending', style: TextStyle(color: Color(0xFFB27B2B)))),
                              const PopupMenuItem(value: 'approved', child: Text('Approved', style: TextStyle(color: Color(0xFFB27B2B)))),
                              const PopupMenuItem(value: 'rejected', child: Text('Rejected', style: TextStyle(color: Color(0xFFB27B2B)))),
                            ],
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
                      ?  Center(child: CircularProgressIndicator(color:AppColors.yellowHead))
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
      final status = (request["approval_status"] ?? "").toString().toLowerCase();

      final matchesSearch = shopName.contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedStatusFilter == 'all' || status == _selectedStatusFilter.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();

    filteredRequests.sort((a, b) {
      final aTime = DateTime.tryParse(a["requested_at"] ?? "") ?? DateTime(2000);
      final bTime = DateTime.tryParse(b["requested_at"] ?? "") ?? DateTime(2000);
      return bTime.compareTo(aTime); // ⬅️ Newest first
    });


    bool isZeroOrNull(dynamic value) {
      if (value == null) return true;
      if (value is String) {
        // Trim whitespace and check for common zero string representations
        final trimmedValue = value.trim();
        if (trimmedValue == "0" || trimmedValue == "0.0" || trimmedValue == "0.00") {
          return true;
        }
        // Attempt to parse as double for more general number strings
        try {
          return double.parse(trimmedValue) == 0.0;
        } catch (e) {
          // If parsing fails, it's not a numeric zero string we care about hiding
          return false;
        }
      }
      if (value is num) {
        return value == 0;
      }
      return false; // For other types, don't hide by default
    }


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
        String status = request["approval_status"]?.toLowerCase();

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
                        text: request["approval_status"] ?? "N/A",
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

                if (!isZeroOrNull(request["discount_value"]) || !isZeroOrNull(request["discount_percentage"]))
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!isZeroOrNull(request["discount_value"]))
                        Text(
                          "Discount value  : ₹${request["discount_value"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                      // Placeholder to maintain spacing if discount_value is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space

                      if (!isZeroOrNull(request["discount_percentage"]))
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "${request["discount_percentage"]} %",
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
                        )
                      else
                      // Placeholder to maintain spacing if discount_percentage is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space
                    ],
                  ),


                const SizedBox(height: 10),

                if (!isZeroOrNull(request["discount_type"])) ...[
                  Text(
                    "Discount Type: ${request["discount_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],



                if (!isZeroOrNull(request["value_coupon_type"])) ...[
                  Text(
                    "Value Coupon Type: ${request["value_coupon_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["product_name"])) ...[
                  Text(
                    "Product Name: ${request["product_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["service_name"])) ...[
                  Text(
                    "Service Name: ${request["service_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],


                if (!isZeroOrNull(request["approval_rejection_reason"])) ...[
                  Text(
                    "Rejection Reason: ${request["approval_rejection_reason"]}",
                    style: const TextStyle(
                      color: Color(0xFFC70000),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["original_price"])) ...[
                  Text(
                    "Original Price: ${request["original_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["discounted_price"])) ...[
                  Text(
                    "Discounted Price: ${request["discounted_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["description"])) ...[
                  Text(
                    "Description: ${request["description"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],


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

                              int approvalId = request["approval_id"];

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
                              int approvalId = request["approval_id"];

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
                                    onReject: (rejectionReason) async {
                                      // // 🔄 Update local state
                                      // setState(() {
                                      //   requestsReceived[index]["approval_status"] = "rejected";
                                      //   requestsReceived[index]["rejection_reason"] = reason;
                                      // });

                                      // ✅ Call the API to reject invite
                                      await rejectInvite(context, approvalId, rejectionReason,index);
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
      final status = (request["approval_status"] ?? "").toString().toLowerCase();

      final matchesSearch = shopName.contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedStatusFilter == 'all' || status == _selectedStatusFilter.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();

    bool isZeroOrNull(dynamic value) {
      if (value == null) return true;
      if (value is String) {
        // Trim whitespace and check for common zero string representations
        final trimmedValue = value.trim();
        if (trimmedValue == "0" || trimmedValue == "0.0" || trimmedValue == "0.00") {
          return true;
        }
        // Attempt to parse as double for more general number strings
        try {
          return double.parse(trimmedValue) == 0.0;
        } catch (e) {
          // If parsing fails, it's not a numeric zero string we care about hiding
          return false;
        }
      }
      if (value is num) {
        return value == 0;
      }
      return false; // For other types, don't hide by default
    }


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
        String status = (request["approval_status"]).toString().toLowerCase();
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



                if (!isZeroOrNull(request["discount_value"]) || !isZeroOrNull(request["discount_percentage"]))
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!isZeroOrNull(request["discount_value"]))
                        Text(
                          "Discount value  : ₹${request["discount_value"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                      // Placeholder to maintain spacing if discount_value is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space

                      if (!isZeroOrNull(request["discount_percentage"]))
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "${request["discount_percentage"]} %",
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
                        )
                      else
                      // Placeholder to maintain spacing if discount_percentage is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space
                    ],
                  ),


                const SizedBox(height: 10),

                if (!isZeroOrNull(request["discount_type"])) ...[
                  Text(
                    "Discount Type: ${request["discount_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],



                if (!isZeroOrNull(request["value_coupon_type"])) ...[
                  Text(
                    "Value Coupon Type: ${request["value_coupon_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["product_name"])) ...[
                  Text(
                    "Product Name: ${request["product_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["service_name"])) ...[
                  Text(
                    "Service Name: ${request["service_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],



                if (!isZeroOrNull(request["original_price"])) ...[
                  Text(
                    "Original Price: ${request["original_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["discounted_price"])) ...[
                  Text(
                    "Discounted Price: ${request["discounted_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["description"])) ...[
                  Text(
                    "Description: ${request["description"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(request["approval_rejection_reason"])) ...[
                  Text(
                    "Rejection Reason: ${request["approval_rejection_reason"]}",
                    style: const TextStyle(
                      color: Color(0xFFC70000),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext dialogContext) {
                          return AlertDialog(
                            backgroundColor: Colors.black,
                            title: const Text(
                              "Are you sure?",
                              style: TextStyle(color: AppColors.yellowHead),
                            ),
                            content: const Text(
                              "Do you want to Cancel this coupon?",
                              style: TextStyle(color: Colors.white70),
                            ),
                            actionsAlignment: MainAxisAlignment.center,
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dialogContext).pop(),
                                child: const Text("No", style: TextStyle(color: AppColors.yellowHead)),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.of(dialogContext).pop();

                                  final approvalId = request['approval_id'].toString(); // 🔁 Make sure key name matches your data
                                  final success = await cancelInvite(approvalId);

                                  if (success) {
                                    setState(() {
                                      myRequests.remove(request);
                                    });

                                    _showDialog(
                                      context,
                                      title: 'Deleted',
                                      content: 'The coupon has been Canceled successfully.',
                                      onOkay: () {
                                        // Optional: any additional action after OK press
                                      },
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Failed to delete coupon')),
                                    );
                                  }
                                },
                                child: const Text("Yes", style: TextStyle(color: AppColors.yellowHead)),
                              ),
                            ],
                          );
                        },
                      );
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

  Widget _buildCouponsTab() {
    // Filter runningOtherVendors locally by shop name (case insensitive)
    final filteredVendors = runningOtherVendors.where((vendor) {
      final shopName = (vendor["original_vendor_name"] ?? "").toString().toLowerCase();
      return shopName.contains(_searchQuery.toLowerCase());
    }).toList();

    bool isZeroOrNull(dynamic value) {
      if (value == null) return true;
      if (value is String) {
        // Trim whitespace and check for common zero string representations
        final trimmedValue = value.trim();
        if (trimmedValue == "0" || trimmedValue == "0.0" || trimmedValue == "0.00") {
          return true;
        }
        // Attempt to parse as double for more general number strings
        try {
          return double.parse(trimmedValue) == 0.0;
        } catch (e) {
          // If parsing fails, it's not a numeric zero string we care about hiding
          return false;
        }
      }
      if (value is num) {
        return value == 0;
      }
      return false; // For other types, don't hide by default
    }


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
            style: TextStyle(color: AppColors.yellowHead, fontSize: 18, fontWeight: FontWeight.w600),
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
                      "Coupon Expiry Date",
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
                if (!isZeroOrNull(vendor["discount_value"]) || !isZeroOrNull(vendor["discount_percentage"]))
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!isZeroOrNull(vendor["discount_value"]))
                        Text(
                          "Discount value  : ₹${vendor["discount_value"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                      // Placeholder to maintain spacing if discount_value is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space

                      if (!isZeroOrNull(vendor["discount_percentage"]))
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "${vendor["discount_percentage"]} %",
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
                        )
                      else
                      // Placeholder to maintain spacing if discount_percentage is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space
                    ],
                  ),

                const SizedBox(height: 10),

                if (!isZeroOrNull(vendor["discount_type"])) ...[
                  Text(
                    "Discount Type: ${vendor["discount_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["value_coupon_type"])) ...[
                  Text(
                    "Value Coupon Type: ${vendor["value_coupon_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["product_name"])) ...[
                  Text(
                    "Product Name: ${vendor["product_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["service_name"])) ...[
                  Text(
                    "Service Name: ${vendor["service_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["rejection_reason"])) ...[
                  Text(
                    "Rejection Reason: ${vendor["rejection_reason"]}",
                    style: const TextStyle(
                      color: Color(0xFFC70000),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["original_price"])) ...[
                  Text(
                    "Original Price: ${vendor["original_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["discounted_price"])) ...[
                  Text(
                    "Discounted Price: ${vendor["discounted_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(vendor["description"])) ...[
                  Text(
                    "Description: ${vendor["description"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],
                const SizedBox(height: 20),
                // SizedBox(
                //   width: double.infinity,
                //   child: OutlinedButton(
                //
                //     onPressed: () {
                //       showDialog(
                //         context: context,
                //         builder: (BuildContext dialogContext) {
                //           return AlertDialog(
                //             backgroundColor: Colors.black,
                //             title: const Text(
                //               "Are you sure?",
                //               style: TextStyle(color: AppColors.yellowHead),
                //             ),
                //             content: const Text(
                //               "Do you want to delete this coupon?",
                //               style: TextStyle(color: Colors.white70),
                //             ),
                //             actionsAlignment: MainAxisAlignment.center,
                //             actions: [
                //               TextButton(
                //                 onPressed: () => Navigator.of(dialogContext).pop(),
                //                 child: const Text("No", style: TextStyle(color: AppColors.yellowHead)),
                //               ),
                //               TextButton(
                //                 onPressed: () async {
                //                   Navigator.of(dialogContext).pop();
                //
                //                   final couponId = vendor['id'].toString(); // 🔁 Make sure key name matches your data
                //                   final success = await deleteCoupon(couponId);
                //
                //                   if (success) {
                //                     setState(() {
                //                       runningOtherVendors.remove(vendor);
                //                     });
                //
                //                     _showDialog(
                //                       context,
                //                       title: 'Deleted',
                //                       content: 'The coupon has been deleted successfully.',
                //                       onOkay: () {
                //                         // Optional: any additional action after OK press
                //                       },
                //                     );
                //                   } else {
                //                     ScaffoldMessenger.of(context).showSnackBar(
                //                       const SnackBar(content: Text('Failed to delete coupon')),
                //                     );
                //                   }
                //                 },
                //                 child: const Text("Yes", style: TextStyle(color: AppColors.yellowHead)),
                //               ),
                //             ],
                //           );
                //         },
                //       );
                //     },
                //
                //     // onPressed: () => ,
                //     style: OutlinedButton.styleFrom(
                //       side: const BorderSide(
                //         width: 2,
                //         color: Color(0xFFB27B2B),
                //       ),
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(26),
                //       ),
                //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                //       foregroundColor: Colors.red,
                //     ),
                //     child: const Text("Delete", textAlign: TextAlign.center),
                //   ),
                // ),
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
            style: TextStyle(color: AppColors.yellowHead, fontSize: 18, fontWeight: FontWeight.w600),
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

        bool isZeroOrNull(dynamic value) {
          if (value == null) return true;
          if (value is String) {
            // Trim whitespace and check for common zero string representations
            final trimmedValue = value.trim();
            if (trimmedValue == "0" || trimmedValue == "0.0" || trimmedValue == "0.00") {
              return true;
            }
            // Attempt to parse as double for more general number strings
            try {
              return double.parse(trimmedValue) == 0.0;
            } catch (e) {
              // If parsing fails, it's not a numeric zero string we care about hiding
              return false;
            }
          }
          if (value is num) {
            return value == 0;
          }
          return false; // For other types, don't hide by default
        }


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
                      " Coupon Expiry Date",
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
                if (!isZeroOrNull(coupon["discount_value"]) || !isZeroOrNull(coupon["discount_percentage"]))
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!isZeroOrNull(coupon["discount_value"]))
                        Text(
                          "Discount value  : ₹${coupon["discount_value"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                      // Placeholder to maintain spacing if discount_value is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space

                      if (!isZeroOrNull(coupon["discount_percentage"]))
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
                        )
                      else
                      // Placeholder to maintain spacing if discount_percentage is hidden
                        Expanded(child: Container()), // Use Expanded to correctly fill space
                    ],
                  ),


                const SizedBox(height: 10),

                if (!isZeroOrNull(coupon["discount_type"])) ...[
                  Text(
                    "Discount Type: ${coupon["discount_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["created_by"])) ...[
                  Text(
                    "Created By: ${coupon["created_by"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["value_coupon_type"])) ...[
                  Text(
                    "Value Coupon Type: ${coupon["value_coupon_type"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["product_name"])) ...[
                  Text(
                    "Product Name: ${coupon["product_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["service_name"])) ...[
                  Text(
                    "Service Name: ${coupon["service_name"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["original_price"])) ...[
                  Text(
                    "Original Price: ${coupon["original_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["discounted_price"])) ...[
                  Text(
                    "Discounted Price: ${coupon["discounted_price"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                if (!isZeroOrNull(coupon["description"])) ...[
                  Text(
                    "Description: ${coupon["description"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],

                SizedBox(height: 8,),

                Container(
                  width: double.infinity,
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

                SizedBox(height: 6,),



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

      final status = (coupon["admin_approval_status"] ?? "pending").toString().toLowerCase();
      final matchesSearch = vendorName.contains(_searchQuery.toLowerCase());
      final matchesStatusFilter = _selectedStatusFilter == 'all' || status == _selectedStatusFilter.toLowerCase();

      return matchesSearch && matchesStatusFilter;
    }).toList();


    if (pendingCoupons.isEmpty) {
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
            style: TextStyle(
              color: AppColors.yellowHead,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    } else if (filteredPendingCoupons.isEmpty) {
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

    bool isZeroOrNull(dynamic value) {
      if (value == null) return true;
      if (value is String) {
        final trimmedValue = value.trim();
        if (trimmedValue == "0" || trimmedValue == "0.0" || trimmedValue == "0.00") return true;
        try {
          return double.parse(trimmedValue) == 0.0;
        } catch (_) {
          return false;
        }
      }
      if (value is num) return value == 0;
      return false;
    }

    return ListView.builder(
      controller: _pendingApprovalController,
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
              side: const BorderSide(width: 0.5, color: Color(0x5BD4AD55)),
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
                // Coupon Header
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
                            text: " ${coupon["code"]}",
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
                      "Coupons Expiry Date",
                      style: const TextStyle(
                        color: Color(0xFF999999),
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
                    Text(
                      "${coupon["expiry_date"] ?? ""}",
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                if (!isZeroOrNull(coupon["discount_value"]) || !isZeroOrNull(coupon["discount_percentage"]))
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!isZeroOrNull(coupon["discount_value"]))
                        Text(
                          "Discount value  : ₹${coupon["discount_value"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                        Expanded(child: Container()),

                      if (!isZeroOrNull(coupon["discount_percentage"]))
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "${coupon["discount_percentage"]} %",
                              style: const TextStyle(
                                color: Color(0xFF03B60C),
                                fontSize: 20,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Text(
                              "Discount",
                              style: TextStyle(
                                color: Color(0xFFE6E6E6),
                                fontSize: 12,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      else
                        Expanded(child: Container()),
                    ],
                  ),

                const SizedBox(height: 10),

                if (!isZeroOrNull(coupon["discount_type"]))
                  Row(
                    children: [
                      Text("Discount Type: ${coupon["discount_type"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                    ],
                  ),
                if (!isZeroOrNull(coupon["created_by"]))
                  Text("distribution_expiry_date: ${coupon["distribution_expiry_date"]}", style: const TextStyle(color: Colors.grey, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                if (!isZeroOrNull(coupon["vendor_shop_name"]))
                  Text("Vendor Shop: ${coupon["vendor_shop_name"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                if (!isZeroOrNull(coupon["value_coupon_type"]))
                  Text("Value Coupon Type: ${coupon["value_coupon_type"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                if (!isZeroOrNull(coupon["product_name"]))
                  Text("Product Name: ${coupon["product_name"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                if (!isZeroOrNull(coupon["service_name"]))
                  Text("Service Name: ${coupon["service_name"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),

                if (!isZeroOrNull(coupon["admin_approval_status"])) ...[
                      () {
                    final status = (coupon["admin_approval_status"]).toString().toLowerCase();
                    Color statusColor;
                    if (status == "approved") {
                      statusColor = Colors.green;
                    } else if (status == "rejected") {
                      statusColor = Colors.red;
                    } else {
                      statusColor = Colors.orange;
                    }

                    return Text(
                      "Admin Approval Status: ${status[0].toUpperCase()}${status.substring(1)}",
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }(),
                ],

                if (!isZeroOrNull(coupon["rejection_reason"]))
                  Text("Rejection Reason: ${coupon["rejection_reason"]}", style: const TextStyle(color: Color(0xFFC70000), fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),

                if (!isZeroOrNull(coupon["original_price"]))
                  Text("Original Price: ${coupon["original_price"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),

                if (!isZeroOrNull(coupon["discounted_price"]))
                  Text("Discounted Price: ${coupon["discounted_price"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),

                if (!isZeroOrNull(coupon["description"]))
                  Text("Description: ${coupon["description"]}", style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext dialogContext) {
                          return AlertDialog(
                            backgroundColor: Colors.black,
                            title: const Text(
                              "Are you sure?",
                              style: TextStyle(color: AppColors.yellowHead),
                            ),
                            content: const Text(
                              "Do you want to delete this coupon?",
                              style: TextStyle(color: Colors.white70),
                            ),
                            actionsAlignment: MainAxisAlignment.center,
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dialogContext).pop(),
                                child: const Text("No", style: TextStyle(color: AppColors.yellowHead)),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.of(dialogContext).pop();

                                  final couponId = coupon['id'].toString();
                                  final success = await deleteCoupon(couponId);

                                  if (success) {
                                    setState(() {
                                      pendingCoupons.remove(coupon);
                                    });

                                    _showDialog(
                                      context,
                                      title: 'Deleted',
                                      content: 'The coupon has been deleted successfully.',
                                      onOkay: () {
                                        // Optional: any additional action after OK press
                                      },
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Failed to delete coupon')),
                                    );
                                  }
                                },
                                child: const Text("Yes", style: TextStyle(color: AppColors.yellowHead)),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(width: 2, color: Color(0xFFB27B2B)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      foregroundColor: Colors.red,
                    ),
                    child: const Text("Delete", textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDialog(BuildContext context, {required String title, required String content, VoidCallback? onOkay}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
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
                shadows: const [BoxShadow(color: Color(0x3F000000), blurRadius: 4, offset: Offset(0, 4))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 60, color: Color(0xFFFEEB89)),
                  const SizedBox(height: 10),
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(content, style: const TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }





}


