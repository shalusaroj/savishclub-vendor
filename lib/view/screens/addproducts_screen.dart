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

import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'product_service_list.dart';

class AddProductsScreen extends StatefulWidget {
  final int? productId;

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
      backgroundColor: Colors.black,
      body:  SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 60),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Row(
                  children:  [
                    BackButtonWidget(),
                    SizedBox(width: 75),
                    Center(
                      child: Text(
                        widget.productId != null && widget.productId != 0 ? "Update Product" : "Add Product", // Conditional title
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),
              Container(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height+600, // Adjust height dynamically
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
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.12,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              const Color(0x19676767),
            ],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          border: const Border(
            top: BorderSide(width: 1, color: Color(0x5B999999)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
          child: Column(
            children: [
              Container(
                height: 49,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                ),
                child: FittedBox(
                  child: Text(
                    widget.productId != null ? 'Update Product' : 'Add Product',
                    style: const TextStyle(
                      color: Color(0xFF545454),
                      fontSize: 16,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w600,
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



  Widget buildThemedContainer({required Widget child, double height = 55}) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 1,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: child,
    );
  }


  Widget _buildProductUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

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
                        Navigator.pop(context);
                        await _pickImage(ImageSource.gallery);
                        if (_selectedImage != null) {
                          uploadImage();
                        }
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.camera_alt),
                      title: Text('Take a Photo'),
                      onTap: () async {
                        Navigator.pop(context);
                        await _pickImage(ImageSource.camera);
                        if (_selectedImage != null) {
                          uploadImage();
                        }
                      },
                    ),
                  ],
                );
              },
            );
          },
          child: Container(
            width: double.infinity,
            height: 180,
            padding: EdgeInsets.all(10),
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment(0.50, -1.64),
                end: Alignment(0.50, 1.00),
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  width: 1,
                  color: const Color(0x5BD4AD55),
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              shadows: [
                BoxShadow(
                  color: Color(0x1C000000),
                  blurRadius: 2,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Add image',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: const Color(0xFFE6E6E6),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                SizedBox(height: 18,),
                Center(
                  child: Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ..._selectedImages.map((imagePath) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6.0),
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: imagePath.startsWith('http')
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
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Color(0xFF987E59),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Color(0xFF70460A)),
                                ),
                                alignment: Alignment.center,
                                child: Icon(Icons.add, color: Color(0xFF754705)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 8,),

                Center(
                  child: Text(
                    'CLICK TO\nUPLOAD IMAGE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF999999),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),



        SizedBox(height: 40),
        buildThemedContainer(
          child: TextField(
            controller: _productNameController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line

            decoration: InputDecoration.collapsed(hintText: 'Enter Product Name'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _productsubController,
             style: TextStyle(color:Color(0xFF999999)),
            decoration: InputDecoration.collapsed(hintText: 'Enter Product subheading'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _productfatureController,
          style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration.collapsed(hintText: 'Enter Product Features'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          height: 100,
          child: TextField(
            controller: _productContentController,
            style: TextStyle(color: Color(0xFF999999)),
            maxLines: null,
            expands: true,
            decoration: InputDecoration.collapsed(hintText: 'Enter Product Content'),
          ),
        ),

        SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              flex: 3,
              child: buildThemedContainer(
                child: TextField(
                  controller: _SpriceController,
                  style: TextStyle(color: Color(0xFF999999)),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration.collapsed(hintText: 'SPrice'),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: buildThemedContainer(
                child: TextField(
                  controller: _RpriceController,
                  style: TextStyle(color: Color(0xFF999999)),

                  keyboardType: TextInputType.number,
                  decoration: InputDecoration.collapsed(hintText: 'RPrice'),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              style: TextStyle(color: Color(0xFF999999)), // 👈 Selected value color
              items: _selectedCategory != null
                  ? [
                DropdownMenuItem<String>(
                  value: _selectedCategory,
                  child: Text(
                    _selectedCategory!,
                    style: TextStyle(color: Color(0xFF999999)), // 👈 Menu item text color
                  ),
                ),
              ]
                  : [],
              onChanged: null,
              hint: Text(
                'Category',
                style: TextStyle(color: Colors.white70), // 👈 Hint text color
              ),
            ),
          ),
        ),


        SizedBox(height: 16),

        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedSubcategory,
              style: TextStyle(color: Color(0xFF999999)), // 👈 Selected value color

              items: _selectedSubcategory != null
                  ? [
                DropdownMenuItem<String>(
                  value: _selectedSubcategory,
                  child: Text(_selectedSubcategory!,
                    style: TextStyle(color: Color(0xFF999999)), // 👈 Menu item text color
                  ),
                ),
              ]
                  : [],
              onChanged: null,
              hint: Text('Subcategory',style: TextStyle(color: Colors.white70), ),
            ),
          ),
        ),

        SizedBox(height: 16),


        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedGroup,
              style: const TextStyle(color: Colors.white), // 👈 Selected text color
              dropdownColor: Colors.black,                // 👈 Background color of dropdown list
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGroup = newValue;
                });
              },
              hint: const Text(
                'Select Group',
                style: TextStyle(color: Colors.white70),
              ),
              items: _groups.map((group) {
                return DropdownMenuItem<String>(
                  value: group['id'].toString(),
                  child: Text(
                    group['groupName'],
                    style: const TextStyle(color: Colors.white), // 👈 Menu item text color
                  ),
                );
              }).toList(),
            ),
          ),
        ),



    SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _brandController,
            style: TextStyle(color: Color(0xFF999999)),

            decoration: InputDecoration.collapsed(hintText: 'Brand Name'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedUnit,
              style: const TextStyle(color: Colors.white), // 👈 Selected text color
              dropdownColor: Colors.black,                // 👈 Dropdown list background color
              onChanged: (String? newValue) {
                setState(() {
                  _selectedUnit = newValue!;
                });
              },
              hint: const Text(
                'Select Unit',
                style: TextStyle(color: Colors.white70),
              ),
              items: productUnits.map((unit) {
                return DropdownMenuItem<String>(
                  value: unit,
                  child: Text(
                    unit,
                    style: const TextStyle(color: Colors.white), // 👈 Menu item text color
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedStockStatus,
              style: const TextStyle(color: Colors.white), // 👈 Selected item text color
              dropdownColor: Colors.black,                 // 👈 Dropdown background
              onChanged: (String? newValue) {
                setState(() {
                  _selectedStockStatus = newValue!;
                });
              },
              hint: const Text(
                'In Stock or Not',
                style: TextStyle(color: Colors.white70),
              ),
              items: ['Yes', 'No'].map((value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: const TextStyle(color: Colors.white), // 👈 Dropdown item text color
                  ),
                );
              }).toList(),
            ),
          ),
        ),




    SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _stockNumbController,
            style: TextStyle(color: Color(0xFF999999)),

            decoration: InputDecoration.collapsed(hintText: 'Stock Quantity'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _colorController,
            style: TextStyle(color: Color(0xFF999999)),

            decoration: InputDecoration.collapsed(hintText: 'Enter Color'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _sizeController,
            style: TextStyle(color: Color(0xFF999999)),

            decoration: InputDecoration.collapsed(hintText: 'Enter Size'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _warrantyController,
            style: TextStyle(color: Color(0xFF999999)),

            decoration: InputDecoration.collapsed(hintText: 'Enter Warranty'),
          ),
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _emailController,
            style: TextStyle(color: Color(0xFF999999)),

            readOnly: true,
            decoration: InputDecoration.collapsed(hintText: 'Registered Email'),
          ),
        ),



      ],
    );
  }

  final TextStyle labelStyle = TextStyle(
    color: const Color(0xFF999999),
    fontSize: 14,
    fontFamily: 'Urbanist',
    fontWeight: FontWeight.w500,
  );

}
