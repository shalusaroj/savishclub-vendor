import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker package
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.serviceId != null && widget.serviceId != 0 ? "Update Service" : "Add Service", // Conditional title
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


              Container(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height+600, // Adjust height dynamically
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
          onPressed: widget.serviceId != null ? updateServices : _addService, // Choose function dynamically
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
          ),
          child: Text(
            widget.serviceId != null ? 'Update Services' : 'Add Services', // Change button text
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





  // Build Service UI
  Widget _buildServiceUI() {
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
                  ...uploadedImageUrls.map((imageUrl) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: NetworkImage(imageUrl), // Load images from URL
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  }).toList(),

                  // Add Image Button (Only if less than 5 images are uploaded)
                  if (uploadedImageUrls.length < 5)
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
          'NAME OF SERVICE',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),

        TextField(
          controller: _serviceNameController,
          decoration: InputDecoration(
            labelText: 'Enter service Name',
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
          controller: _servicesubController,
          decoration: InputDecoration(
            labelText: 'Enter Service subheading',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        SizedBox(height: 9),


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
          controller: _serviceContentController,
          decoration: InputDecoration(
            labelText: 'Enter services Content',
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
                  labelText: 'DPrice',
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
          'SERVICE SUBCATEGORY',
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

        Text(
          'SERVICE CATEGORY',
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
          'STATUS',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        DropdownButtonFormField<String>(
          value: _statusController.text.isNotEmpty ? _statusController.text : null, // Set initial value if available
          decoration: InputDecoration(
            labelText: 'Status',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          items: ['Active', 'Inactive'].map((String status) {
            return DropdownMenuItem<String>(
              value: status,
              child: Text(status),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _statusController.text = newValue!;
            });
          },
        ),

        SizedBox(height: 13),

        Text(
          'NUMBER Of SERVICES',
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
            labelText: 'Quantity',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          maxLines: 1,
        ),
        SizedBox(height: 13),

        Text(
          'LOCATION',
          style: TextStyle(
            color: Color(0xFCFBE5D7),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 9),
        DropdownButtonFormField<String>(
          value: _selectedLocation, // Stores the selected value
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            labelText: 'Select Location',
          ),
          items: [
            DropdownMenuItem(
              value: 'At Home',
              child: Text('At Home'),
            ),
            DropdownMenuItem(
              value: 'In Shop',
              child: Text('In Shop'),
            ),
          ],
          onChanged: (String? newValue) {
            setState(() {
              _selectedLocation = newValue; // Updates the selected location
            });
          },
        ),
        SizedBox(height: 13),

      ],
    );
  }
}
