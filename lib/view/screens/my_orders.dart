import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/DateRangeDropdownMenu.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/SearchFieldWidget.dart';
import '../../widgets/StatusDropdownMenu.dart';
import '../../widgets/coloors.dart';
import '../screens/order_details.dart';
import 'helper/hasInternetConnection.dart';

class MyOrder extends StatefulWidget {
  const MyOrder({Key? key}) : super(key: key);

  @override
  State<MyOrder> createState() => _MyOrderState();
}

class _MyOrderState extends State<MyOrder> {
  final TextEditingController SearchController = TextEditingController();
  List<Map<String, dynamic>> orders = [];
  List<Map<String, dynamic>> filteredOrders = [];
  bool isLoading = true;

  String selectedStatus = "All";
  String selectedDateRange = "All";
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    fetchVendorOrders();
  }

  Future<void> fetchVendorOrders() async {
    // 🔌 Check internet connection
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close the NoInternetScreen
                fetchVendorOrders();    // Retry fetching orders
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      return;
    }

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/getVendorOrders.php?vendorId=$vendorId');
    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        print("✅ API Response: ${response.body}"); // 👈 Log the response body

        final data = json.decode(response.body);

        if (data.containsKey('orders') && data['orders'] is List) {
          List<Map<String, dynamic>> fetchedOrders =
          List<Map<String, dynamic>>.from(data['orders']);

          // Remove duplicate orders
          Set<String> uniqueOrderIds = {};
          List<Map<String, dynamic>> uniqueOrders = [];

          for (var order in fetchedOrders) {
            String orderId = order['orderid'].toString();
            if (!uniqueOrderIds.contains(orderId)) {
              uniqueOrderIds.add(orderId);
              uniqueOrders.add(order);
            }
          }

          if (mounted) {
            setState(() {
              orders = uniqueOrders;
              filteredOrders = orders;
              isLoading = false;
            });
          }
        }
      } else {
        print("❌ API Error: ${response.statusCode}");
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print("❗ Exception: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void filterOrders() {
    setState(() {
      filteredOrders = orders.where((order) {
        final matchesStatus = selectedStatus == "All" ||
            order['status'].toString().toLowerCase() ==
                selectedStatus.toLowerCase();

        final matchesSearch = order['orderid']
            .toString()
            .toLowerCase()
            .contains(searchQuery.toLowerCase());

        final matchesDate = _isOrderInSelectedDateRange(order['datetime']);

        return matchesStatus && matchesSearch && matchesDate;
      }).toList();
    });
  }

  bool _isOrderInSelectedDateRange(String dateTimeString) {
    if (selectedDateRange == "All") return true;

    try {
      final orderDate = DateTime.parse(dateTimeString);
      final now = DateTime.now();

      if (selectedDateRange == "Today") {
        return orderDate.year == now.year &&
            orderDate.month == now.month &&
            orderDate.day == now.day;
      } else if (selectedDateRange == "Last 7 Days") {
        return orderDate.isAfter(now.subtract(Duration(days: 7)));
      } else if (selectedDateRange == "Last 30 Days") {
        return orderDate.isAfter(now.subtract(Duration(days: 30)));
      } else if (selectedDateRange == "Last 2 Months") {
        final twoMonthsAgo = DateTime(now.year, now.month - 2, now.day);
        return orderDate.isAfter(twoMonthsAgo);
      }
    } catch (e) {
      print("Date parsing error: $e");
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            const Center(
              child: Text(
                'My orders',
                style: TextStyle(
                  color: Color(0xFFFEEB89),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 30),
            SearchFieldWidget(
              controller: SearchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                  filterOrders();
                });
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: StatusDropdownMenu(
                    onStatusChanged: (status) {
                      setState(() {
                        selectedStatus = status;
                        filterOrders();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DateRangeDropdownMenu(
                    onDateRangeChanged: (range) {
                      setState(() {
                        selectedDateRange = range;
                        filterOrders();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isLoading
                  ?  Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
                  : filteredOrders.isEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 185,
                      height: 185,
                      child: Image.asset("assets/images/nodata.png"),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "No orders found",
                      style:
                      TextStyle(fontSize: 16, color: AppColors.yellowHead),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = filteredOrders[index];
                  Color containerColor;
                  String orderStatus =
                  order['status'].toString().toLowerCase();

                  switch (orderStatus) {
                    case 'pending':
                      containerColor = Color(0xFFFFF59D);
                      break;
                    case 'shipped':
                      containerColor = Color(0xFF90CAF9);
                      break;
                    case 'delivered':
                      containerColor = Colors.green;
                      break;
                    case 'cancelled':
                    case 'canceled':
                    case 'cancel':
                      containerColor = Color(0xFFD32F2F);
                      break;
                    default:
                      containerColor = Color(0xFFE0E0E0);
                  }

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    decoration: ShapeDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment(0.50, -1.64),
                        end: Alignment(0.50, 1.00),
                        colors: [
                          AppColors.charcoal,
                          Color(0x19676767)
                        ],
                      ),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                            width: 0.6, color: AppColors.yellowHead),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        String orderId = order['orderid'].toString();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OrderDetailsScreen(orderId: orderId),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text("ID: ${order['orderid']}",
                                style: const TextStyle(
                                  color: Color(0xFFE6E6E6),
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                )),
                            Text("Date: ${order['datetime']}",
                                style: const TextStyle(
                                  color: Color(0xFF999999),
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                )),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text("${order['grandTotal']} रु",
                                    style: const TextStyle(
                                      color: Color(0xFFFEEB89),
                                      fontSize: 20,
                                      fontFamily: 'Urbanist',
                                      fontWeight: FontWeight.w700,
                                    )),
                                Container(
                                  width: 108,
                                  height: 25,
                                  decoration: ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                      side: BorderSide(
                                          width: 1,
                                          color: containerColor),
                                      borderRadius:
                                      BorderRadius.circular(60),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(order['status'],
                                        style: TextStyle(
                                          color: containerColor,
                                          fontSize: 14,
                                          fontFamily: 'Urbanist',
                                          fontWeight: FontWeight.w500,
                                        )),
                                  ),
                                ),
                              ],
                            ),
                          ],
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
    );
  }

  @override
  void dispose() {
    SearchController.dispose();
    super.dispose();
  }
}
