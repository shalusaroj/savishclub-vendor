import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:savishclub_vendor/view/screens/add_contact_screen.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';


class KhataBookScreen extends StatefulWidget {
  @override
  _KhataBookScreenState createState() => _KhataBookScreenState();
}


class _KhataBookScreenState extends State<KhataBookScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> customers = [];
  List<dynamic> suppliers = [];
  String searchQuery = "";
  bool isLoading = true; // New state variable to handle loading
  double totalReceive = 0.0;
  double totalDue = 0.0;






  @override
  void initState() {
    super.initState();
    fetchVendorData();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  String timeAgo(String dateTimeString) {
    final DateTime dateTime = DateTime.parse(dateTimeString);
    final Duration difference = DateTime.now().difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('dd MMM yyyy').format(dateTime);
    }
  }

  Future<void> fetchVendorData() async {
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

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/khatabook.php?vendor_id=$vendorId');
    final headers = {'Content-Type': 'application/json'};

    print('Fetching vendor data from: $url');

    try {
      final response = await http.get(url, headers: headers);
      print('Response status code: ${response.statusCode}');

      // Logging the full response body
      print('Response body (full): ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Decoded data: $data');

        setState(() {
          customers = data['customers'] ?? [];
          suppliers = data['suppliers'] ?? [];
          totalReceive = (data['total_receive'] ?? 0).toDouble();
          totalDue = (data['total_due'] ?? 0).toDouble();
          isLoading = false; // Stop loading after data is fetched
        });

      } else {
        print('Failed to load data. Status code: ${response.statusCode}');
        setState(() {
          isLoading = false; // Stop loading even if there's an error
        });
      }
    } catch (e) {
      print('Error occurred: $e');
      setState(() {
        isLoading = false; // Stop loading on exception
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        tabController: _tabController,
        totalReceive: totalReceive,
        totalDue: totalDue,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator()) // Show loader while fetching data
          :

      Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(10),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
              ),
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                customers.isNotEmpty ? buildListView(customers) : EmptyStateWidget(
                  imagePath: 'assets/images/khata.png',
                  message: 'Add Customer & Collect Payment faster',
                ),
                suppliers.isNotEmpty ? buildListView(suppliers) : EmptyStateWidget(
                  imagePath: 'assets/images/AddSupplier.png',
                  message: 'Add Suppliers & Manage Your Purchases',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomBar(tabController: _tabController),
    );
  }

  Widget buildListView(List<dynamic> data) {
    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final item = data[index];
        final String name = item['name'] ?? 'Unknown';
        final int userId = item['user_id'] ?? 0;  // Get user_id from data

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SingleCusSupScreen(userId: userId.toString()), // Convert int to String
              ),
            );
          },
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                SizedBox(height: 8),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.black12,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: TextStyle(color: Colors.blueGrey, fontSize: 14),
                    ),
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name),
                      Text(
                        timeAgo(item['created_at'] ?? ''),
                        style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                  trailing: Column(
                    children: [
                      Text(
                        '₹${item['amount'] ?? 'No contact'}',
                        style: TextStyle(color: Color(0xffd12232), fontSize: 16),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "REMIND",
                            style: TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.w400),
                          ),
                          SizedBox(width: 2),
                          Icon(Icons.arrow_forward_ios_outlined, size: 10, color: Colors.blue),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(
                  thickness: 1.3,
                  color: Colors.grey[100],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TabController tabController;
  final double totalReceive;
  final double totalDue;

  const CustomAppBar({
    Key? key,
    required this.tabController,
    required this.totalReceive,
    required this.totalDue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.black,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, size: 21, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Row(
        children: [
          Text(
            'Khata Book',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          SizedBox(width: 15),
          Icon(Icons.edit, size: 17, color: Colors.white),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(100.0),
        child: Column(
          children: [
            CustomTabBar(tabController: tabController),
            SummaryCard(totalReceive: totalReceive, totalDue: totalDue),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(140.0);
}



class CustomTabBar extends StatelessWidget {
  final TabController tabController;

  CustomTabBar({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Theme(
        data: ThemeData(
          tabBarTheme: TabBarTheme(
            dividerColor: Colors.transparent,
          ),
        ),
        child: TabBar(
          controller: tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          indicator: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xfff4e108), width: 4.0),
            ),
          ),
          tabs: [
            Padding(
              padding: EdgeInsets.only(right: 20),
              child: Tab(child: Text('CUSTOMERS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
            ),
            Tab(child: Text('SUPPLIERS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final double totalReceive;
  final double totalDue;

  SummaryCard({required this.totalReceive, required this.totalDue});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 8, right: 8, top: 2),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.all(6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            BalanceColumn(
              title: 'You Will Give',
              amount: '₹ ${totalDue.toStringAsFixed(2)}',
              amountColor: Colors.green,
            ),
            Container(height: 40, width: 2, color: Colors.grey),
            BalanceColumn(
              title: 'You Will Get',
              amount: '₹ ${totalReceive.toStringAsFixed(2)}',
              amountColor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}

class BalanceColumn extends StatelessWidget {
  final String title;
  final String amount;
  final Color amountColor;

  BalanceColumn({required this.title, required this.amount, required this.amountColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.black45)),
        SizedBox(height: 5),
        Text(amount, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: amountColor)),
      ],
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final String imagePath;
  final String message;

  EmptyStateWidget({required this.imagePath, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white54,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(imagePath, height: 190, width: 180),
            Text(message, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black45)),
          ],
        ),
      ),
    );
  }
}
/// Custom Bottom Navigation Bar
class CustomBottomBar extends StatelessWidget {
  final TabController tabController;

  CustomBottomBar({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: CircularNotchedRectangle(),
      color: Color(0xffe0eaf4),
      elevation: 10, // ✅ Added elevation for shadow effect
      shadowColor: Colors.black54, // ✅ Custom shadow color
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 25.0, right: 25.0),
            child: Icon(
              Icons.arrow_forward,
              color: Color(0xff084c8a),
              size: 30,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddContactScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: tabController.index == 0 ? Color(0xff8f0529) : Color(0xff084002),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                elevation: 5, // ✅ Button shadow effect
                shadowColor: Colors.black54, // ✅ Shadow color
              ),
              icon: Icon(
                tabController.index == 0 ? Icons.person_add : Icons.group_add,
                color: Colors.white,
              ),
              label: Text(
                tabController.index == 0 ? 'ADD CUSTOMER' : 'ADD SUPPLIER',
                style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          )
        ],
      ),
    );
  }
}