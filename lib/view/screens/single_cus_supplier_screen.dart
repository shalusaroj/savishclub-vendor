import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/add_amount.dart';
import 'package:savishclub_vendor/view/screens/khatabook_details.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart'; // ✅ Added permission handler
import 'package:http/http.dart' as http;

import 'cus_supp_profile _screen.dart';





class SingleCusSupScreen extends StatefulWidget {
  final String userId; // ✅ New parameter


  // Constructor to receive the data
  SingleCusSupScreen({
    required this.userId, // ✅ Receive userId

  });

  @override
  _SingleCusSupScreenState createState() => _SingleCusSupScreenState();
}

class _SingleCusSupScreenState extends State<SingleCusSupScreen> with SingleTickerProviderStateMixin {
  TextEditingController _nameController = TextEditingController();
  late AnimationController _controller;
  late Animation<double> _animation;
  List<dynamic> _transactions = [];
  Map<String, dynamic>? _userData;
  bool _isLoading = false; // Add this as a state variable



  @override
  void initState() {
    super.initState();
    _fetchTransaction();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }


  Future<void> _fetchTransaction() async {
    setState(() {
      _isLoading = true; // Show loader before fetching data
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
        _isLoading = false; // Hide loader if there's an issue
      });
      return;
    }

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/khatabookTransections.php?vendor_id=$vendorId&user_id=${widget.userId}');

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        setState(() {
          _userData = responseData['user']; // Store user data
          _transactions = responseData['transactions'] ?? [];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch transaction")),
        );
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred")),
      );
    } finally {
      setState(() {
        _isLoading = false; // Hide loader after fetching data
      });
    }
  }
  String _formatDateTime(String dateTime) {
    DateTime parsedDate = DateTime.parse(dateTime);
    String formattedDate = "${parsedDate.day} ${_getMonth(parsedDate.month)} ${parsedDate.year.toString().substring(2)}";
    String formattedTime = "${parsedDate.hour % 12 == 0 ? 12 : parsedDate.hour % 12}:${parsedDate.minute.toString().padLeft(2, '0')} ${parsedDate.hour >= 12 ? 'PM' : 'AM'}";
    return "$formattedDate, $formattedTime";
  }

  String _getMonth(int month) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return months[month - 1];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  Future<List<double>> _calculateBalances() async {
    List<double> balances = List.filled(_transactions.length, 0.0);
    double balance = 0.0;

    // Traverse from bottom to top (oldest to newest)
    for (int i = _transactions.length - 1; i >= 0; i--) {
      bool isPaid = _transactions[i]['transaction_type'] == 'paid';
      double amount = double.parse(_transactions[i]['amount']);

      // Apply correct formula
      balance = isPaid ? balance-amount : balance + amount;

      balances[i] = balance; // Store balance at this position
    }

    print("calcuaated : $balances");

    return balances;
  }
  @override
  Widget build(BuildContext context) {
    double columnWidth = MediaQuery.of(context).size.width / 3.2;



    String partyName = _userData?['name'] ?? 'Unknown';
    String userId = _userData?['user_id'].toString() ?? '';
    String userType = _userData?['customer_type'] ?? 'Unknown';
    String phoneNumber = _userData?['phone_number'] ?? 'N/A';

    return Scaffold(
      backgroundColor: Color(0xffe6f1fb),
      appBar: HeaderSection(
        nameController: _nameController,
        userType: userType,
        phoneNumber: phoneNumber,
        partyName: partyName,
        userId: userId,


      ),
      body:_isLoading
          ? Center(child: CircularProgressIndicator()) // Show loader when fetching data
          :
      _transactions.isEmpty
          ? Column(
            children: [
              PrivacyNotice(partyName: partyName),
              Spacer(),
              FirstPurchasePrompt(animation: _animation),

            ],
          )
          :  Expanded(
             child: Column(
              children: [
                SizedBox(height: 15,),

                Container(
                  margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5), // Rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 5,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Space between items
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FutureBuilder(
                            future: _calculateBalances(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return CircularProgressIndicator(); // Loading indicator
                              }

                              List<double> balances = snapshot.data as List<double>;
                              double totalBalance = balances[0]; // Get the first balance

                              return Text(
                                totalBalance < 0 ? "You Will Get" : "You Will Give",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black, // ✅ Always black color
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      FutureBuilder(
                        future: _calculateBalances(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return CircularProgressIndicator(); // Loading indicator
                          }

                          List<double> balances = snapshot.data as List<double>;
                          double totalBalance = balances[0]; // Get the first balance

                          return Text(
                            "₹${totalBalance.abs()}", // Remove negative sign and show absolute value
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: totalBalance < 0 ? Colors.green : Colors.red, // Green for "You Will Get", Red for "You Will Give"
                            ),
                          );

                        },
                      ),
                    ],
                  ),
                ),


                SizedBox(height: 15,),



                Container(
                  padding: EdgeInsets.all(10),
                  color: Colors.grey[200],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                          width: columnWidth,
                          child: Text("ENTRIES",
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold,color: Colors.black38))),
                      SizedBox(
                          width: columnWidth,
                          child: Text("YOU GAVE",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold,color: Colors.black38))),
                      SizedBox(
                          width: columnWidth,
                          child: Text("YOU GOT",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold,color: Colors.black38))),
                    ],
                  ),
                ),

                Expanded(
                  child: FutureBuilder(
                    future: _calculateBalances(), // Calculate balances first
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Center(child: CircularProgressIndicator());
                      }

                      List<double> balances = snapshot.data as List<double>;

                      return ListView.builder(
                        itemCount: _transactions.length,
                        itemBuilder: (context, index) {
                          final transaction = _transactions[index]; // No need to reverse now
                          bool isPaid = transaction['transaction_type'] == 'paid';
                          double amount = double.parse(transaction['amount']);
                          double balance = balances[index]; // ✅ Correct progressive balance


                          return Column(
                            children: [

                              GestureDetector(
                                onTap: () {
                                  final int transactionId = transaction['transaction_id'];
                                  final int userId = transaction['user_id'];

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => KhataBookDetails(
                                        transactionId: transactionId,
                                        userId: userId,
                                        balance: balance, // ✅ Send balance

                                      ),
                                    ),
                                  );
                                },                                child: Container(
                                  margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(5),
                                    boxShadow: [
                                      BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Entry Date & Balance
                                      Padding(
                                        padding: EdgeInsets.all(10),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(_formatDateTime(transaction['transaction_datetime']),
                                                style: TextStyle(fontSize: 13, color: Colors.black54)),
                                            Container(
                                              decoration: BoxDecoration(
                                                color: Color(0xfffbebf0), // Background color for the text
                                                borderRadius: BorderRadius.circular(2), // Rounded corners
                                              ),
                                              child: Text(
                                                "Bal: ₹ $balance", // ✅ Show balance in the last transaction
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w300,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),

                                          ],
                                        ),
                                      ),

                                      // YOU GAVE (Green)
                                      isPaid
                                          ? Text("₹${transaction['amount']}",
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green))
                                          : SizedBox(height: 40),

                                      // YOU GOT (Red)
                                      SizedBox(
                                        width: columnWidth,
                                        child: !isPaid
                                            ? Container(
                                          padding: EdgeInsets.symmetric(vertical: 12),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Color(0xfffbebf0),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: Text("₹${transaction['amount']}",
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xff8f0529))),
                                        )
                                            : SizedBox(height: 40),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),



              ] ),
          ),

      bottomNavigationBar: BottomButtons(
        partyName:partyName,
        userId: widget.userId,
      ),
    );
  }
}




class HeaderSection extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController nameController;
  final String userType;
  final String phoneNumber;
  final String partyName;
  final String userId; // ✅ Add userId



  const HeaderSection({
    required this.nameController,
    required this.userType,
    required this.phoneNumber,
    required this.partyName,
    required this.userId, // ✅ Initialize it


  });

  // 📞 Function to request CALL permission before making a call
  Future<bool> requestPhonePermission() async {
    var status = await Permission.phone.status;
    if (status.isGranted) {
      return true; // ✅ Permission already granted
    } else if (status.isDenied) {
      status = await Permission.phone.request();
      return status.isGranted;
    } else if (status.isPermanentlyDenied) {
      print("⚠️ Permission permanently denied. Redirecting to settings.");
      openAppSettings(); // Redirect user to app settings
      return false;
    }
    return false;
  }

  String _getInitials(String name) {
    List<String> words = name.trim().split(" ");

    if (words.length == 1) {
      return words[0][0].toUpperCase(); // If only one word, return the first letter
    } else {
      String firstLetter = words[0][0].toUpperCase(); // First letter of first name
      String secondLetter = words.length > 1 ? words[1][0].toUpperCase() : ""; // First letter of second name
      return "$firstLetter$secondLetter"; // Combine first letters
    }
  }



  // 📞 Function to launch a phone call
  void _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    print("☎️ Attempting to launch dialer: $phoneNumber");

    try {
      var status = await Permission.phone.status;

      if (status.isDenied) {
        print("⚠️ Requesting CALL_PHONE permission...");
        status = await Permission.phone.request();
      }

      if (status.isPermanentlyDenied) {
        print("⚠️ Permission permanently denied. Redirecting to settings.");
        openAppSettings();
        return;
      }

      if (status.isGranted) {
        bool launched = await launchUrl(
          phoneUri,
          mode: LaunchMode.externalApplication,
        );

        if (launched) {
          print("✅ Successfully launched dialer!");
        } else {
          print("❌ Failed to launch dialer!");
        }
      } else {
        print("❌ Permission Denied! Cannot make a call.");
      }
    } catch (e) {
      print("🚨 Exception while launching dialer: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.black,
      toolbarHeight: 80,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, size: 21, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileDetailsScreen(
                      userId: userId, // Pass userId instead of phoneNumber

                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Text(
                      partyName.isNotEmpty ? partyName[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      partyName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      userType,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.call, color: Colors.white, size: 22),
            onPressed: () => _makePhoneCall(phoneNumber), // ✅ Calls function when tapped
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80);
}



class PrivacyNotice extends StatelessWidget {
  final String partyName; // Accept partyName as a parameter

  const PrivacyNotice({required this.partyName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Icon(Icons.privacy_tip, color: Colors.green, size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Only you and $partyName can see these entries", // Use the passed partyName here
                    style: TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w300),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BottomButtons extends StatelessWidget {
  final String partyName;
  final String userId; // ✅ Accept userId

  const BottomButtons({required this.partyName, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -3))],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              onPressed: () => _navigateToNextScreen(context, "YOU GAVE ₹"),
              child: Text("YOU GAVE ₹", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              onPressed: () => _navigateToNextScreen(context, "YOU GOT ₹"),
              child: Text("YOU GOT ₹", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToNextScreen(BuildContext context, String transactionType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAmountScreen(
          partyName: partyName, // ✅ Send extracted name
          transactionType: transactionType,
          userId: userId, // ✅ Send extracted user ID
        ),
      ),
    );
  }
}

// ------------------------ First Purchase Prompt ------------------------
class FirstPurchasePrompt extends StatelessWidget {
  final Animation<double> animation;

  const FirstPurchasePrompt({required this.animation});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(color: Color(0xabd1e5f4), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Text(
            "Add first purchase from Shalu",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black54),
          ),
          SizedBox(height: 5),
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, animation.value),
                child: Icon(Icons.arrow_downward, color: Colors.blue, size: 24),
              );
            },
          ),
        ],
      ),
    );
  }
}
