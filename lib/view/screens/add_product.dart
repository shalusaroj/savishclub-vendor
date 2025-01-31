import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'products_screen.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<AddProductScreen> {
  final PageController _pageController = PageController();
  Timer? _timer;
  List<Widget> _images = [];
  List<Category> _categories = [];
  File? _profileImage;
  bool _isLoadingImages = true;
  bool isHeartFilled = false; // Track heart icon state
  String locationName = "Unknown Location";
  List<String> filteredNames = [];
  TextEditingController searchController = TextEditingController();
  List<String> allNames = ['Dwarika', 'Delhi', 'Mumbai', 'Chennai', 'Kolkata'];
  int? selectedFavoriteIndex;
  final List<String> wishlist = [];

  @override
  void initState() {
    super.initState();
  }

  void filterNames(String query) {
    final results = allNames
        .where((name) => name.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
    setState(() {
      filteredNames = results;
    });
  }

  double calculateDiscount(String mrpStr, String salePriceStr) {
    double mrp = double.tryParse(mrpStr) ?? 0; // Convert MRP to double, default to 0 if parsing fails
    double salePrice = double.tryParse(salePriceStr) ?? 0; // Convert sale price to double

    if (mrp == 0) return 0; // Avoid division by zero
    return ((mrp - salePrice) / mrp * 100).roundToDouble(); // Calculate the discount percentage
  }

  void showEditDialog(BuildContext context, String productName) {
    TextEditingController editController = TextEditingController(text: productName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Product'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(
              labelText: 'Product Name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog without saving
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Save the changes
                String updatedName = editController.text;
                print('Updated Product Name: $updatedName');
                Navigator.pop(context); // Close dialog
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    bool isPortrait = screenHeight > screenWidth;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.black,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(36),
            child: Padding(
              padding: EdgeInsets.only(
                  top: screenHeight * 0.02,
                  left: screenWidth * 0.04,
                  right: screenWidth * 0.02,
                  bottom: screenHeight * 0.02
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: filterNames,
                      decoration: InputDecoration(
                        hintText: 'Search or ask a question',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.search, color: Colors.black),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 33),
                    onPressed: () {
                      // Add your notification logic here
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        body: ListView(
          children: [
            const SizedBox(height: 8),
            SingleChildScrollView(
              child: Column(
                children: List.generate(5, (rowIndex) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(2, (index) {
                      return GestureDetector(
                        onTap: () {
                          // Logic for product card tap
                        },
                        child: Container(
                          width: (screenWidth - 32) / 2, // Make width responsive
                          margin: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.white,
                              width: 1.0,
                            ),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(8.0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  Container(
                                    width: double.infinity,
                                    height: isPortrait ? screenHeight * 0.2 : screenHeight * 0.15, // Adjust height for portrait/landscape
                                    decoration: const BoxDecoration(
                                      image: DecorationImage(
                                        image: AssetImage('assets/images/sinup.png'),
                                        fit: BoxFit.cover,
                                      ),
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(8.0)),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8, top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      'Product Name',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: screenWidth * 0.04, // Adjust font size based on screen width
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    RichText(
                                      text: const TextSpan(
                                        children: [
                                          TextSpan(
                                            text: '₹5000 ',
                                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.green),
                                          ),
                                          TextSpan(
                                            text: ' ₹4000 ',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.grey,
                                              decoration: TextDecoration.lineThrough,
                                              decorationColor: Colors.grey,
                                              decorationThickness: 2.0,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' ₹4000',
                                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {
                                          // Navigate to the next screen when "Edit" is clicked
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => ProductsScreen()),
                                          );
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(4),
                                            color: Colors.black,
                                          ),
                                          child: const Center(
                                            child: Text(
                                              'Edit',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                }),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              height: screenHeight * 0.08,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProductsScreen()),
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Add Product',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Category {
  final String id;
  final String categoryName;
  final String catImg;
  final String categoryDescription;
  final String createBy;
  final String status;
  final String adminCharge;
  final String approveBy;
  final String rejectBy;
  final String rejectionReason;
  final String creationDate;
  final String? updationDate;
  final String approveDate;

  Category({
    required this.id,
    required this.categoryName,
    required this.catImg,
    required this.categoryDescription,
    required this.createBy,
    required this.status,
    required this.adminCharge,
    required this.approveBy,
    required this.rejectBy,
    required this.rejectionReason,
    required this.creationDate,
    this.updationDate,
    required this.approveDate,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      categoryName: json['categoryName'] as String,
      catImg: json['cat_img'] as String,
      categoryDescription: json['categoryDescription'] as String,
      createBy: json['create_by'] as String,
      status: json['status'] as String,
      adminCharge: json['admin_charge'] as String,
      approveBy: json['approve_by'] as String,
      rejectBy: json['reject_by'] as String,
      rejectionReason: json['rejection_reasion'] as String,
      creationDate: json['creationDate'] as String,
      updationDate: json['updationDate'] as String?,
      approveDate: json['approve_date'] as String,
    );
  }
}
