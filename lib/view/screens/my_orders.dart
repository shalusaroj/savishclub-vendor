import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/order_details.dart';
import 'package:shared_preferences/shared_preferences.dart';


class MyOrder extends StatefulWidget {
  const MyOrder({Key? key}) : super(key: key);

  @override
  State<MyOrder> createState() => _MyOrderState();
}

class _MyOrderState extends State<MyOrder> {
  TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> orders = [];
  List<Map<String, dynamic>> filteredOrders = [];
  bool isLoading = true;

  String selectedStatus = "All";

  final List<String> orderStatuses = [
    "All",
    "Shipped",
    "Confirmed",
    "Cancelled",
    "Pending",
    "Delivered",
    "Offline",
  ];

  @override
  void initState() {
    super.initState();
    fetchVendorOrders();
  }

  Future<void> fetchVendorOrders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/getVendorOrders.php?vendorId=$vendorId');

    try {
      final response = await http.get(url);

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.containsKey('orders') && data['orders'] is List) {
          List<Map<String, dynamic>> fetchedOrders =
          List<Map<String, dynamic>>.from(data['orders']);

          // Remove duplicate order IDs
          Set<String> uniqueOrderIds = {};
          List<Map<String, dynamic>> uniqueOrders = [];

          for (var order in fetchedOrders) {
            String orderId = order['orderid'].toString();
            if (!uniqueOrderIds.contains(orderId)) {
              uniqueOrderIds.add(orderId);
              uniqueOrders.add(order);
            }
          }

          setState(() {
            orders = uniqueOrders;
            filteredOrders = orders;
            isLoading = false;
          });
        }
      } else {
        print("Failed to load vendor orders: ${response.statusCode}");
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterOrders() {
    if (selectedStatus == "All") {
      setState(() {
        filteredOrders = orders;
      });
    } else {
      setState(() {
        filteredOrders = orders
            .where((order) =>
        order['status'].toString().toLowerCase() ==
            selectedStatus.toLowerCase())
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "My Orders",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: DropdownButton<String>(
              dropdownColor: Colors.black,
              value: selectedStatus,
              icon: Icon(Icons.filter_list, color: Colors.white),
              style: TextStyle(color: Colors.white),
              underline: Container(),
              onChanged: (String? newValue) {
                setState(() {
                  selectedStatus = newValue!;
                  filterOrders();
                });
              },
              items: orderStatuses.map<DropdownMenuItem<String>>((String status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status, style: TextStyle(color: Colors.white)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 10),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredOrders.isEmpty
                ? Center(
              child: Text(
                "No orders found",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) {
                final order = filteredOrders[index];

                Color containerColor;
                String orderStatus = order['status'].toString().toLowerCase();

                switch (orderStatus) {
                  case 'pending':
                    containerColor = Color(0xFFFFF59D); // Light Yellow
                    break;
                  case 'shipped':
                    containerColor = Color(0xFF90CAF9); // Light Blue
                    break;
                  case 'delivered':
                    containerColor = Color(0xFFA5D6A7); // Light Green
                    break;
                  case 'cancelled':
                  case 'canceled':
                  case 'cancel':
                    containerColor = Color(0xFFD32F2F); // Red
                    break;
                  default:
                    containerColor = Color(0xFFE0E0E0); // Gray
                }

                return Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                      decoration: BoxDecoration(
                        color: containerColor,
                        borderRadius: BorderRadius.circular(8.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 6,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              String orderId = order['orderid'].toString();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderDetailsScreen(orderId: orderId),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(left: 25.0, top: 6, bottom: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Order on ${order['datetime']} ",
                                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black54)),
                                      Text("Order ID: ${order['orderid']}",
                                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black54)),
                                      SizedBox(height: 4),
                                      Text("Payment: ${order['amount']} रु",
                                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black54)),
                                      Text("Status: ${order['status']}",
                                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black54)),
                                    ],
                                  ),
                                  SizedBox(width: 50),
                                  Icon(Icons.arrow_forward_ios_outlined, color: Colors.black54),
                                ],
                              ),
                            ),
                          ),
                          Divider(thickness: 2.2, color: Colors.grey[100]),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
