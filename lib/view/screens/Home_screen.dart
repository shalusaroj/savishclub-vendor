import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savishclub_vendor/view/screens/Billing_software.dart';
import 'package:savishclub_vendor/view/screens/FinancialSupport.dart';
import 'package:savishclub_vendor/view/screens/LegalSupportForm.dart';
import 'package:savishclub_vendor/view/screens/Legal_list.dart';
import 'package:savishclub_vendor/view/screens/TravelPortal.dart';
import 'package:savishclub_vendor/view/screens/financial_list.dart';
import 'package:savishclub_vendor/view/screens/khata_book_screen.dart';
import 'package:savishclub_vendor/view/screens/product_service_list.dart';
import 'package:savishclub_vendor/view/screens/anaylisreport.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/otp_screen.dart';
import 'package:savishclub_vendor/view/screens/comingsoon.dart';
import 'package:savishclub_vendor/view/screens/crossbranding_home.dart';
import 'package:savishclub_vendor/view/screens/traval_list.dart';
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:savishclub_vendor/view/screens/transaction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import 'travel_start.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  TextEditingController responseController = TextEditingController(); // Add controller

  TextEditingController searchController = TextEditingController();
  List<String> allNames = ['Dwarika', 'Delhi', 'Mumbai', 'Chennai', 'Kolkata'];
  List<String> filteredNames = [];
  List<Map<String, dynamic>> subcategories = [];
  Map<String, dynamic>? bannerData;
  List<Map<String, dynamic>> categories = [];
  int uploadedFile = 0; // Track the number of uploaded files
  List<File> uploadedFiles = [];  // Store uploaded images
  List<int> monthlyOrders = List.filled(6, 0); // Sales count for the last 6 months
  List<String> lastSixMonthLabels = [];// Default to 6 months (Jan to Jun)
  int documentsCount = 0;
  int productsCount = 0;
  int servicesCount = 0;
  bool isLoading = true;
  bool showStatusContainer = true; // ✅ Declare this to prevent undefined error
  bool isEmailVerified = false;  // Default to false


  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'requested':
        return Colors.yellow;
      case 'active':
        return Colors.green;
      case 'blocked':
        return Colors.red;
      default:
        return Colors.grey; // Default color for unexpected values
    }
  }

  RichText getStatusText(String status, BuildContext context) {
    List<TextSpan> spans = [];

    switch (status.toLowerCase()) {
      case 'requested':
        spans = [
          const TextSpan(
            text: "Your Account verification is under process. Please Upload Some ",
            style: TextStyle(color: Colors.black),
          ),
          TextSpan(
            text: "Documents",
            style:  TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.bold,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UploadedDocumentScreen()),
                );
              },
          ),
        ];
        break;
      case 'active':
        spans = [
          const TextSpan(
            text: "Your document is verified!",
            style: TextStyle(color: Colors.black),
          ),
        ];
        break;
      case 'blocked':
        spans = [
          const TextSpan(
            text: "Your account is blocked. Contact support.",
            style: TextStyle(color: Colors.black),
          ),
        ];
        break;
      default:
        spans = [
          const TextSpan(
            text: "Unknown status.",
            style: TextStyle(color: Colors.black),
          ),
        ];
    }

    if (!isEmailVerified) {
      spans.add(
        const TextSpan(
          text: "\n\nYour email is not verified.",
          style: TextStyle(color: Colors.red),
        ),
      );
    }

    return RichText(
      text: TextSpan(children: spans),
      textAlign: TextAlign.center,
    );
  }


  Future<void> requestPermissions() async {
    PermissionStatus status = await Permission.camera.request();
    if (status != PermissionStatus.granted) {

    }

    status = await Permission.photos.request();
    if (status != PermissionStatus.granted) {

    }
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      File imageFile = File(image.path);

      // Save to internal storage
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String fileName = DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
      String filePath = '${appDocDir.path}/$fileName';

      // Save image
      imageFile.copy(filePath).then((savedImage) {
        setState(() {
          uploadedFiles.add(savedImage);  // Add to the list of uploaded files
        });
      });
    }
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
            isLoading = false; // ✅ Hide loader on error
          });
          return;
        }

        List orders = data['orders'];

        print('Orders List: $orders');

        DateTime now = DateTime.now();

        List<DateTime> lastSixMonths = List.generate(6, (index) {
          return DateTime(now.year, now.month - (5 - index), 1);
        });

        print('Last Six Months: $lastSixMonths');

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

            // ✅ Hide the status container only if email is verified and status is "active"
            if (isEmailVerified && responseController.text.toLowerCase() == "active") {
              showStatusContainer = true;  // ✅ Pehle dikhayenge
              Future.delayed(Duration(seconds: 3), () {
                if (mounted) {
                  setState(() {
                    showStatusContainer = false;  // ✅ 3 sec baad hide hoga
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



  @override
  void initState() {
    super.initState();
    _precacheImages(context);
    fetchData();
    requestPermissions();  // Request permissions when the widget is initialized
  }


  void showUploadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 150,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Upload Options',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // Simulate file upload
                      setState(() {
                        uploadedFile++; // Increment file count
                      });
                      Navigator.pop(context); // Close the modal
                    },
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload File'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // Close the modal
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getGreeting(), // ✅ Dynamic greeting function
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TransactionScreen()), // Replace with your screen
                );
              },
            ),

          ],
        ),
      ),


      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          :
      SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 20),

              showStatusContainer
                  ? Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: getStatusColor(responseController.text),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      responseController.text.toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 4),
                    getStatusText(responseController.text, context),


                    if (!isEmailVerified) // ✅ Show verify link if email is not verified
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => OtpScreen()),
                          );
                        },
                        child: Text(
                          "Verify Otp",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                ),
              )
                  : SizedBox(),// Agar 20 sec baad hide ho jaye to empty widget


              const SizedBox(height: 20),


              InfoRow(documentsCount: documentsCount, productsCount: productsCount + servicesCount),
              const SizedBox(height: 15),





            ],
          ),
        ),
      ),



    );


  }


  void showFullImageDialog(BuildContext context, File imageFile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8.0),
              child: Image.file(
                imageFile,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }

  void _precacheImages(BuildContext context) {
    Future.delayed(Duration.zero, () {
      precacheImage(AssetImage("assets/images/billing.png"), context);
      precacheImage(AssetImage("assets/images/inventory.png"), context);
      precacheImage(AssetImage("assets/images/khatabook.png"), context);
      precacheImage(AssetImage("assets/images/analysisreport.png"), context);
      precacheImage(AssetImage("assets/images/crossbranding.png"), context);
      precacheImage(AssetImage("assets/images/travelportal.png"), context);
      precacheImage(AssetImage("assets/images/financesupport.png"), context);
      precacheImage(AssetImage("assets/images/legalsupport.png"), context);
      // Add all your asset images here
    });
  }


}

String getGreeting() {
  var hour = DateTime.now().hour;
  if (hour < 12) {
    return 'Good Morning';
  } else if (hour < 18) {
    return 'Good Afternoon';
  } else {
    return 'Good Evening';
  }
}




class InfoRow extends StatelessWidget {
  final int documentsCount;
  final int productsCount;

  const InfoRow({Key? key, required this.documentsCount, required this.productsCount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [



        Row(
          children: [
            InfoCard(
              title: "Documents",
              count: documentsCount,
              imagePath: "assets/images/document.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UploadedDocumentScreen()),
                );
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Products",
              count: productsCount,
              imagePath: "assets/images/product.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductServiceListScreen()),
                );
              },

            ),
          ],
        ),
        SizedBox(height: 20,),
        Row(
          children: [
            InfoCard(
              title: "Khata Book",
              count: documentsCount,
              imagePath: "assets/images/khatabook.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KhataBookScreen(),
                  ),
                );
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Analysis Report",
              count: productsCount,
              imagePath: "assets/images/analysisreport.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AnaylisreportScreen()),
                );
              },
            ),
          ],
        ),

        SizedBox(height: 20,),

        Row(
          children: [
            InfoCard(
              title: "Cross Branding",
              count: documentsCount,
              imagePath: "assets/images/crossbranding.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CrossBrandingHome()),
                );
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Travel Portal",
              count: productsCount,
              imagePath: "assets/images/travelportal.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TravelListScreen()),
                );
              },
            ),
          ],
        ),
        SizedBox(height: 20,),

        Row(
          children: [
            InfoCard(
              title: "Financial Support",
              count: documentsCount,
              imagePath: "assets/images/financesupport.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FinancialSupportScreenList()),
                );
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Legal Support",
              count: productsCount,
              imagePath: "assets/images/legalsupport.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LegalSupportListScreen()),
                );
              },
            ),
          ],
        ),
        SizedBox(height: 20,),


        Row(
          children: [
            InfoCard(
              title: "Billing Software",
              count: documentsCount,
              imagePath: "assets/images/billing.png",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BillingSoftwareScreen()),
                );
              },
            ),

          ],
        ),



      ],
    );
  }
}

class InfoCard extends StatelessWidget {
  final String title;
  final int count;
  final String imagePath;
  final VoidCallback onTap;

  const InfoCard({
    Key? key,
    required this.title,
    required this.count,
    required this.imagePath,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                imagePath,
                height: 50,
                width: 50,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 8),
              Text(
                '$count Items',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



