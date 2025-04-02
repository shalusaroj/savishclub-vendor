import 'dart:convert';
import 'dart:ui';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'product_service_list.dart';

final TextEditingController _textController = TextEditingController();


class AddProductsScreen extends StatefulWidget {
  final int? productId; // Receiving productId

  const AddProductsScreen({Key? key,  this.productId}) : super(key: key);

  @override
  State<AddProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<AddProductsScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _productsubController = TextEditingController();
  final TextEditingController _productfatureController = TextEditingController();
  final TextEditingController _productContentController = TextEditingController();
  final TextEditingController _RpriceController = TextEditingController();
  final TextEditingController _SpriceController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _subcategoryController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _stockNumbController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController();
  final TextEditingController _warrantyController = TextEditingController();
  final TextEditingController _ratingController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  List<String> uploadedImageUrls = [];
  bool isLoading = false;
  String uploadedImageUrl = '';
  Map<String, dynamic>? productData;
  String? _selectedCategory;
  String? _selectedSubcategory;
  String? _selectedStockStatus = 'Yes'; // Default to 'Yes' or null
  String? _selectedUnit = 'Piece'; // Default value or null
  List<Map<String, dynamic>> _groups = [];

  String? _selectedGroup;
  String? _categoryId;
  String? _subcategoryId;




  List<String> productUnits = [
    'Piece',
    'Kilogram (kg)',
    'Gram (g)',
    'Litre (L)',
    'Millilitre (mL)',
    'Dozen',
    'Pack',
    'Box',
    'Carton',
    'Pound (lb)',
    'Ounce (oz)',
    'Meter (m)',
    'Centimeter (cm)',
    'Inch (in)',
    'Foot (ft)',
    'Yard (yd)',
    'Set',
    'Roll',
    'Bag',
    'Bottle',
    'Can',
    'Barrel',
    'Pallet',
    'Bundle',
    'Pair',
    'Tray',
    'Sachet',
    'Strip',
    'Tube'
  ];

  Future<File> compressImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);

    if (image == null) return imageFile; // Return original if decoding fails

    // Resize the image while maintaining aspect ratio
    img.Image resizedImage = img.copyResize(image, width: 1000); // Adjust width as needed

    // Encode the image as PNG (lossless) or high-quality JPG
    List<int> compressedBytes = img.encodeJpg(resizedImage, quality: 95); // Change to PNG if needed

    // Save the compressed image to a temporary file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/compressed_image.jpg');
    await tempFile.writeAsBytes(compressedBytes);

    return tempFile;
  }


  List<dynamic> _selectedImages = [];
  File? _selectedImage;



  @override
  void initState() {
    super.initState();
    fetchGroupData();

    _loadEmail();
    print("Received product ID: ${widget.productId}");
    print("All Uploaded Images: $uploadedImageUrls");

    _fetchVendorCategory();
    fetchProductData();


  }

  Future<void> fetchGroupData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getGroupBySubcat.php?vendorid=$vendorId');

    try {
      final response = await http.get(url);
      print("Response Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Response Body Group: $data");

        if (data['groups'] != null) {
          setState(() {
            _selectedCategory = data['selectedCategory'];
            _selectedSubcategory = data['selectedSubCategory'];
            _categoryId = data['catid'] != null ? data['catid'].toString() : '';  // Ensure it's not null
            _subcategoryId = data['subcatid'] != null ? data['subcatid'].toString() : '';
            _groups = List<Map<String, dynamic>>.from(data['groups']);
          });

          print("✅ Category ID Loaded: $_categoryId");
          print("✅ Subcategory ID Loaded: $_subcategoryId");
        }
      } else {
        print("❌ Failed to fetch groups: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error fetching groups: $e");
    }
  }


  Future<void> _fetchVendorCategory() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

     String apiUrl = 'https://www.savieshclub.com/restapi/vendor/getVendorCategory.php?id=$vendorId';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      print('Response Body: ${response.body}'); // Debugging

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['status'] == 'success' && responseData['data'] != null) {
          setState(() {
            _selectedCategory = responseData['data']['category'];
            _selectedSubcategory = responseData['data']['subcategory'];
          });
        } else {
          setState(() {
            _selectedCategory = 'No Category Found';
            _selectedSubcategory = 'No Subcategory Found';
          });
        }
      } else {
        setState(() {
          _selectedCategory = 'Error Loading Data';
          _selectedSubcategory = 'Error Loading Data';
        });
      }
    } catch (e) {
      setState(() {
        _selectedCategory = 'Error: $e';
        _selectedSubcategory = 'Error: $e';
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path); // Store the picked file as a File
        _selectedImages.add(pickedFile.path); // Add the file path (String) to the list
      });
    }
  }

  Future<void> updateProduct() async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/editProduct.php';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    String? vendorId = prefs.getString('vendor_id'); // vendor_id को पढ़ें

    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User email not found. Please log in again.')),
      );
      return;
    }

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }




    String imageUrl = uploadedImageUrl.isNotEmpty ? uploadedImageUrl : ''; // Use uploaded image URL

    List<Map<String, String>> mediaList = [];
    if (imageUrl.isNotEmpty) {
      mediaList.add({
        "type": "image",
        "url": imageUrl,
        "thumbnail": imageUrl,
      });
    }

    final Map<String, dynamic> requestData = {
      "id": widget.productId,
      "shopid": 1,
      "product": _productNameController.text,
      "subheading": _productsubController.text,
      "content": _productContentController.text,
      "feature": _productfatureController.text,
      "rprice": _RpriceController.text,
      "sprice": _SpriceController.text,
      "rating": "5",
      "color": _colorController.text,
      "size": _sizeController.text,
      "warranty": _warrantyController.text,
      "stock": _stockNumbController.text, //TODO text box number only
      "packof": _selectedUnit,//TODO UNIT DROPDOWN
      "image": imageUrl,
      "groupId": _selectedGroup, // ✅ Send Group ID
      "groupName": _groups.firstWhere((group) => group['id'].toString() == _selectedGroup, orElse: () => {'groupName': ''})['groupName'], // ✅ Send Group Name
      "category": _selectedCategory,
      "categoryid": _categoryId,  // ✅ Now it is properly set
      "subcategory": _selectedSubcategory,
      "subcategoryid": _subcategoryId,  // ✅ Now it is properly set
      "brand": _brandController.text,
      "stockoption": _selectedStockStatus, //TODO dropDown yes or no
      "email": email,
      "merchant_id": vendorId,
      "media": mediaList,
    };

    print('Final Request Datap: ${json.encode(requestData)}');
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.put(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestData),
      );

      if (response.statusCode == 200) {
        print('Product updated successfully!');
        print('Response Body: ${response.body}');

        // Navigate to the next screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ProductServiceListScreen(),
          ),
        );
      } else {
        print('Failed to update product. Status Code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error updating product: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    if (email != null) {
      setState(() {
        _emailController.text = email;
      });
    }
  }

  Future<void> _addProduct() async {
    final url = 'https://www.savieshclub.com/restapi/vendor/addProduct.php';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User email not found. Please log in again.')),
      );
      return;
    }

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    if (_categoryId == null || _categoryId!.isEmpty || _subcategoryId == null || _subcategoryId!.isEmpty) {
      print("❌ ERROR: Category ID or Subcategory ID is NULL!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category or Subcategory ID is missing. Please refresh.')),
      );
      return;
    }


    setState(() {
      isLoading = true;
    });

    // Create mediaList based on uploaded image URLs
    List<Map<String, String>> mediaList = [];
    for (var imageUrl in uploadedImageUrls) {
      mediaList.add({
        "type": "image",
        "url": imageUrl,      // Image URL from the uploaded images
        "thumbnail": imageUrl, // Use the same URL for the thumbnail
      });
    }

    final data = {
      "shopid": 1,
      "product": _productNameController.text,
      "subheading": _productsubController.text,
      "content": _productContentController.text,
      "feature": _productfatureController.text,
      "rprice": _RpriceController.text,
      "sprice": _SpriceController.text,
      "rating": "5",
      "color": _colorController.text,
      "size": _sizeController.text,
      "warranty": _warrantyController.text,
      "stock": _stockNumbController.text,
      "image": uploadedImageUrls.isNotEmpty ? uploadedImageUrls[0] : '', // Use the first image URL for the main image
      "packof": _selectedUnit,
      "email": email,
      "category": _selectedCategory, // Send selected category name
      "categoryid": _categoryId,  // ✅ Now it is properly set
      "subcategory": _selectedSubcategory, // Send selected subcategory name
      "subcategoryid": _subcategoryId,  // ✅ Now it is properly set
      "groupId": _selectedGroup, // ✅ Send Group ID
      "groupName": _groups.firstWhere((group) => group['id'].toString() == _selectedGroup, orElse: () => {'groupName': ''})['groupName'], // ✅ Send Group Name
      "brand": _brandController.text,
      "stockoption": _selectedStockStatus,
      "merchant_id": vendorId, //
      "media": mediaList,  // Add the media list with uploaded image URLs
    };

    print("Request Body (addProduct): ${jsonEncode(data)}"); //

    // Send the data to the server using POST method
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    setState(() {
      isLoading = false;
    });

    print('Response Status Code: ${response.statusCode}'); // ✅ Log for API status
    print('Response Body product data: ${response.body}'); // ✅ Log for API response

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product added successfully!')),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ProductServiceListScreen()),
      );
    } else {
      print('Failed to add product: ${response.statusCode}');
      print('Error Response Body: ${response.body}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add product!')),
      );
    }
  }

  Future<void> fetchProductData() async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/getProductById.php?id=${widget.productId}';

    // Start loading immediately
    setState(() {
      isLoading = true; // Show the loader when fetching the data
    });

    try {
      final response = await http.get(Uri.parse(apiUrl));

      // Log the full response body
      print("Full API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        setState(() {
          productData = json.decode(response.body); // Parse JSON response
        });


        // Populate form fields using the response data
        if (productData != null) {
          var product = productData!['product'];

          _productNameController.text = product['product'] ?? '';
          _productsubController.text = product['subheading'] ?? '';
          _productContentController.text = product['content'] ?? '';
          _productfatureController.text = product['feature'] ?? '';
          _RpriceController.text = product['rprice'].toString() ?? '';
          _SpriceController.text = product['sprice'].toString() ?? '';
          _categoryController.text = product['category'] ?? '';
          _subcategoryController.text = product['subcategory'] ?? '';
          _selectedStockStatus = product['stockoption']?? '';
          _brandController.text = product['brand'] ?? '';
          _stockController.text = product['stock'].toString() ?? '';
          _selectedUnit = product['packof'].toString() ?? '';
          _colorController.text = product['color'] ?? '';
          _sizeController.text = product['size'] ?? '';
          _warrantyController.text = product['warranty'] ?? '';
          _ratingController.text = product['rating'].toString() ?? '';
          _emailController.text = product['email'] ?? '';
          _selectedGroup= product['groupId'].toString()??'';

          // Store all image URLs in _selectedImages list
          if (productData!['media'] != null && productData!['media'].isNotEmpty) {
            setState(() {
              _selectedImages = productData!['media']
                  .map<String>((media) => media['media_url'].toString()) // Extract media_url from each media
                  .toList();
            });

            print("Extracted Image URLs: $_selectedImages"); // Log the selected image URLs
          }
        }

        // Stop loading after data is fully processed
        setState(() {
          isLoading = false;
        });
      } else {
        print('Failed to load product data. Status Code: ${response.statusCode}');
        print('Response Body (Error): ${response.body}'); // Log error response
        setState(() {
          isLoading = false; // Stop loading in case of failure
        });
      }
    } catch (error) {
      print('Error fetching product data: $error');
      setState(() {
        isLoading = false; // Stop loading in case of an error
      });
    }
  }

  Future<void> uploadImage() async {
    if (_selectedImage == null) return;  // Ensure image is selected

    setState(() => isLoading = true);
    try {

      int originalSize = _selectedImage!.lengthSync();
      print("Original Image Size: ${originalSize / 1024} KB");

      // Compress the image using the ImageCompressor class
      File compressedFile = await ImageCompressor.compressImage(_selectedImage!);

      // Print compressed image size
      int compressedSize = compressedFile.lengthSync();
      print("Compressed Image Size: ${compressedSize / 1024} KB");

      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');



      // Upload file using the correct file path from _selectedImage
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', compressedFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        String imageUrl = data['data']['url']; // Get uploaded image URL
        uploadedImageUrls.add(imageUrl); // Add to the list of uploaded image URLs
        print("uploadedImageUrls: $uploadedImageUrls");
      } else {
        print("Failed to upload image: ${data['message']}");
      }
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.productId != null && widget.productId != 0 ? "Update Product" : "Add Product", // Conditional title
          style: TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body:  isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
      :SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 22),

              SizedBox(height: 18),

              // Use SingleChildScrollView for the TabBarView content to allow scrolling
              Container(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height+1065, // Adjust height dynamically
                    width: double.infinity,
                    child: _buildProductUI(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              spreadRadius: 1,
              offset: Offset(0, -2),
            )
          ],
        ),
        child: ElevatedButton(
          onPressed: widget.productId != null ? updateProduct : _addProduct, // Choose function dynamically
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
          ),
          child: Text(
            widget.productId != null ? 'Update Product' : 'Add Product', // Change button text
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }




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
            showModalBottomSheet(
              context: context,
              builder: (context) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.photo),
                      title: Text('Pick from Gallery'),
                      onTap: () async {
                        Navigator.pop(context); // Close the modal
                        await _pickImage(ImageSource.gallery); // Pick image from gallery
                        if (_selectedImage != null) {
                          uploadImage(); // Upload image if one is selected
                        }
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.camera_alt),
                      title: Text('Take a Photo'),
                      onTap: () async {
                        Navigator.pop(context); // Close the modal
                        await _pickImage(ImageSource.camera); // Take a photo
                        if (_selectedImage != null) {
                          uploadImage(); // Upload image if one is selected
                        }
                      },
                    ),
                  ],
                );
              },
            );
          },
          child: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ..._selectedImages.map((imagePath) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: imagePath.startsWith('http') // Check if the path is a URL
                            ? Image.network(
                          imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.error, color: Colors.red),
                        )
                            : Image.file(
                          File(imagePath),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  }).toList(),
                  if (_selectedImages.length < 5)
                    GestureDetector(
                      onTap: () async {
                        await _pickImage(ImageSource.gallery);
                        if (_selectedImage != null) {
                          uploadImage();
                        }
                      },
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Color(0xFCFDDECB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Icon(Icons.add, color: Colors.red),
                      ),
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

        SizedBox(height: 9),

        TextField(
          controller: _productNameController,
          decoration: InputDecoration(
            labelText: 'Enter Product Name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        SizedBox(height: 13),

        Text(
          'SUBHEADING',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),

        TextField(
          controller: _productsubController,
          decoration: InputDecoration(
            labelText: 'Enter Product subheading',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        SizedBox(height: 13),
        Text(
          'FEATURES',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),

        TextField(
          controller:_productfatureController,
          decoration: InputDecoration(
            labelText: 'Enter Product Features',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        SizedBox(height: 13),

        Text(
          'CONTENT',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _productContentController,
          decoration: InputDecoration(
            labelText: 'Enter Product Content',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 3,
        ),
        SizedBox(height: 13),

        Text(
          'PRICE',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 9),

        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _SpriceController,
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
                controller: _RpriceController,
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

        SizedBox(height: 13),

        Text(
          'CATEGORY',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            labelText: 'Category',
          ),
          items: _selectedCategory != null
              ? [
            DropdownMenuItem<String>(
              value: _selectedCategory,
              child: Text(_selectedCategory!),
            ),
          ]
              : [],
          onChanged: null, // ❌ Disabled Editing
        ),
        SizedBox(height: 13),

        Text(
          'SUBCATEGORY',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),

        DropdownButtonFormField<String>(
          value: _selectedSubcategory,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            labelText: 'Subcategory',
          ),
          items: _selectedSubcategory != null
              ? [
            DropdownMenuItem<String>(
              value: _selectedSubcategory,
              child: Text(_selectedSubcategory!),
            ),
          ]
              : [],
          onChanged: null, // ❌ Disabled Editing
        ),

        SizedBox(height: 13),

        Text(
          'Group',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),

        DropdownButtonFormField<String>(
          value: _selectedGroup,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            labelText: 'Group',
          ),
          items: _groups.map((group) {
            return DropdownMenuItem<String>(
              value: group['id'].toString(), // Store group ID
              child: Text(group['groupName']), // Display group name
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedGroup = newValue;
            });
          },
        ),
        SizedBox(height: 13),

        Text(
          'BRAND',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _brandController,
          decoration: InputDecoration(
            labelText: 'brand Name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),

        SizedBox(height: 13),

        Text(
          'UNIT',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),


        DropdownButtonFormField<String>(
          value: _selectedUnit, // Ensure this is initialized
          decoration: InputDecoration(
            labelText: 'Select Unit',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          items: productUnits.map((String unit) {
            return DropdownMenuItem<String>(
              value: unit,
              child: Text(unit),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedUnit = newValue!;
            });
          },
        ),

        SizedBox(height: 13),



        Text(
          'STOCK',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        DropdownButtonFormField<String>(
          value: _selectedStockStatus, // Make sure this is initialized
          decoration: InputDecoration(
            labelText: 'In Stock or Not',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          items: ['Yes', 'No'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedStockStatus = newValue!;
            });
          },
        ),

        SizedBox(height: 13),

        Text(
          'NUMBER Of PRODUCT',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _stockNumbController,
          decoration: InputDecoration(
            labelText: 'Stock Quantity',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),
        SizedBox(height: 13),

        Text(
          'COLOR',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _colorController,
          decoration: InputDecoration(
            labelText: 'Enter Color',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),
        SizedBox(height: 13),

        Text(
          'SIZE',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _sizeController,
          decoration: InputDecoration(
            labelText: 'Enter Size',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),
        SizedBox(height: 13),

        Text(
          'WARRANTY',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _warrantyController,
          decoration: InputDecoration(
            labelText: 'Enter Warranty',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),
        SizedBox(height: 13),

        Text(
          'EMAIL',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        TextField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: 'Registered Email',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          readOnly: true, // ✅ इसे Non-Editable बनाया गया है
        ),





      ],
    );
  }


}
