import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'products_screen.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<AddProductScreen> {
  final PageController _pageController = PageController();
  Timer? _timer;
  bool isHeartFilled = false; // Track heart icon state
  String locationName = "Unknown Location";
  List<String> filteredNames = [];
  TextEditingController searchController = TextEditingController();
  List<String> allNames = ['Dwarika', 'Delhi', 'Mumbai', 'Chennai', 'Kolkata'];
  int? selectedFavoriteIndex;
  final List<String> wishlist = [];
  List<dynamic> _products = []; // Stores API response
  bool _isLoading = true; // Track if data is loading

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    const String apiUrl =
        "https://www.savieshclub.com/restapi/vendor/getAllProducts.php?vendorid=127";

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final productsData = data['products'] ?? [];

        // Mapping the products data into the _products list
        setState(() {
          _products = productsData.map((productItem) {
            return {
              'product': productItem['product']['product'], // Extract product name
              'rprice': productItem['product']['rprice'], // Extract retail price
              'sprice': productItem['product']['sprice'], // Extract sale price
              'image': productItem['media'] != null && productItem['media'].isNotEmpty
                  ? productItem['media'][0]['media_url'] // Get the first media URL
                  : 'https://via.placeholder.com/200', // Fallback image URL
            };
          }).toList();
          _isLoading = false; // Stop loading after data is fetched
        });
        print("API Response: ${response.body}"); // Print response in console
      } else {
        print("Failed to load products: ${response.statusCode}");
        setState(() {
          _isLoading = false; // Stop loading if the API fails
        });
      }
    } catch (error) {
      print("Error fetching data: $error");
      setState(() {
        _isLoading = false; // Stop loading if there is an error
      });
    }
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
        body: _isLoading
            ? Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
          ),
        )
            : _products.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/auth_wel.png', // Placeholder image for empty state
                height: screenHeight * 0.5,
                width: screenWidth * 0.5,
                fit: BoxFit.cover,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'No products added yet. Please add some products.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        )
            : GridView.builder(
          padding: const EdgeInsets.all(8.0),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // Number of columns (2 products per row)
            crossAxisSpacing: 8.0, // Horizontal spacing between products
            mainAxisSpacing: 8.0, // Vertical spacing between products
            childAspectRatio: 0.75, // Adjust this ratio to balance image size and text
          ),
          itemCount: _products.length,
          itemBuilder: (context, index) {
            print("Product $index: ${_products.length} items loaded");
            var product = _products[index];
            return GestureDetector(
              onTap: () {
                // Logic for product card tap
              },
              child: Container(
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
                    // Use an expanded image that takes as much space as needed
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(
                              product['image'] ?? 'https://via.placeholder.com/200', // Display product image
                            ),
                            fit: BoxFit.fill, // Ensures image covers available space
                          ),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8.0)),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['product'] ?? 'Unknown Product',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: screenWidth * 0.04, // Adjust font size based on screen width
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 3),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '₹${product['rprice']} ',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.green),
                                ),
                                TextSpan(
                                  text: ' ₹${product['sprice']} ',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: Colors.grey,
                                    decorationThickness: 2.0,
                                  ),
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
          },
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
