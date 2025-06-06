import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'product_service_list.dart';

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


  bool isLoading = false;
  String uploadedImageUrl = '';
  Map<String, dynamic>? serviceData;

  String? _selectedLocation;

  List<dynamic> _selectedImages = [];
  File? _selectedImage;
  String? _selectedCategory;
  String? _selectedSubcategory;
  String? _selectedCategoryName;
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _subcategories = [];



  @override
  void initState() {
    super.initState();
    print("Received product ID: ${widget.serviceId}");
    print("All Uploaded Images: $uploadedImageUrls");

    fetchServiceData();
    _fetchVendorCategory();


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
        _selectedImage = File(pickedFile.path); // Set the selected image
        _selectedImages.add(_selectedImage!); // Optionally add to image list
      });
    }
  }

  Future<void> updateServices() async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/editService.php';

    List<Map<String, String>> mediaList = uploadedImageUrls.map((imageUrl) {
      return {
        "media_type": "image",
        "media_url": imageUrl,
        "thumbnail_url": imageUrl, // Adjust if you have separate thumbnails
      };
    }).toList();

    final Map<String, dynamic> requestData = {
      "id": widget.serviceId,
      "servicename": _serviceNameController.text,
      "r_price": _RpriceController.text,
      "d_price": _SpriceController.text,
      "quantity": _stockNumbController.text,
      "content1": _servicesubController.text,
      "content2": _serviceContentController.text,
      "image": "", // Keeping it empty since images are now in "media"
      "category": "Service",
      "status": _statusController.text,
      "servsubcategory": _selectedSubcategory,
      "servcategory": _selectedCategoryName,
      "location": _selectedLocation,
      "media": mediaList, // Uses uploadedImageUrls here
    };

    print("Request Body (updateService): ${json.encode(requestData)}");

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.put(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestData),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('Service updated successfully!');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ProductServiceListScreen()),
        );
      } else {
        print('Failed to update service. Status Code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error updating service: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _addService() async {
    final url = 'https://www.savieshclub.com/restapi/vendor/addService.php';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }




    setState(() {
      isLoading = true;
    });

    List<Map<String, String>> mediaList = uploadedImageUrls.map((imageUrl) {
      return {
        "media_url": imageUrl,
        "thumbnail_url": imageUrl,
        "media_type": "image",
      };
    }).toList();

    final data = {
      "vendorid": vendorId,
      "servicename": _serviceNameController.text,
      "r_price": _RpriceController.text,
      "d_price": _SpriceController.text,
      "quantity": _stockNumbController.text,
      "content1": _servicesubController.text,
      "content2": _serviceContentController.text,
      "image": "", // Images are stored in "media"
      "category": "Service",
      "status": _statusController.text,
      "servsubcategory": _selectedCategory,
      "servcategory": _selectedSubcategory,
      "location": _selectedLocation,
      "media": mediaList,
    };

    print("Request Body (addService): ${jsonEncode(data)}");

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

    print('Response Status Code: ${response.statusCode}');
    print('Response Body Sevice: ${response.body}');

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Service added successfully!')),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ProductServiceListScreen()),
      );
    } else {
      print('Failed to add service: ${response.statusCode}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add service!')),
      );
    }
  }

  Future<void> fetchServiceData() async {
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/getServiceById.php?serviceid=${widget.serviceId}';

    setState(() {
      isLoading = true; // Show loader when fetching data
    });

    try {
      final response = await http.get(Uri.parse(apiUrl));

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
          _subcategoryController.text = service['Subcategory'] ?? '';
          _statusController.text = service['status'] ?? '';
          _selectedLocation = service['location'] ?? '';
          _RpriceController.text = service['r_price'].toString() ?? '';
          _SpriceController.text = service['d_price'].toString() ?? '';
          _servicecategoryController.text = service['servcategory'] ?? '';
          _stockNumbController.text = service['quantity'].toString() ?? '';

          // Store all image URLs in _selectedImages list
          if (service['media'] != null && service['media'].isNotEmpty) {
            setState(() {
              uploadedImageUrls = service['media']
                  .map<String>((media) => media['media_url'].toString())
                  .toList();
            });
            print("Product Image URLs: $uploadedImageUrls");

          }
        }

        setState(() {
          isLoading = false; // Stop the loader after processing data
        });
      } else {
        print('Failed to load product data. Status Code: ${response.statusCode}');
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
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height+100, // Adjust height dynamically
                    width: double.infinity,
                    child: _buildServiceUI(),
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
            controller: _serviceNameController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line

            decoration: InputDecoration.collapsed(hintText: 'Enter Product Name'),
          ),
        ),

        SizedBox(height: 16),


        buildThemedContainer(
          child: TextField(
            controller: _servicesubController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration.collapsed(hintText: 'Enter Service subheading'),
          ),
        ),

        SizedBox(height: 16),
        buildThemedContainer(
          child: TextField(
            controller: _serviceContentController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration.collapsed(hintText: 'Enter services Content'),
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
                  decoration: InputDecoration.collapsed(hintText: 'RPrice'),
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
                  decoration: InputDecoration.collapsed(hintText: 'DPrice'),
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
            decoration: InputDecoration.collapsed(hintText: ''), // Remove default decoration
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
            decoration: InputDecoration.collapsed(hintText: ''), // Matches theme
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
          child: DropdownButtonFormField<String>(
            value: _statusController.text.isNotEmpty ? _statusController.text : null,
            style: const TextStyle(color: Colors.white), // 👈 Selected item text
            dropdownColor: Colors.black,                 // 👈 Dropdown list background
            decoration: const InputDecoration.collapsed(hintText: ''),
            items: ['Active', 'Inactive'].map((String status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  style: const TextStyle(color: Colors.white), // 👈 Dropdown item text
                ),
              );
            }).toList(),
            onChanged: (newValue) {
              setState(() {
                _statusController.text = newValue!;
              });
            },
            hint: const Text(
              'Status',
              style: TextStyle(color: Colors.white70), // 👈 Hint text
            ),
          ),
        ),



    SizedBox(height: 16),

        buildThemedContainer(
          child: TextField(
            controller: _stockNumbController,
            style: TextStyle(color: Color(0xFF999999)), // 👈 Add this line
            decoration: InputDecoration.collapsed(hintText: 'Quantity'),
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



    SizedBox(height: 13),

      ],
    );
  }
}
