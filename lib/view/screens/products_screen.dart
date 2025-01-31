import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart'; // Import dotted_border package
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';
import 'package:http/http.dart' as http;


import 'package:savishclub_vendor/view/screens/add_product.dart'; // To handle file

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({Key? key}) : super(key: key);

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> with SingleTickerProviderStateMixin {
  List<File> _selectedImages = []; // List to store selected images
  final ImagePicker _picker = ImagePicker(); // Instance of ImagePicker
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _productDescriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _productServicesController = TextEditingController();

  String _selectedCurrency = "USD"; // Default currency
  late TabController _tabController; // Tab controller

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // Two tabs: Products and Services
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _selectedImages.add(File(pickedFile.path)); // Add the picked image to the list
      });
    }
  }

  Future<void> _addProduct() async {
    final url = 'https://www.savieshclub.com/restapi/vendor/addProduct.php';

    // Prepare the data to send
    final data = {
      "shopid": 1,
      "product": _productNameController.text,
      "subheading": "Product Subheading",
      "content": _productDescriptionController.text,
      "feature": "Feature details of the product",
      "rprice": 400,
      "sprice": 500,  // Example discount logic
      "rating": 5,
      "color": "Red",
      "size": "Medium",
      "warranty": "2 years",
      "stock": 50,
      "image": "", // You can add image URLs if needed
      "packof": 1,
      "email": "",
      "category": "Electronics",
      "subcategory": "Laptops",
      "brand": "Brand Name",
      "stockoption": "In Stock",
      "merchant_id": 127,
      "media": [
        {
          "type": "image",
          "url": "https://picsum.photos/200",
          "thumbnail": "https://picsum.photos/200"
        },
        {
          "type": "image",
          "url": "https://picsum.photos/200",
          "thumbnail": "https://picsum.photos/200"
        }
      ]
    };

    // Send the HTTP POST request
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    // Check the response
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      print('Response: $responseData');  // Print the response
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product added successfully!')),
      );
    } else {
      print('Failed to add product: ${response.statusCode}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add product!')),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose(); // Dispose the TabController when the widget is destroyed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Shop",
          style: TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart, size: 28, color: Colors.black),
            onPressed: () {
              // Handle cart button action
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 22),
              StatefulBuilder(
                builder: (context, setState) {
                  return Container(
                    width: double.infinity,
                    height: 53,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: EdgeInsets.all(5.0),
                        child: Theme(
                          data: ThemeData(
                            tabBarTheme: TabBarTheme(
                              dividerColor: Colors.transparent,
                            ),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            onTap: (index) => setState(() {}),
                            indicator: BoxDecoration(),
                            indicatorColor: Colors.transparent,
                            indicatorSize: TabBarIndicatorSize.label,
                            labelColor: Colors.orange,
                            unselectedLabelColor: Colors.grey,
                            tabs: [
                              // First Tab: Products
                              Tab(
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  decoration: BoxDecoration(
                                    color: _tabController.index == 0 ? Colors.white : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Products',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              // Second Tab: Services
                              Tab(
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  decoration: BoxDecoration(
                                    color: _tabController.index == 1 ? Colors.white : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Services',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 18),

              // Use SingleChildScrollView for the TabBarView content to allow scrolling
              Container(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height + 2000,
                    width: double.infinity,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Product UI
                        _buildProductUI(),
                        // Services UI
                        _buildServiceUI(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  // Build Product UI
  Widget _buildProductUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add Images',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        GestureDetector(
          onTap: () async {
            // Show options to pick image
            showModalBottomSheet(
              context: context,
              builder: (context) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.photo),
                      title: Text('Pick from Gallery'),
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.camera_alt),
                      title: Text('Take a Photo'),
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                  ],
                );
              },
            );
          },
          child: DottedBorder(
            borderType: BorderType.RRect,
            radius: Radius.circular(12),
            padding: EdgeInsets.all(10),
            color: Colors.grey,
            strokeWidth: 0.8,
            child: Row(
              children: [
                ..._selectedImages.map((image) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: FileImage(image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                }).toList(),
                if (_selectedImages.length < 3)
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Color(0xFCFDDECB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.add, color: Colors.red),
                  ),
                SizedBox(width: 6),
                Text(
                  'CLICK TO\nUPLOAD IMAGE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 18),

        Text(
          'NAME OF PRODUCT',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 13),

        TextField(
          controller: _productNameController,
          decoration: InputDecoration(
            labelText: 'Enter Product Name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        SizedBox(height: 18),

        Text(
          'SUBHEADING',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 13),

        TextField(
          controller: _productNameController,
          decoration: InputDecoration(
            labelText: 'Enter Product subheading',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        SizedBox(height: 18),
        Text(
          'FEATURES',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 13),

        TextField(
          controller: _productNameController,
          decoration: InputDecoration(
            labelText: 'Enter Product Features',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        SizedBox(height: 18),

        Text(
          'CONTENT',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 13),
        TextField(
          controller: _productDescriptionController,
          decoration: InputDecoration(
            labelText: 'Enter Product Content',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 3,
        ),
        SizedBox(height: 18),

        Text(
          'PRICE',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 13),

        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'RPrice',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'SPrice',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 18),

        Text(
          'SERVICES',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 18),
        TextField(
          controller: _productServicesController,
          decoration: InputDecoration(
            labelText: 'Star Services fee (3%)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),

        SizedBox(height: 90),
        Center(
          child: ElevatedButton(
            onPressed: _addProduct,  // Call the API function here
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: EdgeInsets.symmetric(vertical: 14.0, horizontal: 130.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
            ),
            child: Text(
              'Add',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(height: 22),
      ],
    );
  }



  // Build Service UI
  Widget _buildServiceUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Services Description',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        TextField(
          controller: _productServicesController,
          decoration: InputDecoration(
            labelText: 'Enter Service Details',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 3, // Allow for a multi-line description
        ),
      ],
    );
  }
}
