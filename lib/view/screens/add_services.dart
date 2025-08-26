import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'helper/hasInternetConnection.dart';

class AddServicesScreen extends StatefulWidget {
  final int? serviceId;

  const AddServicesScreen({Key? key,  this.serviceId}) : super(key: key);

  @override
  State<AddServicesScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<AddServicesScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _RpriceController = TextEditingController();
  final TextEditingController _SpriceController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _subcategoryController = TextEditingController();
  final TextEditingController _stockNumbController = TextEditingController();
  final TextEditingController _serviceNameController = TextEditingController();
  final TextEditingController _servicesubController = TextEditingController();
  final TextEditingController _serviceoffersController = TextEditingController();
  final TextEditingController _serviceContentController = TextEditingController();
  final TextEditingController _servicecategoryController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  List<String> uploadedImageUrls = [];  // List to store multiple image URLs
  String? _selectedGroup;
  String? _selectedGroupName;
  List<Map<String, dynamic>> _groups = [];

  bool isLoading = false;
  String uploadedImageUrl = '';
  Map<String, dynamic>? serviceData;
  String? _selectedStockStatus = 'Active';

  String? _selectedLocation;
  bool _hasAttributes = false;
  List<Map<String, dynamic>> _attributes = [];

  List<dynamic> _selectedImages = [];
  File? _selectedImage;
  String? _categoryId;
  String? _subcategoryId;
  String? _selectedCategory;
  String? _selectedSubcategory;
  bool isUploading = false;
  String? _groupError;

  bool _isButtonDisabled = false;

  @override
  void initState() {
    super.initState();

    print("🟢 initState Called");
    print("📦 Received Service ID: ${widget.serviceId}");

    // Initialize image lists
    uploadedImageUrls = [];
    _selectedImages = [];

    // Fetch data
    fetchServiceData();
    _fetchVendorCategory();
    fetchGroupData();
  }

  bool validateInputs() {
    bool ok = true;

    // Clear previous errors
    _groupError = null;
    for (var a in _attributes) {
      a['keyError'] = null;
      a['valueError'] = null; // Clear value error
    }

    // ── Validate Group ──
    if (_selectedGroup == null || _selectedGroup!.isEmpty) {
      _groupError = 'Please select a group';
      ok = false;
    }

    // ── Validate Attributes ──
    if (_hasAttributes) {
      for (var attr in _attributes) {
        if (attr['name'] == null || attr['name'].toString().trim().isEmpty) {
          attr['keyError'] = 'Attribute name is required';
          ok = false;
        }

        if (attr['value'] == null || attr['value'].toString().trim().isEmpty) {
          attr['valueError'] = 'Value is required';
          ok = false;
        }
      }
    }

    setState(() {}); // Update UI with any error messages
    return ok;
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
      final response = await http.get(url,
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );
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

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      await uploadImage(); // 👈 Directly call upload after selection
    }
  }

  Future<void> updateServices() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                updateServices();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/editService.php';

    List<Map<String, String>> mediaList = uploadedImageUrls.map((imageUrl) {
      return {
        "type": "image",
        "url": imageUrl,
        "thumbnail": imageUrl,
      };
    }).toList();

    String firstImageUrl = mediaList.isNotEmpty ? mediaList[0]["url"] ?? "" : "";
    String stockStatus = _selectedStockStatus == "Active" ? 'yes' : 'no';

    final Map<String, dynamic> requestData = {
      if (widget.serviceId != null && widget.serviceId != 0) "id": widget.serviceId,
      "vendorid": vendorId,
      "servicename": _serviceNameController.text,
      "r_price": double.tryParse(_RpriceController.text) ?? 0.0,
      "d_price": double.tryParse(_SpriceController.text) ?? 0.0,
      "quantity": _stockNumbController.text,
      "content1": _servicesubController.text,
      "content2": _serviceContentController.text,
      "image": firstImageUrl,
      "category": _selectedCategory,
      "status": stockStatus,
      "subcategory": _selectedSubcategory,
      "servcategory": _selectedCategory,
      "location": _selectedLocation,
      "catid": _categoryId,
      "subcatid": _subcategoryId,
      "groupId": _selectedGroup,
      "groupName": _selectedGroupName,
      "hasattributes": _hasAttributes,
      "media": mediaList,
      "attributes": _attributes,
    };

    print("\n📤 Submitting Service Data...");
    print("📝 Request Body (updateServices): ${json.encode(requestData)}\n");

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
        body: json.encode(requestData),
      );

      print('✅ Response Status Code: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        _showDialog(
          context,
          title: 'Success',
          content: widget.serviceId != null && widget.serviceId != 0
              ? 'Service updated successfully'
              : 'Service added successfully',
          onOkay: () {
            Navigator.of(context).pop(true);
          },
        );
      } else {
        print('❌ Failed to save service. Status Code: ${response.statusCode}');
      }
    } catch (error) {
      print('❗ Error saving service: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchServiceData() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                fetchServiceData();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    final String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/getServiceById.php?serviceid=${widget.serviceId}';

    print('🟢 Fetching service data...');
    print('➡️ Request URL: $apiUrl');

    setState(() {
      isLoading = true;
    });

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

      print('⬅️ Response Status Code: ${response.statusCode}');
      print('📦 Response Body Service: ${response.body}');

      if (response.statusCode == 200) {
        final parsedData = json.decode(response.body);

        setState(() {
          serviceData = parsedData;
        });

        if (serviceData != null && serviceData!['data'] != null) {
          final service = serviceData!['data'];

          _serviceNameController.text = service['servicename'] ?? '';
          _servicesubController.text = service['content1'] ?? '';
          _serviceContentController.text = service['content2'] ?? '';
          _categoryController.text = service['category'] ?? '';
          _subcategoryController.text = service['subcategory'] ?? '';
          _statusController.text = service['status'] ?? '';
          _selectedGroup = service['groupId'].toString();
          _selectedLocation = service['location'] ?? '';
          _RpriceController.text = service['r_price']?.toString() ?? '';
          _SpriceController.text = service['d_price']?.toString() ?? '';
          _servicecategoryController.text = service['servcategory'] ?? '';
          _stockNumbController.text = service['quantity']?.toString() ?? '';

          // Handle media (uploaded images)
          if (service['media'] != null && service['media'].isNotEmpty) {
            setState(() {
              uploadedImageUrls = List<String>.from(
                service['media'].map((media) => media['media_url'].toString()),
              );
            });

            print("🖼️ Uploaded Image URLs: $uploadedImageUrls");
          }

          // Handle attributes
          final attributesData = service['attributes'];
          if (attributesData != null && attributesData is List && attributesData.isNotEmpty) {
            _hasAttributes = true;
            _attributes = List<Map<String, dynamic>>.from(
              attributesData.map((attr) => {
                'name': attr['attribute_name'] ?? '',
                'value': attr['attribute_value'] ?? '',
                'price': attr['price']?.toString() ?? '',
                'unit': attr['unit'] ?? '',
                'description': attr['attribute_description'] ?? '',
                'image': attr['attribute_image'],
                'sort_order': attr['sort_order'],
              }),
            );
          } else {
            _hasAttributes = false;
            _attributes = [];
          }
        }

        setState(() {
          isLoading = false;
        });
      } else {
        print('❌ Failed to load service data. Status Code: ${response.statusCode}');
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      print('❗ Error fetching service data: $error');
      setState(() {
        isLoading = false;
      });
    }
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
                if (_selectedImage != null) {
                  uploadImage();
                }
              },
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


  Future<void> uploadImage() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                uploadImage();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    if (_selectedImage == null) return;

    setState(() => isUploading = true);
    try {
      int originalSize = _selectedImage!.lengthSync();
      print("Original Image Size: ${originalSize / 1024} KB");

      File compressedFile = await ImageCompressor.compressImage(_selectedImage!);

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
        setState(() {
          uploadedImageUrls.add(imageUrl); // ✅ Add only uploaded URL
        });
      } else {
        print("Failed to upload image: ${data['message']}");
      }
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      setState(() {
        isUploading = false;
        _selectedImage = null; // ✅ Clear temp image
      });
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

  void _openImageViewer(int startIndex, VoidCallback onImagesChanged) {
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
                                onImagesChanged(); // 🔁 Notify parent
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

  void _openUploadedImageViewer(int startIndex, VoidCallback onDelete) {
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
                          itemCount: uploadedImageUrls.length,
                          itemBuilder: (context, index) {
                            final imageUrl = uploadedImageUrls[index];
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
                                child: Image.network(imageUrl, fit: BoxFit.contain),
                              ),
                            );
                          },
                        ),

                        Positioned(
                          top: 15,
                          right: 15,
                          child: GestureDetector(
                            onTap: () {
                              if (uploadedImageUrls.isNotEmpty) {
                                uploadedImageUrls.removeAt(currentPage);
                                onDelete(); // 🔥 notify parent to rebuild
                                setState(() {}); // update dialog

                                if (uploadedImageUrls.isEmpty) {
                                  Navigator.pop(context);
                                } else {
                                  if (currentPage >= uploadedImageUrls.length) {
                                    currentPage = uploadedImageUrls.length - 1;
                                    _pageController.jumpToPage(currentPage);
                                  }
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

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(uploadedImageUrls.length, (index) {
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
                      children:  [
                        BackButtonWidget(),
                        SizedBox(width: 75),
                        Center(
                          child: Text(
                            widget.serviceId != null && widget.serviceId != 0 ? "Update Service" : "Add Service", // Conditional title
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
                      child: _buildServiceUI(),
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

                  if (widget.serviceId != null && widget.serviceId != 0) {
                    print('🟢 Performing UPDATE for service ID: ${widget.serviceId}');
                  } else {
                    print('🟢 Performing ADD NEW service');
                  }

                  await updateServices();
                  print('✅ Service data submitted successfully');
                } catch (e) {
                  print('❌ Error during service submission: $e');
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
                    widget.serviceId != null && widget.serviceId != 0
                        ? 'Update Service'
                        : 'Add Service',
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

  Widget _buildServiceUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        SizedBox(height: 10),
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
                            // Uploaded API images
                            ...uploadedImageUrls.asMap().entries.map((entry) {
                              int index = entry.key;
                              String url = entry.value;

                              if (index < 3) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      _openUploadedImageViewer(index, () {
                                        setState(() {}); // ✅ Refresh the main UI
                                      });
                                    },

                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        url,
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              else if (index == 3) {
                                int remaining = uploadedImageUrls.length - 3;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          url,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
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
                                );
                              } else {
                                return const SizedBox.shrink();
                              }
                            }).toList(),

                            // Newly selected images
                            ..._selectedImages.asMap().entries.map((entry) {
                              int index = entry.key;
                              String imagePath = entry.value;

                              return Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: GestureDetector(
                                  onTap: () {
                                    _openImageViewer(index, () {
                                      setState(() {});
                                    });
                                  },
                                  child: _buildImageThumbnail(imagePath),
                                ),
                              );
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
            controller: _serviceNameController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter Service Name', // ✅ Changed from hintText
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
              hintText: '', // Optional
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
              ),
              counterText: "", // Optional
            ),
          ),
        ),


        SizedBox(height: 16),


        buildThemedContainer(
          child: TextField(
            controller: _servicesubController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter Service subheading', // ✅ Changed from hintText
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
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
            controller: _serviceContentController,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Enter services Content', // ✅ Changed from hintText
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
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
            maxLines: null,
            expands: true,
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
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Enter MRP Price',
                    labelStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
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
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Enter Sale Price',
                    labelStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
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
              value: _selectedCategory,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              iconEnabledColor: Colors.grey[500], // 👈 Enabled icon color
              iconDisabledColor: Colors.grey[500], // 👈 Disabled icon color
              items: _selectedCategory != null
                  ? [
                DropdownMenuItem<String>(
                  value: _selectedCategory,
                  child: Text(
                    _selectedCategory!,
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
              value: _selectedSubcategory,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              iconEnabledColor: Colors.grey[500], // 👈 Enabled icon color
              iconDisabledColor: Colors.grey[500], // 👈 Disabled icon color
              items: _selectedSubcategory != null
                  ? [
                DropdownMenuItem<String>(
                  value: _selectedSubcategory,
                  child: Text(
                    _selectedSubcategory!,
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
                  value: ['Active', 'Inactive'].contains(_selectedStockStatus) ? _selectedStockStatus : null,
                  dropdownColor: Colors.black,
                  isExpanded: true,
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  hint: Text(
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
                  selectedItemBuilder: (BuildContext context) {
                    return ['Active', 'Inactive'].map((value) {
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
                  items: ['Active', 'Inactive'].map((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: AppColors.yellowHead,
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
              labelText: 'Quantity',
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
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
              counterText: "", // Optional: hide counter
            ),
            maxLines: 1,
          ),
        ),


        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownButtonFormField<String>(
            value: ['At Home', 'In Shop'].contains(_selectedLocation) ? _selectedLocation : null,
            dropdownColor: Colors.black,
            isExpanded: true,
            decoration: const InputDecoration.collapsed(hintText: ''),
            style:  TextStyle(
              color: Colors.grey[500], // Will be overridden by selectedItemBuilder
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
            hint:  Text(
              'Select Location',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
            onChanged: (String? newValue) {
              setState(() {
                _selectedLocation = newValue;
              });
            },

            /// 👇 Custom selected value text style
            selectedItemBuilder: (BuildContext context) {
              return ['At Home', 'In Shop'].map((value) {
                return Text(
                  value,
                  style: TextStyle(
                    color: Colors.grey[500], // Same as Stock Status
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList();
            },

            /// 👇 Dropdown list items
            items: ['At Home', 'In Shop'].map((value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: TextStyle(
                    color: AppColors.yellowHead, // Same yellow color as Stock Status
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ),


        SizedBox(height: 16),
        SwitchListTile(
          title: Text("Has Attributes?", style: TextStyle(color: AppColors.yellowHead)),
          value: _hasAttributes,
          activeColor: AppColors.yellowHead,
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
                    /// ATTRIBUTE NAME FIELD
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            height: 90,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: TextEditingController(text: attr['name']),
                                  onChanged: (val) {
                                    attr['name'] = val;
                                    attr['keyError'] = null;
                                  },
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    label: RichText(
                                      text: TextSpan(
                                        text: 'Attribute Name ',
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
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide.none,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide.none,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide.none,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                                    counterText: "",
                                  ),
                                ),
                                if (attr['keyError'] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4.0, top: 4),
                                    child: Text(
                                      attr['keyError'],
                                      style: TextStyle(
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

                    SizedBox(height: 16),

                    /// VALUE FIELD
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
                                  style: TextStyle(
                                    color: Colors.grey[500],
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
                                    counterText: "",
                                  ),
                                ),
                                if (attr['valueError'] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4.0, top: 4),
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

                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildThemedContainer(
                            child: TextField(
                              controller: TextEditingController(text: attr['price']),
                              onChanged: (val) => attr['price'] = val,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Additional Price',
                                labelStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.auto,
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
                                counterText: "",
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
                              controller: TextEditingController(text: attr['unit']),
                              onChanged: (val) => attr['unit'] = val,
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
                                counterText: "",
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
                              controller: TextEditingController(text: attr['description']),
                              onChanged: (val) => attr['description'] = val,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Description',
                                labelStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.auto,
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
                                counterText: "",
                              ),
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
                    Divider(color: AppColors.yellowHead),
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

      ],
    );
  }

  Map<String, dynamic> _createEmptyAttribute() {
    return {
      'name': '',
      'value': '',
      'price': '',
      'unit': '',
      'description': '',


    };
  }
}
