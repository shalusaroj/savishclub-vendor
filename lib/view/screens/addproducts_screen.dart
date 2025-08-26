import 'dart:convert';
import 'dart:ui';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';
import 'BarcodeScannerScreen.dart';
import 'helper/hasInternetConnection.dart';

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
  final TextEditingController gstController = TextEditingController();
  final TextEditingController vatController = TextEditingController();
  final TextEditingController barcodeController = TextEditingController();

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
  String? _selectedUnit = 'Select Unit'; // Default value or null
  List<Map<String, dynamic>> _groups = [];
  String? _groupError;

  String? _selectedGroup;
  String? _categoryId;
  String? _subcategoryId;
  bool isUploading = false;

  List<String> productUnits = [
    'Select Unit',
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
  int? _editingImageIndex;


  @override
  void initState() {
    super.initState();
    fetchGroupData();
    _loadEmail();

    print("Received product ID: ${widget.productId}");
    print("All Uploaded Images before fetch: $uploadedImageUrls");

    if (productUnits.isNotEmpty) {
      _selectedUnit = productUnits.first;
    }

    _fetchVendorCategory();
    fetchProductData(); // ✅ Will handle retry inside it
  }

  bool validateInputs() {
    bool ok = true;

    // First clear previous errors
    _groupError = null;
    for (var a in _attributes) {
      a['keyError'] = null;
      a['valueError'] = null; // clear previous value error
    }

    // ── Group selected? ────────────────────────────────────────────
    if (_selectedGroup == null || _selectedGroup!.isEmpty) {
      _groupError = 'Please select a group';
      ok = false;
    }

    // ── Attribute key/value validation ─────────────────────────────
    if (_hasAttributes) {
      for (var a in _attributes) {
        // Key validation
        if (a['key'] == null || a['key'].toString().trim().isEmpty) {
          a['keyError'] = 'Select attribute type';
          ok = false;
        }

        // Value validation
        if (a['value'] == null || a['value'].toString().trim().isEmpty) {
          a['valueError'] = 'Enter a value';
          ok = false;
        }
      }
    }

    // Tell Flutter to rebuild so errors appear
    setState(() {});
    return ok;
  }

  void _showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF101010), // Black background
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo, color: Color(0xFFFEEB89)), // Yellow icon
              title: const Text(
                'Pick from Gallery',
                style: TextStyle(color: Color(0xFFFEEB89)), // Yellow text
              ),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.gallery);
                }
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFFFEEB89)),
              title: const Text(
                'Take a Photo',
                style: TextStyle(color: Color(0xFFFEEB89)),
              ),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
                if (_selectedImage != null) {
                  uploadImage();
                }
              },
            ),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  Future<void> fetchGroupData() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                fetchGroupData();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }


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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                _fetchVendorCategory();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }


    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/getVendorCategory.php?id=$vendorId';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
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
      File newImageFile = File(pickedFile.path);

      setState(() {
        _selectedImage = newImageFile;
        if (_editingImageIndex != null) {
          _selectedImages[_editingImageIndex!] = pickedFile.path;
        } else {
          _selectedImages.add(pickedFile.path);
        }
      });

      await uploadImage().then((_) {
        if (_editingImageIndex != null) {
          // Replace uploaded image URL at same index
          if (uploadedImageUrls.length > _editingImageIndex!) {
            uploadedImageUrls[_editingImageIndex!] = uploadedImageUrls.last;
            uploadedImageUrls.removeLast();
          }
          _editingImageIndex = null;
        }
      });
    }
  }


  Future<void> updateProduct() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                updateProduct();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    print('updateProduct: called');
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/editProduct.php';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    String? vendorId = prefs.getString('vendor_id');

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

    String? firstMediaUrl = uploadedImageUrls.isNotEmpty ? uploadedImageUrls.first : null;

    final Map<String, dynamic> requestData = {
      "id": widget.productId,
      "merchant_id": vendorId.toString(),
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
      "packof": _selectedUnit,
      "image": firstMediaUrl,
      "groupId": _selectedGroup,
      "groupName": _groups.firstWhere(
              (group) => group['id'].toString() == _selectedGroup,
          orElse: () => {'groupName': ''}
      )['groupName'],
      "category": _selectedCategory,
      "categoryid": _categoryId,
      "subcategory": _selectedSubcategory,
      "subcategoryid": _subcategoryId,
      "brand": _brandController.text,
      "stockoption": _selectedStockStatus,
      "email": email,
      "gst": gstController.text,
      "vat": vatController.text,
      "barcode": barcodeController.text,
      "has_attributes": _hasAttributes ? 1 : 0,
      "media": uploadedImageUrls.map((url) {
        final isVideo = url.endsWith('.mp4');
        return {
          "type": isVideo ? "video" : "image",
          "url": url,
          if (isVideo) "thumbnail": url.replaceAll('.mp4', '_thumb.jpg'),
        };
      }).toList(),

      "attributes": _attributes
    };
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    final String prettyJson = encoder.convert(requestData);
    print('🔍 Final Request JSON:\n$prettyJson');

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
        _showDialog(
          context,
          title: 'Success',
          content: 'Product updated successfully',
          onOkay: () {
            Navigator.of(context).pop(); // Close dialog
            Navigator.of(context).pop(true); // Pop to previous screen
          },
        );
      } else {
        print('❌ Failed to update product. Status Code: ${response.statusCode}');
        print('❌ Response body: ${response.body}');
      }
    } catch (error) {
      print('❗ Error updating product: $error');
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

  Future<void> fetchProductData({bool showErrorScreen = true}) async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                fetchProductData();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    final String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/getProductById.php?id=${widget.productId}';

    setState(() {
      isLoading = true;
    });

    print('Fetching from: $apiUrl');

    try {
      final response = await http.get(Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );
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
          gstController.text = product['gst'].toString();
          vatController.text = product['vat'].toString();
          barcodeController.text = product['barcode'].toString();
          if (productData!['media'] != null &&
              productData!['media'].isNotEmpty) {
            List<dynamic> mediaList = productData!['media'];

            _selectedImages = mediaList
                .map<String>((media) => media['media_url'].toString())
                .toList();

            uploadedImageUrls = mediaList
                .map<String>((media) => media['media_url'].toString())
                .toList();

            print("✅ Loaded media for edit: $uploadedImageUrls");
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
                'gst': attr['gst'] ?? '',
                'vat': attr['vat'] ?? '',
                'barcode': attr['barcode']?? '',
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
    if (_selectedImage == null) return;

    setState(() => isUploading = true); // ✅ Only for image uploading
    try {
      int originalSize = _selectedImage!.lengthSync();
      print("Original Image Size: ${originalSize / 1024} KB");

      File compressedFile =
      await ImageCompressor.compressImage(_selectedImage!);

      int compressedSize = compressedFile.lengthSync();
      print("Compressed Image Size: ${compressedSize / 1024} KB");

      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');

      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', compressedFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        String imageUrl = data['data']['url'];
        uploadedImageUrls.add(imageUrl);
        print("uploadedImageUrls: $uploadedImageUrls");
      } else {
        print("Failed to upload image: ${data['message']}");
      }
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      setState(() => isUploading = false); // ✅ Stop loader only after upload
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
      "gst": gstController.text,
      "vat": vatController.text,
      "barcode": barcodeController.text,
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
        _showDialog(
          context,
          title: 'Success',
          content: 'Product added successfully',
          onOkay: () {
            Navigator.of(context).pop(true); // Pop with true to return to previous screen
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

  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent tap outside to dismiss
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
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
                shadows: const [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Color(0xFFFEEB89),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openImageViewer(int startIndex, VoidCallback refreshParent, VoidCallback onImagesChanged) {
    final PageController _pageController = PageController(initialPage: startIndex);
    int currentPage = startIndex;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 400,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          onPageChanged: (index) {
                            setState(() {
                              currentPage = index;
                            });
                          },
                          itemCount: _selectedImages.length,
                          itemBuilder: (context, index) {
                            final imagePath = _selectedImages[index];
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.yellowHead),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: imagePath.startsWith('http')
                                    ? Image.network(imagePath, fit: BoxFit.contain)
                                    : Image.file(File(imagePath), fit: BoxFit.contain),
                              ),
                            );
                          },
                        ),

                        // Delete Icon
                        Positioned(
                          top: 15,
                          right: 15,
                          child: GestureDetector(
                            onTap: () {
                              if (_selectedImages.isNotEmpty) {
                                _selectedImages.removeAt(currentPage);
                                if (uploadedImageUrls.length > currentPage) {
                                  uploadedImageUrls.removeAt(currentPage);
                                }

                                onImagesChanged(); // 🔁 Notify UI above
                                refreshParent();   // 🔁 Rebuild thumbnails

                                if (_selectedImages.isEmpty) {
                                  Navigator.pop(context);
                                } else {
                                  setState(() {
                                    if (currentPage >= _selectedImages.length) {
                                      currentPage = _selectedImages.length - 1;
                                      _pageController.jumpToPage(currentPage);
                                    }
                                  });
                                }
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.delete, color: AppColors.yellowHead, size: 24),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Dot Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_selectedImages.length, (index) {
                      bool isActive = index == currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        width: isActive ? 10 : 6,
                        height: isActive ? 10 : 6,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.yellowHead : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }



  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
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
                                : "Add Product",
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
                      child: _buildProductUI(() {
                        setState(() {}); // This will refresh the UI after an image is deleted or changed
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom > 0
                  ? MediaQuery.of(context).viewInsets.bottom + 16
                  : 32,
            ),
            child: GestureDetector(
              onTap: (_isButtonDisabled || isUploading)
                  ? null
                  : () async {
                setState(() {
                  _isButtonDisabled = true;
                  isLoading = true;
                });

                try {
                  if (!validateInputs()) {
                    setState(() {
                      _isButtonDisabled = false;
                      isLoading = false;
                    });
                    return;
                  }

                  if (widget.productId != null) {
                    await updateProduct();
                  } else {
                    await submitProduct();
                  }
                } catch (e) {
                  print('Error: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('An error occurred. Please try again.'),
                    ),
                  );
                } finally {
                  setState(() {
                    _isButtonDisabled = false;
                    isLoading = false;
                  });
                }
              },
              child: Container(
                height: 49,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  gradient: (_isButtonDisabled || isUploading)
                      ? const LinearGradient(
                    colors: [Colors.grey, Colors.grey],
                  )
                      : const LinearGradient(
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

        // ✅ Loader overlay
        if (isLoading)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFFEC8A),
              ),
            ),
          ),
      ],
    );
  }

  Widget buildThemedContainer({required Widget child, double height = 60}) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0), // ✅ Set vertical: 0
      decoration: sharedContainerDecoration(),
      child: child,
    );
  }

  Widget _buildProductUI(VoidCallback onImagesChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            if (!isLoading) {
              _showImagePickerOptions(context); // Prevent tap during loading
            }
          },
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: 180,
                padding: const EdgeInsets.all(10),
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(0.50, -1.64),
                    end: const Alignment(0.50, 1.00),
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
                    borderRadius: BorderRadius.circular(23),
                  ),
                  shadows: const [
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
                    const Center(
                      child: Text(
                        'Add image',
                        style: TextStyle(
                          color: Color(0xFFE6E6E6),
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ..._selectedImages.asMap().entries.map((entry) {
                              int index = entry.key;
                              String imagePath = entry.value;

                              if (index < 3) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      _openImageViewer(index, () {
                                        setState(() {});
                                      }, onImagesChanged); // Pass image change callback
                                    },

                                    child: _buildImageThumbnail(imagePath),
                                  ),
                                );
                              } else if (index == 3) {
                                int remaining = _selectedImages.length - 3;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      _openImageViewer(3, () {
                                        setState(() {});
                                      }, onImagesChanged);

                                    },
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        _buildImageThumbnail(imagePath),
                                        Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.5),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '+$remaining',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              } else {
                                return const SizedBox.shrink();
                              }
                            }).toList(),

                            // Upload button
                            GestureDetector(
                              onTap: () {
                                if (!isLoading) {
                                  _showImagePickerOptions(context);
                                }
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                margin: const EdgeInsets.only(left: 6),
                                child: Image.asset("assets/images/productadd.png"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'CLICK TO\nUPLOAD IMAGE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Loader overlay
              if (isUploading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellowHead),
                      ),
                    ),
                  ),
                ),

            ],
          ),
        ),
        SizedBox(height: 40),

        buildThemedContainer(
          child: TextField(
            controller: _productNameController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter Product Name',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder( // ✅ Transparent border to allow label float
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "", // Optional: hide counter
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _productsubController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Product Subheading',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _productfatureController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Product Features',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          height: 100,
          child: TextField(
            controller: _productContentController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            maxLines: null,
            expands: true,
            decoration: InputDecoration(
              labelText: 'Product Content',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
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
                  controller: _RpriceController,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'MRP',
                    labelStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    isCollapsed: false,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                    hintText: '',
                    hintStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w400,
                    ),
                    counterText: "",
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: buildThemedContainer(
                child: TextField(
                  controller: _SpriceController,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Sale Price',
                    labelStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    isCollapsed: false,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                    hintText: '',
                    hintStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w400,
                    ),
                    counterText: "",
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
              isExpanded: true, // ✅ This ensures dropdown takes available width
              value: _selectedCategory,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              iconEnabledColor: Colors.grey[500],
              iconDisabledColor: Colors.grey[500],
              items: _selectedCategory != null
                  ? [
                DropdownMenuItem<String>(
                  value: _selectedCategory,
                  child: Text(
                    _selectedCategory!,
                    overflow: TextOverflow.ellipsis, // ✅ Prevents overflow
                    maxLines: 1,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ]
                  : [],
              onChanged: null,
              hint: Text(
                'Category',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedSubcategory,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              iconEnabledColor: Colors.grey[500],
              iconDisabledColor: Colors.grey[500],
              items: _selectedSubcategory != null
                  ? [
                DropdownMenuItem<String>(
                  value: _selectedSubcategory,
                  child: Text(
                    _selectedSubcategory!,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ]
                  : [],
              onChanged: null,
              hint: Text(
                'Subcategory',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),


        SizedBox(height: 16),

        buildThemedContainer(
          height: 90,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              DropdownSearch<Map<String, dynamic>>(
                items: _groups,
                itemAsString: (g) => g['groupName'],
                selectedItem: _groups.firstWhereOrNull(
                      (g) => g['id'].toString() == _selectedGroup?.toString(),
                ),
                compareFn: (a, b) => a['id'].toString() == b['id'].toString(),
                popupProps: PopupProps.menu(
                  showSearchBox: true,
                  showSelectedItems: true,
                  searchFieldProps: TextFieldProps(
                    cursorColor: AppColors.yellowHead,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontFamily: 'Urbanist',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      hintText: "Search Group",
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w400,
                      ),
                      prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.yellowHead),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.yellowHead, width: 2),
                      ),
                    ),
                  ),
                  menuProps: MenuProps(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: AppColors.yellowHead,
                        width: 1.5,
                      ),
                    ),
                  ),
                  emptyBuilder: (context, searchEntry) => Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: Text(
                        "No data found",
                        style: TextStyle(
                          color: AppColors.yellowHead,
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  itemBuilder: (context, item, isSelected) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.yellow.withOpacity(0.3) : Colors.transparent,
                      ),
                      child: Text(
                        item['groupName'],
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
                dropdownDecoratorProps: DropDownDecoratorProps(
                  dropdownSearchDecoration: InputDecoration(
                    border: InputBorder.none,
                  ),
                ),
                onChanged: (Map<String, dynamic>? sel) {
                  setState(() {
                    _selectedGroup = sel?['id']?.toString();
                    _selectedGroupName = sel?['groupName'];
                    _groupError = null; // clear error on change
                  });
                },
                dropdownBuilder: (context, sel) {
                  if (sel != null) {
                    return Text(
                      sel['groupName'],
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }

                  return RichText(
                    text: TextSpan(
                      text: 'Select Group ',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // 🔴 Error message below dropdown if exists
              if (_groupError != null)
                Text(
                  _groupError!,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          ),
        ),



        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _brandController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Brand Name',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownSearch<String>(
            items: productUnits,
            selectedItem: _selectedUnit,
            dropdownDecoratorProps: DropDownDecoratorProps(
              dropdownSearchDecoration: InputDecoration(
                hintText: "Select Unit",
                hintStyle:TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
                filled: true,
                fillColor: Colors.transparent,
                border: InputBorder.none,
              ),
            ),
            dropdownBuilder: (context, selectedItem) {
              return Text(
                selectedItem ?? "Select Unit",
                style: TextStyle(
                  color: Colors.grey[500], // 👈 Selected value text color
                  fontFamily: 'Urbanist',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
            popupProps: PopupProps.menu(
              showSearchBox: true,
              fit: FlexFit.loose,
              constraints: BoxConstraints(maxHeight: 300),
              menuProps: MenuProps(
                backgroundColor: Colors.black, // ✅ dropdown list background color
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: AppColors.yellowHead,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              searchFieldProps: TextFieldProps(
                style: TextStyle(
                  color: Colors.grey[400],
                  fontFamily: 'Urbanist',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: "Search...",
                  hintStyle: TextStyle(
                    color: Colors.grey[500],
                    fontFamily: 'Urbanist',
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.yellowHead),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.yellowHead, width: 2),
                  ),
                ),
              ),
              itemBuilder: (context, item, isSelected) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Text(
                  item,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontFamily: 'Urbanist',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              emptyBuilder: (context, searchEntry) => Center(
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    'No data found',
                    style: TextStyle(
                      color: AppColors.yellowHead,
                      fontFamily: 'Urbanist',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _selectedUnit = value!;
              });
            },
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          height: 90,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
               Text(
                'Stock Status',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStockStatus,
                  dropdownColor: Colors.black,
                  isExpanded: true,
                  style: const TextStyle(
                    color: Colors.yellow, // this is ignored due to selectedItemBuilder
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  hint:  Text(
                    'In Stock or Not',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedStockStatus = newValue!;
                    });
                  },

                  /// 👇 Yeh selected value ke liye custom styling karega (grey color)
                  selectedItemBuilder: (BuildContext context) {
                    return ['Yes', 'No'].map((value) {
                      return Text(
                        value,
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }).toList();
                  },

                  items: ['Yes', 'No'].map((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style:  TextStyle(
                          color: AppColors.yellowHead, // 👈 Dropdown list me yellow text
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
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
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Stock Quantity',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _colorController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter Color',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _sizeController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Size',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _warrantyController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Warranty',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: gstController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter GST%',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: vatController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter VAT%',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              isCollapsed: false,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              hintText: '',
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "",
            ),
          ),
        ),

        SizedBox(height: 16),
        BarcodeInputWithScanner(
          controller: barcodeController,
          labelText: 'Product Barcode',
        ),

        SizedBox(height: 16),
        SwitchListTile(
          title: Text("Has Attributes?", style: TextStyle(
            color: AppColors.yellowHead,
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),),
          value: _hasAttributes,
          activeColor: AppColors.yellowHead,
          onChanged: (val) {
            setState(() {
              _hasAttributes = val;
              if (val) {
                if (_attributes.isEmpty) {
                  _attributes.add(_createEmptyAttribute());
                }
              } else {
                _attributes.clear(); // 👈 Clear fields when switch is turned off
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
                            height: 90,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: attr['key'],
                                    isExpanded: true,
                                    hint: RichText(
                                      text: TextSpan(
                                        text: 'Select Attribute Type ',
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 14,
                                          fontFamily: 'Urbanist',
                                          fontWeight: FontWeight.w500,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: '*',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                    dropdownColor: Colors.black,
                                    onChanged: (val) {
                                      setState(() {
                                        attr['key'] = val!;
                                        attr['keyError'] = null; // clear error
                                        // When the attribute type changes, it's good practice
                                        // to reset its default status unless specific logic
                                        // is needed to carry it over.
                                        attr['is_default'] = false;
                                      });
                                    },
                                    items: ['size', 'color', 'brand', 'custom'].map((type) {
                                      return DropdownMenuItem<String>(
                                        value: type,
                                        child: Text(
                                          type,
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 14,
                                            fontFamily: 'Urbanist',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),

                                // 🔴 Error message display
                                if (attr['keyError'] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                                    child: Text(
                                      attr['keyError'],
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                        fontFamily: 'Urbanist',
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: buildThemedContainer(
                                height: 90,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextField(
                                      controller: TextEditingController(text: attr['value']),
                                      onChanged: (val) => attr['value'] = val,
                                      style: const TextStyle(
                                        color: Color(0xFF999999),
                                        fontSize: 14,
                                        fontFamily: 'Urbanist',
                                        fontWeight: FontWeight.w500,
                                      ),
                                      decoration: InputDecoration(
                                        label: RichText(
                                          text: TextSpan(
                                            text: 'Value ',
                                            style: TextStyle(
                                              color: Colors.grey[500],
                                              fontSize: 14,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                            ),
                                            children: const [
                                              TextSpan(
                                                text: '*',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        floatingLabelBehavior: FloatingLabelBehavior.auto,
                                        isCollapsed: false,
                                        border: OutlineInputBorder(
                                          borderSide: BorderSide(color: Colors.transparent),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(color: Colors.transparent),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(color: Colors.transparent),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 0),
                                      ),
                                    ),

                                    // ✅ Error message inside the container
                                    if (attr['valueError'] != null)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 12.0, top: 4),
                                        child: Text(
                                          attr['valueError'],
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                            fontFamily: 'Urbanist',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Enter Additional Price',
                                labelStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.auto,
                                isCollapsed: false,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 0),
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
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Stock',
                                labelStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.auto,
                                isCollapsed: false,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 0),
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
                              controller: TextEditingController(text: attr['gst']),
                              onChanged: (val) => attr['gst'] = val,
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                              ],
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Enter GST%',
                                labelStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.auto,
                                isCollapsed: false,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 0),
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
                              controller: TextEditingController(text: attr['vat']),
                              onChanged: (val) => attr['vat'] = val,
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                              ],
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Enter VAT%',
                                labelStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.auto,
                                isCollapsed: false,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.transparent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 0),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    BarcodeInputWithScanner(
                      controller: barcodeController, // Ensure this controller is correctly managed if it's tied to a specific attribute's barcode. Right now, it's global.
                      labelText: 'Product Barcode',
                    ),

                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: Row(
                              children: [
                                Text("Default",
                                    style: TextStyle(color: AppColors.yellowHead)),
                                Checkbox(
                                  value: attr['is_default'] ?? false,
                                  activeColor: AppColors.yellowHead, // 🟡 Box fill when checked
                                  checkColor: Colors.grey[500],      // ⚙️ Checkmark color
                                  onChanged: (bool? val) {
                                    setState(() {
                                      // If this checkbox is being checked:
                                      if (val == true) {
                                        // Get the 'key' (attribute type) of the current attribute
                                        String? currentAttrType = attr['key'];

                                        // Iterate through all attributes
                                        for (var otherAttr in _attributes) {
                                          // If another attribute has the same 'key' (type) as the current one,
                                          // set its 'is_default' to false.
                                          if (otherAttr['key'] == currentAttrType) {
                                            otherAttr['is_default'] = false;
                                          }
                                        }
                                        // Then set the current attribute's 'is_default' to true
                                        attr['is_default'] = true;
                                      } else {
                                        // If this checkbox is being unchecked, simply uncheck it.
                                        attr['is_default'] = false;
                                      }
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
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: AppColors.charcoal,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: Text(
                                  'Confirm Removal',
                                  style: TextStyle(
                                    color: AppColors.yellowHead,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Urbanist',
                                  ),
                                ),
                                content: const Text(
                                  'Do you want to remove this attribute?',
                                  style: TextStyle(
                                    color: Color(0xFFCCCCCC),
                                    fontSize: 14,
                                    fontFamily: 'Urbanist',
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    child: const Text(
                                      'No',
                                      style: TextStyle(
                                        color: Colors.redAccent,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Urbanist',
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _attributes.removeAt(index);
                                      });
                                      Navigator.of(context).pop(); // Close the confirmation dialog

                                      // ✅ Show themed success dialog using _showDialog
                                      _showDialog(
                                        context,
                                        title: 'Removed',
                                        content: 'Attribute removed successfully.',
                                      );
                                    },
                                    child: Text(
                                      'Yes',
                                      style: TextStyle(
                                        color: AppColors.yellowHead,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Urbanist',
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text("Remove", style: TextStyle(color: Colors.red)),
                      ),
                    ),
                    Divider(color:AppColors.yellowHead),
                  ],
                );
              }).toList(),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFB27B2B),
                        Color(0xFFFFEC8A),
                        Color(0xFFB37C2C),
                      ],
                    ),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _attributes.add(_createEmptyAttribute());
                      });
                    },
                    icon: Icon(Icons.add, color: Color(0xFF545454)),
                    label: Text(
                      "Add Attribute",
                      style: TextStyle(color: Color(0xFF545454)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Please contact support to edit your email address'),
                  backgroundColor: Colors.black87,
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 3),
                ),
              );
            },
            child: AbsorbPointer(
              child: TextField(
                controller: _emailController,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
                readOnly: true,
                decoration: InputDecoration(
                  hintText: 'Registered Email',
                  hintStyle:TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildImageThumbnail(String imagePath) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: imagePath.startsWith('http')
            ? Image.network(imagePath, fit: BoxFit.cover)
            : Image.file(File(imagePath), fit: BoxFit.cover),
      ),
    );
  }


  Map<String, dynamic> _createEmptyAttribute() {
    return {
      'key': null,
      'value': '',
      'rprice': '',
      'dprice': '',
      'stock': '',
      'gst': '',
      'vat': '',
      'barcode': '',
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
