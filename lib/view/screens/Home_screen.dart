import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/transaction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import '../../widgets/Ellipseappbar.dart';
import '../../widgets/NotificationWidget.dart';
import '../../widgets/info_row.dart';
import '../../widgets/status_banner.dart';
import '../../widgets/upload_options_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController responseController = TextEditingController();
  bool showStatusContainer = true;
  bool isEmailVerified = false;
  bool isLoading = true;
  List<int> monthlyOrders = List.filled(6, 0);
  List<String> lastSixMonthLabels = [];
  int documentsCount = 0;
  int productsCount = 0;
  int servicesCount = 0;

  @override
  void initState() {
    super.initState();
    fetchData();
    requestPermissions();
  }

  Future<void> requestPermissions() async {
    PermissionStatus status = await Permission.camera.request();
    if (status != PermissionStatus.granted) {}

    status = await Permission.photos.request();
    if (status != PermissionStatus.granted) {}
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/vendorHome.php?vendorId=$vendorId'),
      );

      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        print('Decoded Response Data: $data');

        if (data == null || !data.containsKey('orders')) {
          print('Invalid API response');
          setState(() {
            isLoading = false;
          });
          return;
        }

        List orders = data['orders'];

        DateTime now = DateTime.now();

        List<DateTime> lastSixMonths = List.generate(6, (index) {
          return DateTime(now.year, now.month - (5 - index), 1);
        });

        List<int> tempOrders = List.filled(6, 0);
        List<String> tempLabels = [];

        Map<String, int> ordersMap = {};
        for (var order in orders) {
          int month = order['month'];
          int year = order['year'];
          int orderCount = order['order_count'];

          String monthKey = "$year-${month.toString().padLeft(2, '0')}";
          ordersMap[monthKey] = orderCount;
        }

        for (int i = 0; i < 6; i++) {
          String monthKey = "${lastSixMonths[i].year}-${lastSixMonths[i].month.toString().padLeft(2, '0')}";
          tempOrders[i] = ordersMap[monthKey] ?? 0;
          tempLabels.add(DateFormat('MMM').format(lastSixMonths[i]));
        }

        if (mounted) {
          setState(() {
            monthlyOrders = tempOrders;
            lastSixMonthLabels = tempLabels;
            documentsCount = data['documents'] ?? 0;
            productsCount = data['products'] ?? 0;
            servicesCount = data['services'] ?? 0;
            String status = data['status'] ?? "";
            responseController.text = status;
            isLoading = false;
            isEmailVerified = data['is_email_verified'] == 1;

            // ✅ Always show at first
            showStatusContainer = true;

            // ✅ Hide after 3s only if verified and status is "active"
            if (isEmailVerified && status.toLowerCase() == "active") {
              Future.delayed(const Duration(seconds: 3), () {
                if (mounted) {
                  setState(() {
                    showStatusContainer = false;
                  });
                }
              });
            }
          });
        }
      } else {
        print('Failed to load data. Status code: ${response.statusCode}');
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error during API request: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void showUploadOptions() => showUploadOptionsModal(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 45,),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hello!',
                        style: TextStyle(
                          color: Color(0xFFE7E7E7),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Urbanist',
                        ),
                      ),
                      Text(
                        getGreeting(),
                        style: const TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Urbanist',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Ellipse icon with custom icon and color
                Ellipseappbar(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: const Color(0xFFFEEB89),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TransactionScreen()), // Replace with your screen
                    );
                  },
                ),

              ],
            ),
            SizedBox(height: 25,),


            if (showStatusContainer)
              StatusBanner(
                status: responseController.text,
                isEmailVerified: isEmailVerified,
              ),

            NotificationWidget(
              title: 'New order is waiting for you',
              icon: Icons.notifications_none,
              iconColor: Color(0xFFFEEB89),
              onTap: () {
                print("Notification tapped!");
              },
            ),
            SizedBox(height: 20,),
            InfoRow(
              documentsCount: documentsCount,
              productsCount: productsCount,
            ),
            SizedBox(height: 40,),


          ],
        ),
      ),
    );
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }
}
