import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';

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
  String? _selectedCategoryName;
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _subcategories = [];
  bool _isButtonDisabled = false;



  @override
  void initState() {
    super.initState();
    print("Received product ID: ${widget.serviceId}");
    print("All Uploaded Images: $uploadedImageUrls");
    fetchServiceData();
    _fetchVendorCategory();
    fetchGroupData();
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

  Future<void> fetchGroupData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/getGroupBySubcat.php?vendorid=$vendorId');

    print('requested GroupUrl $url');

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
        _selectedImage = File(pickedFile.path); // Set the selected image
        _selectedImages.add(_selectedImage!); // Optionally add to image list
      });
    }
  }

  Future<void> updateServices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/editService.php';

    List<Map<String, String>> mediaList = uploadedImageUrls.map((imageUrl) {
      return {
        "type": "image",
        "url": imageUrl,
        "thumbnail": imageUrl, // Replace if you have real thumbnails
      };
    }).toList();

    String firstImageUrl = mediaList.isNotEmpty ? mediaList[0]["url"] ?? "" : "";
    String stockStatus = '';
    if(_selectedStockStatus == "Active")
      {
        stockStatus = 'yes';
      }else{
      stockStatus= 'no';
    }
    print('firstImageUrl:$firstImageUrl');
    final Map<String, dynamic> requestData = {
      "id": widget.serviceId, // Remove this line if inserting a new service // Replace with actual shop ID
      "vendorid": vendorId, // Replace with actual vendor ID
      "servicename": _serviceNameController.text,
      "r_price": double.tryParse(_RpriceController.text) ?? 0.0,
      "d_price": double.tryParse(_SpriceController.text) ?? 0.0,
      "quantity": _stockNumbController.text,
      "content1": _servicesubController.text,
      "content2": _serviceContentController.text,
      "image": firstImageUrl, // You can omit or keep it blank if using `media`
      "category": _selectedCategory,
      "status": stockStatus,
      "subcategory": _selectedSubcategory,
      "servcategory": _selectedCategory,
      "location": _selectedLocation,
      "catid": _categoryId, // Replace with selected cat ID
      "subcatid": _subcategoryId, // Replace with selected subcat ID
      "groupId": _selectedGroup,
      "groupName": _selectedGroupName,
      "hasattributes": _hasAttributes,
      "media": mediaList,
      "attributes": _attributes,
    };

    print("Request Body (updateService): ${json.encode(requestData)}");

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post( // Use POST for insert or update
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
        body: json.encode(requestData),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.black, // 👈 Black background
              title: const Text(
                'Success',
                style: TextStyle(color: Colors.white), // 👈 White title
              ),
              content: const Text(
                'Service added successfully',
                style: TextStyle(color: Colors.white70), // 👈 Light content text
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text(
                    'OK',
                    style: TextStyle(color: Colors.amber), // 👈 Optional: button color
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
        print('Failed to save service. Status Code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error saving service: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchServiceData() async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/getServiceById.php?serviceid=${widget.serviceId}';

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

      if (response.statusCode == 200) {
        setState(() {
          serviceData = json.decode(response.body);
        });

        print("API Response: ${response.body}");

        if (serviceData != null) {
          var service = serviceData!['data'];

          _serviceNameController.text = service['servicename'] ?? '';
          _servicesubController.text = service['content1'] ?? '';
          _serviceContentController.text = service['content2'] ?? '';
          _categoryController.text = service['category'] ?? '';
          _subcategoryController.text = service['subcategory'] ?? '';
          _statusController.text = service['status'] ?? '';
          _selectedLocation = service['location'] ?? '';
          _RpriceController.text = service['r_price'].toString() ?? '';
          _SpriceController.text = service['d_price'].toString() ?? '';
          _servicecategoryController.text = service['servcategory'] ?? '';
          _stockNumbController.text = service['quantity'].toString() ?? '';

          // Image list
          if (service['media'] != null && service['media'].isNotEmpty) {
            setState(() {
              uploadedImageUrls = List<String>.from(
                service['media'].map((media) => media['media_url'].toString()),
              );
            });
            print("Service Image URLs: $uploadedImageUrls");
          }

          // Attributes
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
                'image': attr['attribute_image'], // Optional, if you handle it
                'sort_order': attr['sort_order'], // Optional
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
        print('Failed to load service data. Status Code: ${response.statusCode}');
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      print('Error fetching service data: $error');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> uploadImage() async {
    if (_selectedImage == null) return;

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

      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', compressedFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        String imageUrl = data['data']['url']; // Get uploaded image URL
        setState(() {
          uploadedImageUrls.add(imageUrl); // Add URL to the list
          _selectedImages.add(imageUrl);   // Add URL to the displayed images list
        });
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

  ImageProvider _getImageProvider(String image) {
    if (image.startsWith('http')) {
      return NetworkImage(image);
    } else {
      return FileImage(File(image)); // Handle local file images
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
                GestureDetector(
                  onTap:_isButtonDisabled ? null : () async { // Disable if _isButtonDisabled is true
                    setState(() {
                      _isButtonDisabled = true; // Disable the button immediately
                    });

                    try {
                      updateServices();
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
                        widget.serviceId != null ? 'Update Service' : 'Add Service',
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
              ],
            ),
          )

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


  Widget _buildServiceUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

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
                          ...uploadedImageUrls.map((imagePath) {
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
            controller: _serviceNameController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration(hintText: 'Enter Product Name',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),),
          ),
        ),

        SizedBox(height: 16),


        buildThemedContainer(
          child: TextField(
            controller: _servicesubController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration(hintText: 'Enter Service subheading',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _serviceContentController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration(hintText: 'Enter services Content',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),),
            maxLines: 3,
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
                  style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(hintText: 'RPrice',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: buildThemedContainer(
                child: TextField(
                  controller: _RpriceController,
                  style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(hintText: 'DPrice',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 16),

        buildThemedContainer(
          child: DropdownButtonFormField<String>(
            value: _selectedCategory,
            style: TextStyle(color: Color(0xFF999999)), // Selected value color
            dropdownColor: AppColors.charcoalDark, // Optional: dropdown background theme
            decoration: InputDecoration(hintText: '',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),), // Remove default decoration
            items: _selectedCategory != null
                ? [
              DropdownMenuItem<String>(
                value: _selectedCategory,
                child: Text(
                  _selectedCategory!,
                  style: TextStyle(color: Color(0xFF999999)), // Menu item text color
                ),
              ),
            ]
                : [],
            onChanged: null, // Disabled editing
            hint: Text(
              'Category',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),


        SizedBox(height: 16),

        buildThemedContainer(
          child: DropdownButtonFormField<String>(
            value: _selectedSubcategory,
            style: TextStyle(color: Color(0xFF999999)),
            dropdownColor: AppColors.charcoalDark,
            decoration: InputDecoration(hintText: '',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),), // Matches theme
            items: _selectedSubcategory != null
                ? [
              DropdownMenuItem<String>(
                value: _selectedSubcategory,
                child: Text(
                  _selectedSubcategory!,
                  style: TextStyle(color: Color(0xFF999999)),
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
                  items: ['Active', 'Inactive'].map((value) {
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
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration(hintText: 'Quantity',border: InputBorder.none,contentPadding: EdgeInsets.symmetric(vertical: 16),),
            maxLines: 1,
          ),
        ),
        SizedBox(height: 16),
        buildThemedContainer(
          child: DropdownButtonFormField<String>(
            value: _selectedLocation,
            style: const TextStyle(color: Colors.white), // 👈 Selected value color
            dropdownColor: Colors.black,                 // 👈 Dropdown background
            decoration: const InputDecoration.collapsed(hintText: ''), // No border
            items: const [
              DropdownMenuItem(
                value: 'At Home',
                child: Text('At Home', style: TextStyle(color: Colors.white)), // 👈 Item text
              ),
              DropdownMenuItem(
                value: 'In Shop',
                child: Text('In Shop', style: TextStyle(color: Colors.white)), // 👈 Item text
              ),
            ],
            onChanged: (String? newValue) {
              setState(() {
                _selectedLocation = newValue;
              });
            },
            hint: const Text(
              'Select Location',
              style: TextStyle(color: Colors.white70), // 👈 Hint text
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
                            child: TextField(
                              controller: TextEditingController(text: attr['name']),
                              onChanged: (val) => attr['name'] = val,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'Name',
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
                              controller: TextEditingController(text: attr['price']),
                              onChanged: (val) => attr['price'] = val,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'Price',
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
                              controller: TextEditingController(text: attr['unit']),
                              onChanged: (val) => attr['unit'] = val,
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
                              controller: TextEditingController(text: attr['description']),
                              onChanged: (val) => attr['description'] = val,
                              style: TextStyle(color: Color(0xFF999999)),
                              decoration: InputDecoration(
                                hintText: 'Description',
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
