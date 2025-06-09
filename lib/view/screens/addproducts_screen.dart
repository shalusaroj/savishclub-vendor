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

  const AddProductsScreen({Key? key, this.productId}) : super(key: key);

  @override
  State<AddProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<AddProductsScreen>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _productsubController = TextEditingController();
  final TextEditingController _productfatureController =
      TextEditingController();
  final TextEditingController _productContentController =
      TextEditingController();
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

  bool _hasAttributes = false;
  List<Map<String, dynamic>> _attributes = [];

  List<String> uploadedImageUrls = [];
  bool isLoading = false;
  String uploadedImageUrl = '';
  Map<String, dynamic>? productData;
  String? _selectedCategory;
  String? _selectedSubcategory;
  String? _selectedGroupName;
  bool _isButtonDisabled = false;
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
    img.Image resizedImage =
        img.copyResize(image, width: 1000); // Adjust width as needed

    // Encode the image as PNG (lossless) or high-quality JPG
    List<int> compressedBytes =
        img.encodeJpg(resizedImage, quality: 95); // Change to PNG if needed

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

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/getGroupBySubcat.php?vendorid=$vendorId');

    print('requested GroupUrl $url');

    try {
      final response = await http.get(url,headers: {
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0',
      },);
      print("Response Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Response Body Group: $data");

        if (data['groups'] != null) {
          setState(() {
            _selectedCategory = data['selectedCategory'];
            _selectedSubcategory = data['selectedSubCategory'];
            _categoryId = data['catid'] != null
                ? data['catid'].toString()
                : ''; // Ensure it's not null
            _subcategoryId =
                data['subcatid'] != null ? data['subcatid'].toString() : '';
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

    String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/getVendorCategory.php?id=$vendorId';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      print('Response Body: ${response.body}'); // Debugging

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['status'] == 'success' &&
            responseData['data'] != null) {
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
        _selectedImage =
            File(pickedFile.path); // Store the picked file as a File
        _selectedImages
            .add(pickedFile.path); // Add the file path (String) to the list
      });
    }
  }

  Future<void> updateProduct() async {
    print('updateProduct: called');
    final String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/editProduct.php';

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

    String imageUrl = uploadedImageUrl.isNotEmpty
        ? uploadedImageUrl
        : ''; // Use uploaded image URL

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
      "stock": _stockNumbController.text,
      //TODO text box number only
      "packof": _selectedUnit,
      //TODO UNIT DROPDOWN
      "image": imageUrl,
      "groupId": _selectedGroup,
      // ✅ Send Group ID
      "groupName": _groups.firstWhere(
          (group) => group['id'].toString() == _selectedGroup,
          orElse: () => {'groupName': ''})['groupName'],
      // ✅ Send Group Name
      "category": _selectedCategory,
      "categoryid": _categoryId,
      // ✅ Now it is properly set
      "subcategory": _selectedSubcategory,
      "subcategoryid": _subcategoryId,
      // ✅ Now it is properly set
      "brand": _brandController.text,
      "stockoption": _selectedStockStatus,
      //TODO dropDown yes or no
      "email": email,
      "merchant_id": vendorId,
      "media": mediaList,
      "attributes": _attributes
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
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.black, // Dark background
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text(
                'Success',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: const Text(
                'Product added successfully',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      color: Colors.amber, // Accent color for better visibility
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true); // Pop again with true
                  },
                ),
              ],
            );
          },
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

  Future<void> fetchProductData() async {
    final String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/getProductById.php?id=${widget.productId}';

    setState(() {
      isLoading = true;
    });

    print('Fetching from: $apiUrl');

    try {
      final response = await http.get(Uri.parse(apiUrl));
      print("Full API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          productData = data;
        });

        if (productData != null) {
          var product = productData!['product'];

          _productNameController.text = product['product'] ?? '';
          _productsubController.text = product['subheading'] ?? '';
          _productContentController.text = product['content'] ?? '';
          _productfatureController.text = product['feature'] ?? '';
          _RpriceController.text = product['rprice'].toString();
          _SpriceController.text = product['sprice'].toString();
          _categoryController.text = product['category'] ?? '';
          _subcategoryController.text = product['subcategory'] ?? '';
          _selectedStockStatus = product['stockoption'] ?? '';
          _brandController.text = product['brand'] ?? '';
          _stockNumbController.text = product['stock'].toString();
          _selectedUnit = product['packof'].toString();
          _colorController.text = product['color'] ?? '';
          _sizeController.text = product['size'] ?? '';
          _warrantyController.text = product['warranty'] ?? '';
          _ratingController.text = product['rating'].toString();
          _emailController.text = product['email'] ?? '';
          _selectedGroup = product['groupId'].toString();

          // Populate image list
          if (productData!['media'] != null &&
              productData!['media'].isNotEmpty) {
            _selectedImages = productData!['media']
                .map<String>((media) => media['media_url'].toString())
                .toList();
          }

          // Populate attributes
          if (productData!['attributes'] != null &&
              productData!['attributes'].isNotEmpty) {
            _attributes = productData!['attributes'].map<Map<String, dynamic>>((attr) {
              return {
                'key': attr['attribute_key'] ?? '',
                'value': attr['attribute_value'] ?? '',
                'rprice': attr['rprice'].toString(),
                'dprice': attr['dprice'].toString(),
                'stock': attr['stock'].toString(),
                'sku': attr['sku'] ?? '',
                'is_default': attr['is_default'].toString() == '1',
              };
            }).toList();

            _hasAttributes = true;
          } else {
            _hasAttributes = false;
          }
        }

        setState(() {
          isLoading = false;
        });
      } else {
        print('Failed to load product data. Status Code: ${response.statusCode}');
        print('Response Body (Error): ${response.body}');
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      print('Error fetching product data: $error');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> uploadImage() async {
    if (_selectedImage == null) return; // Ensure image is selected

    setState(() => isLoading = true);
    try {
      int originalSize = _selectedImage!.lengthSync();
      print("Original Image Size: ${originalSize / 1024} KB");

      // Compress the image using the ImageCompressor class
      File compressedFile =
          await ImageCompressor.compressImage(_selectedImage!);

      // Print compressed image size
      int compressedSize = compressedFile.lengthSync();
      print("Compressed Image Size: ${compressedSize / 1024} KB");

      var uri =
          Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');

      // Upload file using the correct file path from _selectedImage
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(
            await http.MultipartFile.fromPath('image', compressedFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        String imageUrl = data['data']['url']; // Get uploaded image URL
        uploadedImageUrls
            .add(imageUrl); // Add to the list of uploaded image URLs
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

  Future<void> submitProduct() async {

    print('addProduct: called');
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/addProduct.php');

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    String? vendorId = prefs.getString('vendor_id');

    String? firstMediaUrl = uploadedImageUrls.isNotEmpty ? uploadedImageUrls.first : null;

    final body = {
      "merchant_id": vendorId.toString(), // Replace with dynamic value if needed
      "product": _productNameController.text,
      "subheading": _productsubController.text,
      "content": _productContentController.text,
      "feature": _productfatureController.text,
      "rprice": double.tryParse(_RpriceController.text) ?? 0.0,
      "sprice": double.tryParse(_SpriceController.text) ?? 0.0,
      "color": _colorController.text,
      "size": _sizeController.text,
      "warranty": _warrantyController.text,
      "packof": _selectedUnit.toString(),
      "stock": _stockNumbController.text,
      "image": firstMediaUrl,
      "category": _selectedCategory,
      "subcategory": _selectedSubcategory,
      "brand": _brandController.text,
      "stockoption": _selectedStockStatus ?? "available",
      "email": _emailController.text,
      "groupId": int.tryParse(_selectedGroup ?? '0') ?? 0,
      "groupName": _selectedGroupName,
      "rating": 5,
      "categoryid": int.tryParse(_categoryId ?? '0') ?? 0,
      "subcategoryid": int.tryParse(_subcategoryId ?? '0') ?? 0,
      "has_attributes": _hasAttributes ? 1 : 0,
      "media": uploadedImageUrls.map((url) => {
        "type": url.endsWith('.mp4') ? "video" : "image",
        "url": url,
        if (url.endsWith('.mp4'))
          "thumbnail": url.replaceAll('.mp4', '_thumb.jpg')
      }).toList(),
      "attributes": _attributes
    };

    print('requestBody:: $body');

    print('attributes :: $_attributes');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 && responseData['status'] == 'success') {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Success'),
              content: const Text('Product added successfully'),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true); // Pop again with true
                  },
                ),
              ],
            );
          },
        );
      }
      else {
        print('Failed to add product: ${responseData['message']}');
        // Handle failure: show error to user
      }
    } catch (e) {
      print('Error submitting product: $e');
      // Show error to user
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 60),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Row(
                  children: [
                    BackButtonWidget(),
                    SizedBox(width: 75),
                    Center(
                      child: Text(
                        widget.productId != null && widget.productId != 0
                            ? "Update Product"
                            : "Add Product", // Conditional title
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
                  child: _buildProductUI(),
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
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 22),
          child: GestureDetector(
            onTap: _isButtonDisabled ? null : () async { // Disable if _isButtonDisabled is true
              setState(() {
                _isButtonDisabled = true; // Disable the button immediately
              });

              try {
                if (widget.productId != null) {
                  await updateProduct();
                } else {
                  await submitProduct();
                }
              } catch (e) {
                print('Error: $e');
                // Optionally show an error message
              } finally {
                // Re-enable the button after the operation completes (or fails)
                setState(() {
                  _isButtonDisabled = false;
                });
              }
            },
            child: Container(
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
                SizedBox(
                  height: 18,
                ),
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
                                  border:
                                      Border.all(color: Colors.grey.shade300),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: imagePath.startsWith('http')
                                      ? Image.network(
                                          imagePath,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Icon(Icons.error,
                                                      color: Colors.red),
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
                                child:
                                    Icon(Icons.add, color: Color(0xFF754705)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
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

            decoration: InputDecoration(
              hintText: 'Enter Product Name',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _productsubController,
            style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration(
              hintText: 'Enter Product subheading',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _productfatureController,
            style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration(
              hintText: 'Enter Product Features',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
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
            decoration: InputDecoration(
              hintText: 'Enter Product Content',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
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
                  decoration: InputDecoration(
                    hintText: 'SPrice',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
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
                  decoration: InputDecoration(
                    hintText: 'RPrice',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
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
              style: TextStyle(color: Color(0xFF999999)),
              // 👈 Selected value color
              items: _selectedCategory != null
                  ? [
                      DropdownMenuItem<String>(
                        value: _selectedCategory,
                        child: Text(
                          _selectedCategory!,
                          style: TextStyle(
                              color:
                                  Color(0xFF999999)), // 👈 Menu item text color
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
              style: TextStyle(color: Color(0xFF999999)),
              // 👈 Selected value color

              items: _selectedSubcategory != null
                  ? [
                      DropdownMenuItem<String>(
                        value: _selectedSubcategory,
                        child: Text(
                          _selectedSubcategory!,
                          style: TextStyle(
                              color:
                                  Color(0xFF999999)), // 👈 Menu item text color
                        ),
                      ),
                    ]
                  : [],
              onChanged: null,
              hint: Text(
                'Subcategory',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedGroup,
              style: const TextStyle(color: Colors.white), // 👈 Selected text color
              dropdownColor: Colors.black, // 👈 Background color of dropdown list
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGroup = newValue;
                  _selectedGroupName = _groups.firstWhere(
                        (group) => group['id'].toString() == _selectedGroup,
                  )?['groupName'];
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
            decoration: InputDecoration(
              hintText: 'Brand Name',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedUnit,
              style: const TextStyle(color: Colors.white),
              // 👈 Selected text color
              dropdownColor: Colors.black,
              // 👈 Dropdown list background color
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
                    style: const TextStyle(
                        color: Colors.white), // 👈 Menu item text color
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          height: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Stock Status',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStockStatus,
                  style: const TextStyle(color: Colors.white),
                  dropdownColor: Colors.black,
                  isExpanded: true,
                  // 👈 Ensures it fills width inside container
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
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _stockNumbController,
            style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration(
              hintText: 'Stock Quantity',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _colorController,
            style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration(
              hintText: 'Enter Color',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _sizeController,
            style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration(
              hintText: 'Enter Size',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _warrantyController,
            style: TextStyle(color: Color(0xFF999999)),
            decoration: InputDecoration(
              hintText: 'Enter Warranty',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
        SwitchListTile(
          title: Text("Has Attributes?", style: TextStyle(color: Colors.white)),
          value: _hasAttributes,
          activeColor: Color(0xFF754705),
          onChanged: (val) {
            setState(() {
              _hasAttributes = val;
              if (_attributes.isEmpty && val) {
                _attributes.add(_createEmptyAttribute());
              }
            });
          },
        ),
        if (_hasAttributes)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ..._attributes.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> attr = entry.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: attr['key'],
                                isExpanded: true,
                                hint: Text('Attribute Key',
                                    style: TextStyle(color: Colors.white70)),
                                dropdownColor: Colors.black,
                                onChanged: (val) {
                                  setState(() {
                                    attr['key'] = val!;
                                  });
                                },
                                items: ['size', 'color', 'brand', 'custom']
                                    .map((type) {
                                  return DropdownMenuItem<String>(
                                    value: type,
                                    child: Text(type,
                                        style: TextStyle(color: Colors.white)),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: TextField(
                              controller: TextEditingController(text: attr['value']),
                              onChanged: (val) => attr['value'] = val,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'Value',
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: TextField(
                              controller: TextEditingController(text: attr['rprice']),
                              onChanged: (val) => attr['rprice'] = val,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'RPrice',
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: TextField(
                              controller: TextEditingController(text: attr['dprice']),
                              onChanged: (val) => attr['dprice'] = val,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'DPrice',
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: TextField(
                              controller: TextEditingController(text: attr['stock']),
                              onChanged: (val) => attr['stock'] = val,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'Stock',
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: TextField(
                              controller: TextEditingController(text: attr['sku']),
                              onChanged: (val) => attr['sku'] = val,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'SKU',
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: Row(
                              children: [
                                Text("Default",
                                    style: TextStyle(color: Colors.white)),
                                Checkbox(
                                  value: attr['is_default'] ?? false,
                                  onChanged: (val) {
                                    setState(() {
                                      attr['is_default'] = val!;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _attributes.removeAt(index);
                          });
                        },
                        icon: Icon(Icons.delete, color: Colors.red),
                        label:
                            Text("Remove", style: TextStyle(color: Colors.red)),
                      ),
                    ),
                    Divider(color: Colors.white24),
                  ],
                );
              }).toList(),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _attributes.add(_createEmptyAttribute());
                    });
                  },
                  icon: Icon(Icons.add, color: Colors.white),
                  // Icon color
                  label: Text("Add Attribute",
                      style: TextStyle(color: Colors.white)),
                  // Text color
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF987E59), // Background color
                    foregroundColor: Colors.white, // Splash + focus color
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _emailController,
            style: TextStyle(color: Color(0xFF999999)),
            readOnly: true,
            decoration: InputDecoration(
              hintText: 'Registered Email',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Map<String, dynamic> _createEmptyAttribute() {
    return {
      'key': null,
      'value': '',
      'rprice': '',
      'dprice': '',
      'stock': '',
      'sku': '',
      'is_default': false,
    };
  }

  final TextStyle labelStyle = TextStyle(
    color: const Color(0xFF999999),
    fontSize: 14,
    fontFamily: 'Urbanist',
    fontWeight: FontWeight.w500,
  );
}
