import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart'; // Import dotted_border package
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';

import 'package:savishclub_vendor/view/screens/add_product.dart'; // To handle file

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({Key? key}) : super(key: key);

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<File> _selectedImages = []; // List to store selected images

  final ImagePicker _picker = ImagePicker(); // Instance of ImagePicker
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _productDescriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _productServicesController = TextEditingController();

  String _selectedCurrency = "USD"; // Default currency

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _selectedImages.add(File(pickedFile.path)); // Add the picked image to the list
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white, // AppBar background color
        title: Text(
          "Shop",
          style: TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true, // Center the title
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28, color: Colors.black),
          onPressed: () {
            // Handle the back button action (pop the current screen)
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart, size: 28, color: Colors.black), // Your desired icon here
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
              Container(
                width: double.infinity,
                height: 53,
                decoration: BoxDecoration(
                  color: Colors.grey[300], // Grey color for the outer container
                  borderRadius: BorderRadius.circular(14), // Add border radius
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white, // White color for the inner container
                      borderRadius: BorderRadius.circular(15), // Add border radius to inner container
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Shop Profile',
                      style: TextStyle(
                        color: Colors.orange, // Orange text color
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 18),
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
                  borderType: BorderType.RRect, // Rounded corners for the dotted border
                  radius: Radius.circular(12), // Rounded corners
                  padding: EdgeInsets.all(10),
                  color: Colors.grey, // Dotted border color
                  strokeWidth: 0.8, // Thickness of the dotted lines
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
                          color: Colors.red, // Red text color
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
                'DESCRIPTION',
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
                  labelText: 'Enter Product Description',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                maxLines: 3, // Allow for a multi-line description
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
                      keyboardType: TextInputType.number, // Numeric input
                      decoration: InputDecoration(
                        labelText: 'Enter Price',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: _selectedCurrency,
                      onChanged: (value) {
                        setState(() {
                          _selectedCurrency = value!;
                        });
                      },
                      items: ["USD", "EUR", "INR", "GBP"]
                          .map((currency) => DropdownMenuItem(
                        value: currency,
                        child: Text(currency),
                      ))
                          .toList(),
                      decoration: InputDecoration(
                        labelText: 'Currency',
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
                maxLines: 1, // Allow for a single-line input
              ),

              SizedBox(height: 90),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to the next screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AddProductScreen()), // Replace with your screen
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange, // Button background color
                    padding: EdgeInsets.symmetric(vertical: 14.0, horizontal: 130.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.0), // Rounded corners
                    ),
                  ),
                  child: Text(
                    'Add',
                    style: TextStyle(
                      color: Colors.white, // Text color
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}
