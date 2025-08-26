import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:savishclub_vendor/view/screens/add_amount.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'helper/hasInternetConnection.dart';

class KhataBookDetails extends StatefulWidget {
  final int transactionId;
  final int userId;
  final double balance;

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
  bool _isSharing = false;
  Map<String, dynamic>? user;
  Map<String, dynamic>? transaction;
  List<dynamic>? attachments;


  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }

  Future<void> fetchTransactions({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);       // Close NoInternetScreen
                fetchTransactions();          // Retry the method
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      isLoading = true;
    });

    final url = Uri.parse(
      'https://www.savieshclub.com/restapi/vendor/khatabookTransectionID.php?transaction_id=${widget.transactionId}&user_id=${widget.userId}',
    );

    print('Requesting URL: $url'); // 🔍 Log the full URL

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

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
      print('❌ Error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }


  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: const Alignment(0.50, -1.64),
                end: const Alignment(0.50, 1.00),
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 20,),
                const Text(
                  "Confirm Deletion",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 15),
                Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: const Text(
                    "Are you sure you want to delete this entry?",
                    style: TextStyle(color: Colors.white,fontSize: 14),
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "CANCEL",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context, true);
                        _deleteTransactionWithLoader();
                      },
                      child: const Text(
                        "CONFIRM",
                        style: TextStyle(color: Color(0xFFFEEB89),),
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

      print("🔄 API Response: ${response.body}");

      if (response.statusCode == 200) {
        setState(() {
          isLoading = false;
        });

        if (mounted) {
          _showDialog(
            context,
            title: "Deleted",
            content: "Transaction deleted successfully!",
            onOkay: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => SingleCusSupScreen(
                    userId: "${user?['user_id']}", // ensure string
                  ),
                ),
              );
            },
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

  String _formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.trim().isEmpty) return "Date not available";

    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      String formattedDate = "${parsedDate.day} ${_getMonth(parsedDate.month)} ${parsedDate.year.toString().substring(2)}";
      String formattedTime = "${parsedDate.hour % 12 == 0 ? 12 : parsedDate.hour % 12}:${parsedDate.minute.toString().padLeft(2, '0')} ${parsedDate.hour >= 12 ? 'PM' : 'AM'}";
      return "$formattedDate, $formattedTime";
    } catch (e) {
      return "Date not available";
    }
  }

  String _getMonth(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return (month >= 1 && month <= 12) ? months[month - 1] : "Invalid";
  }

  void _shareTransaction() async {
    if (_isSharing) return; // Prevent multiple taps

    setState(() {
      _isSharing = true;
    });

    final name = user?["name"] ?? "Customer";
    final amount = transaction?["amount"] ?? "0.00";
    final type = transaction?["transaction_type"] == "received" ? "You got" : "You gave";
    final dateTime = _formatDateTime(transaction?['transaction_datetime'] ?? "");
    final message = "$type ₹$amount from/to $name on $dateTime.";

    // Collect all valid image URLs
    List<String> imageUrls = [];

    if (attachments != null && attachments!.isNotEmpty) {
      for (var attachment in attachments!) {
        String url = attachment['file_url'].toString();
        if (url.startsWith("/")) {
          url = "https://www.savieshclub.com$url";
        }
        imageUrls.add(url);
      }

      try {
        final tempDir = await getTemporaryDirectory();
        List<XFile> imageFiles = [];

        for (int i = 0; i < imageUrls.length; i++) {
          final response = await http.get(Uri.parse(imageUrls[i]));
          final file = File('${tempDir.path}/shared_image_$i.jpg');
          await file.writeAsBytes(response.bodyBytes);
          imageFiles.add(XFile(file.path));
        }

        final urlListText = imageUrls.map((e) => "\n$e").join();

        await Share.shareXFiles(
          imageFiles,
          text: "$message\n\nAttachments:$urlListText",
        );
      } catch (e) {
        print("Error sharing images: $e");
        Share.share("$message\n\nAttachments:\n${imageUrls.join('\n')}");
      }
    } else {
      await Share.share(message);
    }

    setState(() {
      _isSharing = false;
    });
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.yellowHead))
          : LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    Row(
                      children: [
                        BackButtonWidget(),
                        const SizedBox(width: 77),
                        const Text(
                          'Entry Details',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFEEB89),
                            fontSize: 20,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    /// Transaction Card
                    Container(
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        decoration: ShapeDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(0.50, -1.64),
                            end: Alignment(0.50, 1.00),
                            colors: [AppColors.charcoal, const Color(0x19676767)],
                          ),
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(width: 1, color: Color(0x5B999999)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    backgroundColor: Colors.black38,
                                    child: Text(
                                      user?["name"]?.substring(0, 1).toUpperCase() ?? "A",
                                      style: const TextStyle(color: Colors.white, fontSize: 18),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user?["name"] ?? "Unknown",
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
                                      ),
                                      Text(
                                        _formatDateTime(transaction?['transaction_datetime'] ?? ""),
                                        style: const TextStyle(
                                          color: Color(0xFF999999),
                                          fontSize: 14,
                                          fontFamily: 'Urbanist',
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "₹ ${transaction?["amount"] ?? "0.00"}",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFFFEEB89),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        transaction?['transaction_type'] == 'received' ? "You got" : "You gave",
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),

                              /// Attachments
                              if (attachments != null && attachments!.isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Divider(thickness: 0.5, color: Color(0xFFFEEB89)),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "Photo Attachments",
                                      style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: attachments!.map<Widget>((attachment) {
                                        final imageUrl = attachment['file_url'].startsWith("/")
                                            ? "https://www.savieshclub.com${attachment['file_url']}"
                                            : attachment['file_url'];
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 5),
                                          child: GestureDetector(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (_) => Dialog(
                                                  backgroundColor: Colors.transparent,
                                                  insetPadding: const EdgeInsets.all(10),
                                                  child: Stack(
                                                    alignment: Alignment.topRight,
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () {},
                                                        child: InteractiveViewer(
                                                          child: ClipRRect(
                                                            borderRadius: BorderRadius.circular(10),
                                                            child: Image.network(
                                                              imageUrl,
                                                              fit: BoxFit.contain,
                                                              errorBuilder: (context, error, stackTrace) =>
                                                              const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      Positioned(
                                                        top: 8,
                                                        right: 8,
                                                        child: GestureDetector(
                                                          onTap: () => Navigator.of(context).pop(),
                                                          child: Container(
                                                            decoration: const BoxDecoration(
                                                              color: Colors.yellow,
                                                              shape: BoxShape.circle,
                                                            ),
                                                            padding: const EdgeInsets.all(6),
                                                            child: const Icon(Icons.close, color: Colors.black, size: 20),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(3),
                                              child: Image.network(
                                                imageUrl,
                                                width: 35,
                                                height: 35,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) =>
                                                const Icon(Icons.broken_image, size: 30, color: Colors.grey),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                ),

                              if (!isLoading && transaction != null)
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text(
                                    transaction?["details"] ?? "Unknown",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontFamily: 'Urbanist',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),

                              const Divider(thickness: 0.5, color: Color(0xFFFEEB89)),
                              const SizedBox(height: 3),

                              /// Balance
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Running Balance",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontFamily: 'Urbanist',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    "₹ ${widget.balance}",
                                    style: const TextStyle(
                                      color: Color(0xFF999999),
                                      fontSize: 14,
                                      fontFamily: 'Urbanist',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),

                              /// Edit button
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
                                  children: const [
                                    Icon(Icons.edit_outlined, size: 14, color: Color(0xFFFEEB89)),
                                    SizedBox(width: 4),
                                    Text(
                                      "EDIT ENTRY",
                                      style: TextStyle(fontSize: 13, color: Color(0xFFFEEB89), fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    /// SMS & Backup Section
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                      padding: const EdgeInsets.all(10),
                      decoration: ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.50, -1.64),
                          end: Alignment(0.50, 1.00),
                          colors: [AppColors.charcoal, const Color(0x19676767)],
                        ),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(width: 1, color: Color(0x5B999999)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.message_outlined, color: Color(0xFFFEEB89), size: 16),
                              SizedBox(width: 8),
                              Text('SMS not sent', style: TextStyle(color: Color(0xFFFEEB89), fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Divider(thickness: 0.5, color: Color(0xFFFEEB89)),
                          const SizedBox(height: 8),
                          Text(
                            'Hi, entry added for ₹ ${transaction?["amount"] ?? "0.00"} on ${_formatDateTime(transaction?["transaction_datetime"] ?? "")}.',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          Text('Total dues: ₹ ${transaction?["amount"] ?? "0.00"}', style: const TextStyle(color: Colors.grey)),
                          const Text('Thank you', style: TextStyle(color: Colors.grey)),
                          Text(user?["name"] ?? "Unknown", style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 5),

                    /// Backup info
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                      padding: const EdgeInsets.all(10),
                      decoration: ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.50, -1.64),
                          end: Alignment(0.50, 1.00),
                          colors: [AppColors.charcoal, const Color(0x19676767)],
                        ),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(width: 1, color: Color(0x5B999999)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.backup, size: 16, color: Colors.grey),
                          SizedBox(width: 10),
                          Text('Entry is backed up', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// Security text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset("assets/images/temp.png", width: 28, height: 28),
                        const SizedBox(width: 8),
                        const Text(
                          '100% Safe and Secure',
                          style: TextStyle(color: Color(0xff1f8c06), fontWeight: FontWeight.w400, fontSize: 13),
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
      bottomNavigationBar: Container(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [AppColors.charcoal, AppColors.charcoalDark],
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
          ),
          shadows: const [BoxShadow(color: Color(0x3F000000), blurRadius: 4, offset: Offset(0, -2))],
        ),
        child: BottomAppBar(
          color: Colors.transparent,
          elevation: 0,
          child: Builder(
            builder: (context) {
              double screenWidth = MediaQuery.of(context).size.width;
              double buttonWidth = screenWidth * 0.40;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 55,
                      width: buttonWidth,
                      child: TextButton.icon(
                        onPressed: _confirmDelete,
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                        label: const Text('DELETE', style: TextStyle(color: Colors.red)),
                        style: TextButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 55,
                      width: buttonWidth,
                      child: TextButton.icon(
                        onPressed: _isSharing ? null : _shareTransaction,
                        icon: const Icon(Icons.share, color: Colors.white, size: 16),
                        label: const Text('SHARE', style: TextStyle(color: Colors.white)),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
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

