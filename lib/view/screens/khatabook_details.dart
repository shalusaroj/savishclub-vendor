import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/add_amount.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'dart:convert';

import 'package:share_plus/share_plus.dart';

class KhataBookDetails extends StatefulWidget {
  final int transactionId;
  final int userId;
  final double balance; // ✅ Added balance



  KhataBookDetails({
    required this.transactionId,
    required this.userId,
    required this.balance,
  });

  @override
  _KhataBookDetailsState createState() => _KhataBookDetailsState();
}

class _KhataBookDetailsState extends State<KhataBookDetails> {
  List<dynamic> transactions = [];
  bool isLoading = true;
  Map<String, dynamic>? user;
  Map<String, dynamic>? transaction;
  List<dynamic>? attachments;


  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    setState(() {
      isLoading = true;
    });
    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/khatabookTransectionID.php?transaction_id=${widget.transactionId}&user_id=${widget.userId}');
    try {
      final response = await http.get(url);
      print('Response Body: ${response.body}'); // Log response body
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          user = data['user'];
          transaction = data['transaction'];
          attachments = data['attachments'];

          isLoading = false;
        });
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteTransaction(int transactionId) async {
    final url = Uri.parse("https://www.savieshclub.com/restapi/vendor/khatabookDelete.php");

    try {
      final response = await http.delete(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"transaction_id": transactionId}),
      );

      if (response.statusCode == 200) {
        print("✅ Success: ${response.body}");
      } else {
        print("❌ Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("❌ Exception: $e");
    }
  }
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirm Deletion"),
          content: Text("Are you sure you want to delete this entry?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
              },
              child: Text("CANCEL"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                _deleteTransactionWithLoader();
              },
              child: Text("CONFIRM", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteTransactionWithLoader() async {
    setState(() {
      isLoading = true;
    });

    print("🗑 Deleting Transaction ID: ${widget.transactionId}");

    final url = Uri.parse("https://www.savieshclub.com/restapi/vendor/khatabookDelete.php");

    try {
      final response = await http.delete(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"transaction_id": widget.transactionId}),
      );

      print("🔄 API Response: ${response.body}"); // ✅ API Response log

      if (response.statusCode == 200) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Entry deleted successfully")),
        );

        await Future.delayed(Duration(seconds: 1));

        if (mounted) {
          print("✅ Navigating back with user_id: ${user?['user_id']}"); // ✅ Log user_id before pop
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SingleCusSupScreen(userId: "${user?['user_id']}"), // Convert int to String
            ),
          );
        }
      } else {
        throw Exception("Failed to delete transaction");
      }
    } catch (e) {
      print("❌ Exception: $e");
      setState(() {
        isLoading = false;
      });
    }
  }


  String _formatDateTime(String dateTime) {
    DateTime parsedDate = DateTime.parse(dateTime);
    String formattedDate = "${parsedDate.day} ${_getMonth(parsedDate.month)} ${parsedDate.year.toString().substring(2)}";
    String formattedTime = "${parsedDate.hour % 12 == 0 ? 12 : parsedDate.hour % 12}:${parsedDate.minute.toString().padLeft(2,'0')} ${parsedDate.hour >= 12 ? 'PM' : 'AM'}";
    return "$formattedDate, $formattedTime";
  }

  String _getMonth(int month) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return months[month - 1];
  }

  void _shareTransaction() {
    if (transaction == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Transaction details not available")),
      );
      return;
    }

    String transactionType = transaction?['transaction_type'] == 'received'
        ? "You received"
        : "You gave";

    String shareText =
        "📌 *KhataBook Entry*\n"
        "👤 ${user?['name']}\n"
        "💰 ₹${transaction?['amount']}\n"
        "📅 ${_formatDateTime(transaction?['transaction_datetime'] ?? '')}\n"
        "🔹 $transactionType this amount.\n"
        "🔹 Running Balance: ₹${widget.balance}\n\n"
        "🔗 Shared via My KhataBook App";

    Share.share(shareText);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Entry Details",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          :
      Column(
        children: [
          // Black section occupying 40% of the screen height
          Expanded(
            flex: (attachments != null && attachments!.isNotEmpty) ? 4 : 3, // ✅ Adjust flex dynamically
            child: Container(
              color: Colors.black,
              padding: const EdgeInsets.all(10.0), // Padding of 10 on all sides
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white, // Inner white container
                  borderRadius: BorderRadius.circular(4.0), // Rounded corners
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.black38,
                            child: Text(
                              user?["name"]?.substring(0, 1).toUpperCase() ?? "A",
                              style: TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          ),
                          SizedBox(width: 8),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?["name"] ?? "Unknown",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                _formatDateTime(transaction?['transaction_datetime'] ?? ""),
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                          Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "₹ ${transaction?["amount"] ?? "0.00"}",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xff8f0529),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                transaction?['transaction_type'] == 'received' ? "You got" : "You gave",
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      if (attachments != null && attachments!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(thickness: 0.2, color: Colors.black54),
                            SizedBox(height: 4),
                            Text(
                              "Photo Attachments",
                              style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: attachments!.map<Widget>((attachment) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 5), // Adds spacing between images
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(3), // Rounded corners
                                    child: Image.network(
                                      attachment['file_url'].startsWith("/")
                                          ? "https://www.savieshclub.com${attachment['file_url']}"
                                          : attachment['file_url'],
                                      width: 35,
                                      height: 35,
                                      fit: BoxFit.cover, // Ensures proper coverage
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(Icons.broken_image, size: 30, color: Colors.grey);
                                      },
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            SizedBox(height: 4),
                          ],
                        ),

                      Divider(thickness: 0.2, color: Colors.black54),
                      SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Running Balance",
                            style: TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            "₹ ${widget.balance}",
                            style: TextStyle(fontSize: 16, color: Color(0xff8f0529), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      SizedBox(height: 3),
                      Divider(thickness: 0.2, color: Colors.black54),
                      SizedBox(height: 15),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddAmountScreen(
                                transactionId: transaction?['transaction_id'].toString(),
                                userId: transaction!['user_id'].toString(),
                                transactionType: transaction!['transaction_type'],
                                partyName: "",
                              ),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit_outlined, size: 14, color: Colors.black),
                            SizedBox(width: 4),
                            Text(
                              "EDIT ENTRY",
                              style: TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 8,),
          Expanded(
            flex: 5,
            child: Container(
              color: Color(0xfff2f6fa),
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : Column(
            children: [
            Container(
            margin: EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.4),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.message_outlined, color:Color(0xff8f0529),size: 16,),
                    SizedBox(width: 8),
                    Text(
                      'SMS not sent',
                      style: TextStyle(
                        color: Color(0xff8f0529),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Divider(color: Colors.black45,thickness: 0.2,),
                SizedBox(height: 8),
                Text(
                  'Hii entry added for Rs-88 on 11 March.\nTotal dues: Rs+88\nThank you\nTest Dukan',
                  style: TextStyle(
                    color: Colors.grey, // Set text color to grey
                  ),
                )

                // Text(
                //   'Date: ${transaction['date']}',
                //   style: TextStyle(fontSize: 16),
                // ),
              ],
            ),
          ),
          SizedBox(height: 5,),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.4),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child:  Row(
              children: [
                Icon(Icons.backup,size: 16,color: Colors.grey,),
                SizedBox(width: 10,),
                Text(
                  'Entry is backed up',
                  style: TextStyle(
                    color: Colors.grey,
                    // Set text color to grey
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 15,),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/temp.png", width: 28, height: 28),
              SizedBox(width: 8,),
              Text(
                '100% Safe and Secure',
                style: TextStyle(
                  color: Color(0xff1f8c06),
                  fontWeight: FontWeight.w400,
                  fontSize: 13,
                ),
              ),
            ],
          ),


        ],
      ),

          ),

          ),

        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, -3), // Shadow positioned upwards
            ),
          ],
        ),
        child: BottomAppBar(
          color: Colors.transparent, // Transparent to use the Container's color
          elevation: 0, // Remove default elevation to avoid double shadows
          child: Builder(
            builder: (context) {
              double screenWidth = MediaQuery.of(context).size.width;
              double buttonWidth = screenWidth * 0.40; // 45% of screen width
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Delete button
                    SizedBox(
                      width: buttonWidth,
                      child: TextButton.icon(
                        onPressed: () {
                          _confirmDelete(); // Show confirmation pop-up
                        },
                        icon: Icon(Icons.delete_outline, color: Colors.red, size: 16),
                        label: Text(
                          'DELETE',
                          style: TextStyle(color: Colors.red),
                        ),
                        style: TextButton.styleFrom(
                          side: BorderSide(color: Colors.red), // Red border
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4), // Border radius of 4
                          ),
                        ),
                      ),
                    ),
                    // Share button
                    SizedBox(
                      width: buttonWidth,
                      child: TextButton.icon(
                        onPressed: () {
                          _confirmDelete(); // Show confirmation pop-up
                        },
                        icon: Icon(Icons.share, color: Colors.white, size: 16),
                        label: Text(
                          'SHARE',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.black, // Black background
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4), // Border radius of 4
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

