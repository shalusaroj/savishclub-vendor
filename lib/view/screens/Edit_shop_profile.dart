import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // For making the API call
import 'package:image_picker/image_picker.dart';
import 'package:rich_editor/rich_editor.dart';
import 'package:savishclub_vendor/core/controller/SignupController.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:savishclub_vendor/view/screens/map_screen.dart';
import 'package:savishclub_vendor/view/screens/shop_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter/services.dart';
import '../../widgets/DottedBorderPainter.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';

class EditShopProfileScreen extends StatefulWidget {
  const EditShopProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditShopProfileScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<EditShopProfileScreen> {
  File? _selectedImage;
  double profileCompletion = 0.0; // To track the progress
  File? _profileImage;
  File? _logoImage;
  String lat = '';
  String long = '';
  String? _profileImageUrl;
  String? _logoImageUrl;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isPublic = false;
  bool _isHomeDelivery = false;
  bool _isSaving = false; // Define this in your state

  final GlobalKey<RichEditorState> _content1EditorKey = GlobalKey();

  final TextEditingController minPurchaseController = TextEditingController();
  final TextEditingController deliveryChargeController = TextEditingController();

  final SignupController controller = SignupController();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController businessPhoneController = TextEditingController();
  final TextEditingController taglineController = TextEditingController();
  final TextEditingController personalinfoController = TextEditingController();
  final TextEditingController mapController = TextEditingController();
  final TextEditingController opentimeController = TextEditingController();
  final TextEditingController closetimeController = TextEditingController();
  final TextEditingController holidayController = TextEditingController();
  final TextEditingController servicesController = TextEditingController();
  final TextEditingController facilitiesController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController disacountController = TextEditingController();
  final TextEditingController content1Controller = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController subcategoryController = TextEditingController();
  final TextEditingController content2Controller = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController instagramController = TextEditingController();
  final TextEditingController linkedinController = TextEditingController();
  final TextEditingController pinterestController = TextEditingController();

  List<File> _shopImages = [];
  List<File> _logoImages = [];
  List<File> _profileImages = [];
  List<String> _profileImageUrls = [];
  List<String> _logoImageUrls = [];
  List<String> _selectedHolidays = [];

  String content1Html = '';

  String? _validateUrl(String? value) {
    if (value == null || value.isEmpty) return null;

    final urlPattern = r'^(https?:\/\/)?([\w-]+\.)+[\w-]{2,}(\/\S*)?$';
    final regex = RegExp(urlPattern, caseSensitive: false);

    if (!regex.hasMatch(value)) {
      return 'Please enter a valid URL';
    }
    return null;
  }



  String? _validateOptionalPhoneNumber(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length != 10 || !RegExp(r'^\d{10}$').hasMatch(value)) {
      return 'Enter a valid 10-digit number';
    }
    return null;
  }

  bool _isLoading = false;

  void _pickMultipleImages(bool isProfile) async {
    final pickedFiles = await ImagePicker().pickMultiImage();
    if (pickedFiles != null) {
      List<File> imageFiles = pickedFiles.map((e) => File(e.path)).toList();

      // Upload each image and collect URLs
      List<String> uploadedUrls = [];
      for (File file in imageFiles) {
        String? url = await _uploadImage(file);
        uploadedUrls.add(url!);
      }


      setState(() {
        if (isProfile) {
          _shopImages.addAll(imageFiles);
          _profileImageUrls.addAll(uploadedUrls); // Assuming _profileImageUrls is a List<String>
        } else {
          File logoFile = imageFiles.first;
          String logoUrl = uploadedUrls.first;

          _logoImages = [logoFile];
          _logoImageUrls = [logoUrl]; // Replace with only the logo URL
        }
      });
      print("uploaded image url ::::$_profileImageUrls");
    }
  }


  String? _validatePincode(String? value) {
    if (value == null || value.isEmpty) return null; // Allow empty
    if (value.length != 6 || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  void _showHolidayDialog() {
    final List<String> weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Theme(
          data: ThemeData.dark().copyWith(
            dialogBackgroundColor: Colors.black,
            checkboxTheme: CheckboxThemeData(
              fillColor: MaterialStateProperty.all(Color(0xFFFEEB89)), // yellow checkbox
              checkColor: MaterialStateProperty.all(Colors.black), // tick color
            ),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.grey),
              bodyLarge: TextStyle(color: Colors.grey),
              titleLarge: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          child: AlertDialog(
            title: const Text("Select week off"),
            content: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: weekdays.map((day) {
                    final isSelected = _selectedHolidays.contains(day);
                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(day),
                      onChanged: (bool? selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedHolidays.add(day);
                          } else {
                            _selectedHolidays.remove(day);
                          }
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    );
                  }).toList(),
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () {
                  holidayController.text = _selectedHolidays.join(', ');
                  Navigator.pop(context);
                  setState(() {});
                },
                child: const Text("Save", style: TextStyle(color: Color(0xFFFEEB89))),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _getVendorData(); // Fetch the vendor data wshen the screen loads
  }

  @override
  void dispose() {
    minPurchaseController.dispose();
    deliveryChargeController.dispose();
    super.dispose();
  }


  Future<void> _getVendorData() async {

    setState(() {
      _isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    try {
      final headers = {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      };
      final response = await http.get(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/vendor.php?vendor_id=$vendorId'),headers: headers
      );



      print('Response Status Codeget: ${response.statusCode}');
      print('Response Bodyget: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data != null && data['vendor'] != null) {
          final vendorData = data['vendor'];
          final gallery = data['gallery'];

          // Use safe null-aware operator ?? '' for all fields
          nameController.text = vendorData['name'] ?? '';
          addressController.text = vendorData['address'] ?? '';
          cityController.text = vendorData['city'] ?? '';
          pincodeController.text = vendorData['pincode'] ?? '';
          countryController.text = vendorData['country'] ?? '';
          phoneController.text = vendorData['phone'] ?? '';
          stateController.text = vendorData['state'] ?? '';
          emailController.text = vendorData['email'] ?? '';
          businessNameController.text = vendorData['businessname'] ?? '';
          businessPhoneController.text = vendorData['businessphone'] ?? '';
          taglineController.text = vendorData['tagline'] ?? '';
          personalinfoController.text = vendorData['personalinfo'] ?? '';
          mapController.text = vendorData['map'] ?? '';
          opentimeController.text = vendorData['opentime'] ?? '';
          closetimeController.text = vendorData['closetime'] ?? '';
          holidayController.text = vendorData['holiday'] ?? '';
          servicesController.text = vendorData['services'] ?? '';
          facilitiesController.text = vendorData['facilities'] ?? '';
          gstController.text = vendorData['gst'] ?? '';
          disacountController.text = vendorData['discount'] ?? '';
          content1Controller.text = vendorData['content1'] ?? '';
          categoryController.text = vendorData['category'] ?? '';
          subcategoryController.text = vendorData['subcategory'] ?? '';
          content1Html = vendorData['content1'] ?? '<p>Add Description</p>';

          lat = vendorData['latitude'];
          long = vendorData['longitude'];

          facebookController.text = vendorData['facebook'] ?? '';
          instagramController.text = vendorData['instagram'] ?? '';
          linkedinController.text = vendorData['linkedin'] ?? '';
          pinterestController.text = vendorData['pinterest'] ?? '';

          _profileImageUrl = vendorData['image'] ?? '';
          _logoImageUrl = vendorData['logo'] ?? '';

          final String logoUrl = vendorData['logo'] ?? '';
          if (logoUrl.isNotEmpty) {
            _logoImageUrls.add(logoUrl);
          }

          if (gallery != null && gallery is List) {
            _profileImageUrls = gallery
                .where((item) => item['image'] != null)
                .map<String>((item) => item['image'].toString())
                .toList();
          }

          print("Images:: $_profileImageUrls");

          // Count the number of non-empty fields
          int totalFields = 24;
          int filledFields = 0;

          if (nameController.text.isNotEmpty) filledFields++;
          if (addressController.text.isNotEmpty) filledFields++;
          if (cityController.text.isNotEmpty) filledFields++;
          if (pincodeController.text.isNotEmpty) filledFields++;
          if (countryController.text.isNotEmpty) filledFields++;
          if (phoneController.text.isNotEmpty) filledFields++;
          if (stateController.text.isNotEmpty) filledFields++;
          if (emailController.text.isNotEmpty) filledFields++;
          if (businessNameController.text.isNotEmpty) filledFields++;
          if (businessPhoneController.text.isNotEmpty) filledFields++;
          if (taglineController.text.isNotEmpty) filledFields++;
          if (personalinfoController.text.isNotEmpty) filledFields++;
          if (mapController.text.isNotEmpty) filledFields++;
          if (opentimeController.text.isNotEmpty) filledFields++;
          if (closetimeController.text.isNotEmpty) filledFields++;
          if (holidayController.text.isNotEmpty) filledFields++;
          if (servicesController.text.isNotEmpty) filledFields++;
          if (facilitiesController.text.isNotEmpty) filledFields++;
          if (gstController.text.isNotEmpty) filledFields++;
          if (disacountController.text.isNotEmpty) filledFields++;
          if (content1Controller.text.isNotEmpty) filledFields++;
          if (categoryController.text.isNotEmpty) filledFields++;
          if (subcategoryController.text.isNotEmpty) filledFields++;
          if (content2Controller.text.isNotEmpty) filledFields++;

          setState(() {
            profileCompletion = (filledFields / totalFields).toDouble();
          });
        }
      } else {
        throw Exception('Failed to load vendor data');
      }
    } catch (e) {
      print('Error: $e');
    }
    finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateVendorData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final galleryJson = buildGalleryJson(_profileImageUrls);
    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/vendor.php';

    // Get content1 from RichEditor
    String? content1 = await _content1EditorKey.currentState?.getHtml();

    // Prepare gallery list


    Map<String, dynamic> data = {
      "id": vendorId,
      "name": nameController.text,
      "email": emailController.text,
      "phone": phoneController.text,
      "businessphone": businessPhoneController.text,
      "personalinfo": personalinfoController.text,
      "logo": _logoImageUrls.isNotEmpty? _logoImageUrls.first: '',
      "image": _profileImageUrls.isNotEmpty ? _profileImageUrls.first : '',
      "businessname": businessNameController.text,
      "tagline": taglineController.text,
      "address": addressController.text,
      "location": mapController.text,
      "city": cityController.text,
      "state": stateController.text,
      "country": countryController.text,
      "discount": disacountController.text,
      "map": mapController.text, // same as location if applicable
      "content1": content1 ?? '',
      "opentime": opentimeController.text,
      "closetime": closetimeController.text,
      "holiday": holidayController.text,
      "services": servicesController.text,
      "facilities": facilitiesController.text,
      "gst": gstController.text,
      "category": categoryController.text,
      "subcategory": subcategoryController.text,
      "catid": "5",
      "subcatid": "12",
      "co_ordinate": "$lat,$long",
      "facebook": facebookController.text,
      "instagram": instagramController.text,
      "linkedin": linkedinController.text,
      "pinterest": pinterestController.text,
      "latitude": lat.toString(),
      "longitude": long.toString(),
      "service_type": _isHomeDelivery ? "delivery" : "pickup",
      "providesDelivery": _isHomeDelivery ? "1" : "0",
      "deliveryCharge": deliveryChargeController.text,
      "minimumPurchaseValue": minPurchaseController.text,
      "gallery": jsonEncode(galleryJson),
    };

    print("imageUrls::::$_profileImageUrls");
    print("logoURls:::$_logoImageUrls");
    print("🚀 Request body: ${jsonEncode(data)}");

    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: data,
      );

      print("✅ Response Status Code: ${response.statusCode}");
      print("📦 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        print("Vendor data updated successfully");

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.black, // 🔥 Set background to black
              title: const Text(
                "Success",
                style: TextStyle(color: Colors.white), // Optional: make title text white
              ),
              content: const Text(
                "Your profile has been updated successfully.",
                style: TextStyle(color: Colors.white), // Optional: make content text white
              ),
              actions: [
                TextButton(
                  child:  Text(
                    "OK",
                    style: TextStyle(color:AppColors.yellowHead ), // Optional: white button text
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => ShopProfileScreen()),
                    );
                  },
                ),
              ],
            );
          },
        );
      } else {
        print("❌ Failed to update vendor data");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile. Please try again.')),
        );
      }
    } catch (e) {
      print("🔥 Error updating vendor data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    }
  }

  List<Map<String, dynamic>> buildGalleryJson(List<String> urls) {
    // const int id = null;
    // const String heading = "Salon Gallery";

    return List.generate(urls.length, (index) {
      return {
        "image": urls[index], // Assuming it's like "vendor-gallery/Salon Gallery-1-3.jpg"
      };
    });
  }

  void _openMapDialog(BuildContext context) {
    double initialLatitude = double.tryParse(lat ?? "28.596919185598") ?? 28.596919185598;
    double initialLongitude = double.tryParse(long ?? "77.035197392106") ?? 77.035197392106;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            height: 400,
            child: LocationPickerScreen(
              initialLatitude: initialLatitude,  // Convert to String
              initialLongitude: initialLongitude, // Convert to String
              onLocationPicked: (latitude, longitude) {
                setState(() {
                  lat = latitude.toString();  // Convert double to string
                  long = longitude.toString(); // Convert double to string
                  controller.latitude = latitude;
                  controller.longitude = longitude;
                });
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }

  void _showImagePreviewDialog({
    required List<String> images, // Now using URLs
    required int initialIndex,
    required VoidCallback onImagesUpdated,
  }) {
    PageController controller = PageController(initialPage: initialIndex);

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: Center(
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 195,
                          width: 258,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(18.59),
                          ),
                          child: PageView.builder(
                            controller: controller,
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              return Container(
                                decoration: ShapeDecoration(
                                  image: DecorationImage(
                                    image: NetworkImage(images[index]),
                                    fit: BoxFit.contain,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                      width: 1,
                                      color: Color(0xFFB27B2B),
                                    ),
                                    borderRadius: BorderRadius.circular(18.59),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SmoothPageIndicator(
                              controller: controller,
                              count: images.length,
                              effect: WormEffect(
                                dotColor: Colors.grey,
                                activeDotColor: Color(0xFFB27B2B),
                                dotHeight: 8,
                                dotWidth: 8,
                              ),
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 32.8,
                                height: 32.8,
                                decoration: const ShapeDecoration(
                                  color: Color(0xFF303030),
                                  shape: OvalBorder(),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Color(0xFFB27B2B),
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          int currentIndex = controller.page?.round() ?? 0;
                          if (images.isNotEmpty) {
                            setState(() {
                              images.removeAt(currentIndex);
                              onImagesUpdated();
                              if (images.isEmpty) {
                                Navigator.pop(context);
                              }
                            });
                          }
                        },
                        child: Container(
                          width: 32.8,
                          height: 32.8,
                          decoration: const ShapeDecoration(
                            color: Color(0xFF303030),
                            shape: OvalBorder(),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Color(0xFFB27B2B),
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  Future<void> _pickImage(ImageSource source, bool isProfile) async {
    print("pickImageTriggered");
    final pickedFile = await ImagePicker().pickImage(source: source);

    if (pickedFile != null) {
      File file = File(pickedFile.path);

      // Upload first
      String? imageUrl = await _uploadImage(file);
      print("Uploaded image URL: $imageUrl");

      if (imageUrl != null) {
        // Now update UI only if upload is successful
        setState(() {
          if (isProfile) {
            _shopImages.add(file);
            _profileImageUrls.add(imageUrl);
          } else {
            _logoImages = [file];
            _logoImageUrls = [imageUrl];
          }
        });
      } else {
        print("❌ Image upload failed. Not adding to UI.");
        // Optionally show error to user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to upload image. Please try again.")),
        );
      }
    }
  }

  void _showImageSourceDialog(bool isProfile, {bool allowMultiple = false}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          color: Colors.black,
          child: SafeArea(
            child: Theme(
              data: Theme.of(context).copyWith(
                iconTheme: IconThemeData(color: Colors.yellow),
                textTheme: Theme.of(context).textTheme.copyWith(
                  bodyLarge: TextStyle(color: Colors.yellow),
                  bodyMedium: TextStyle(color: Colors.yellow),
                ),
              ),
              child: Wrap(
                children: [
                  ListTile(
                    leading: Icon(Icons.photo_library, color: AppColors.yellowHead),
                    title: Text('Choose from Gallery', style: TextStyle(color: AppColors.yellowHead)),
                    onTap: () {
                      Navigator.pop(context);
                      if (allowMultiple) {
                        _pickMultipleImages(isProfile);
                      } else {
                        _pickImage(ImageSource.gallery, isProfile);
                      }
                    },
                  ),
                  if (isProfile) // ✅ Show camera option only for shop image
                    ListTile(
                      leading: Icon(Icons.camera_alt, color: AppColors.yellowHead),
                      title: Text('Take a Picture', style: TextStyle(color: AppColors.yellowHead)),
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera, isProfile);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<String?> _uploadImage(File image) async {
    setState(() {
      _isLoading = true;
    });
    print("uploadImageTriggered");
    try {
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', image.path));

      print("📤 Sending image upload request...");
      print("📁 Image path: ${image.path}");

      var response = await request.send();
      print("✅ Upload Response Status Code: ${response.statusCode}");

      var responseData = await response.stream.bytesToString();
      print("📦 Upload Response Body: $responseData");

      var data = jsonDecode(responseData);
      if (data['status'] == 'success') {
        String imageUrl = data['data']['url'];
        print("🖼️ Image uploaded successfully: $imageUrl");
        return imageUrl; // Return the image URL
      } else {
        print("❌ Upload failed. Server response: $data");
      }
    } catch (e) {
      print("🔥 Error uploading image: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }

    return null; // Return null if upload fails
  }

  @override
  Widget build(BuildContext context) {
    final double fixedContainerHeight = MediaQuery.of(context).size.width * 0.38 * 0.85;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Row(
                  children: [
                    BackButtonWidget(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => ShopProfileScreen()),
                              (route) => false,
                        );
                      },
                    ),

                    const SizedBox(width: 40),
                    const Text(
                      'Update Shop Profile',
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _isLoading
                ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFEEB89)),
              ),
            )
                :
                 Column(
                  children: [
                    const SizedBox(height: 15),

                    _buildProfileCompletion(),
                    SizedBox(height: 24,),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildImagePickerContainer(
                          title: 'shop image',
                          images: _profileImageUrls,
                          isProfile: true,
                          onUploadTap: () => _showImageSourceDialog(true, allowMultiple: true),
                          fixedHeight: fixedContainerHeight,
                        ),
                        Center(
                          child: _buildImagePickerContainer(
                            title: 'logo',
                            images: _logoImageUrls,
                            isProfile: false,
                            onUploadTap: () => _showImageSourceDialog(false, allowMultiple: true),
                            fixedHeight: fixedContainerHeight,
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 20),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Home Delivery",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Switch(
                                value: _isHomeDelivery,
                                activeColor: Color(0xFFFEEB89),
                                onChanged: (value) {
                                  setState(() {
                                    _isHomeDelivery = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        // Show fields when toggle is ON
                        if (_isHomeDelivery) ...[
                          _buildTextField(
                            minPurchaseController,
                            "Minimum Purchase Value",
                            Icons.money,
                          ),
                          _buildTextField(
                            deliveryChargeController,
                            "Delivery Charges",
                            Icons.local_shipping_outlined,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),

                    _buildTextField(nameController, "Name", Icons.account_circle_outlined),
                    _buildTextField(addressController, "Address", Icons.location_on_outlined),
                    _buildCityPincodeFields(),
                    _buildCountryStateFields(),
                    _buildTextField(
                      phoneController,
                      "Personal Phone Number",
                      Icons.phone_outlined,
                      validator: _validateOptionalPhoneNumber,
                    ),
                    _buildReadOnlyTextField(emailController, "Email", Icons.email_outlined),

                    _buildTextField(
                      businessPhoneController,
                      "Business PhoneNumber",
                      Icons.phone_outlined,
                      validator: _validateOptionalPhoneNumber,
                    ),
                    _buildTextField(businessNameController, "BusinessName", Icons.add_business),
                    _buildTextField(taglineController, "tagline", Icons.tag),
                    _buildTextField(disacountController, "discount", Icons.discount),
                    _buildTimePickerField(opentimeController, "Open Time", Icons.alarm),
                    _buildTimePickerField(closetimeController, "Close Time", Icons.alarm),
                    _buildHolidayPickerField(),
                    _buildTextField(facilitiesController, "facilities", Icons.local_offer_outlined),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF151616),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFB27B2B)),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Content 1',
                              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 200, // fixed height for editor
                              decoration: BoxDecoration(
                                color: Colors.white54,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: RichEditor(
                                key: _content1EditorKey,
                                value: content1Html, // initial HTML content if any
                                editorOptions: RichEditorOptions(
                                  placeholder: 'Start typing...',
                                  barPosition: BarPosition.TOP,
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  baseFontFamily: 'sans-serif',
                                ),
                                getImageUrl: (image) {
                                  // You can customize image upload handling here
                                  final bytes = image.readAsBytesSync();
                                  return 'data:image/png;base64,${base64Encode(bytes)}';
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildTextField(servicesController, "services", Icons.category_outlined),
                    _buildTextField(gstController, "GST Number", Icons.confirmation_number_outlined),
                    _buildReadOnlyTextField(categoryController, "category", Icons.category_outlined),
                    _buildReadOnlyTextField(subcategoryController, "subcategory", Icons.graphic_eq_outlined),
                    _buildTextField(facebookController, "facebook Link", Icons.facebook, validator: _validateUrl),
                    _buildTextField(instagramController, "instagram Link", Icons.camera_alt, validator: _validateUrl),
                    _buildTextField(linkedinController, "linkedin Link", Icons.business, validator: _validateUrl),
                    _buildTextField(pinterestController, "pinterest Link", Icons.pin_drop, validator: _validateUrl),


                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF151616),
                          border: Border.all(color: const Color(0xFFB27B2B), width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_outline, color: Color(0xFF999999)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Location selected: Delhi,New Delhi',
                                    style:TextStyle(
                                      color: const Color(0xFF999999),
                                      fontSize: 14,
                                      fontFamily: 'Urbanist',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () => _openMapDialog(context),
                                      child: Text(
                                        'Change Location',
                                        style: const TextStyle(
                                          color: Color(0xFFB27B2B),
                                          decoration: TextDecoration.underline,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
            ],
          ),
        ),

      ),
      bottomNavigationBar:  _buildSaveButton(),

    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hintText,
      IconData icon, {
        String? Function(String?)? validator,
      }) {
    final isPhoneField = hintText.toLowerCase().contains("phone");
    final isPincodeField = hintText.toLowerCase().contains("pincode");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
      child: Container(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [
              Colors.white.withAlpha(153),
              const Color(0x19676767),
            ],
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 0.80,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: (isPhoneField || isPincodeField)
              ? TextInputType.number
              : TextInputType.text,
          inputFormatters: (isPhoneField)
              ? [
            LengthLimitingTextInputFormatter(10),
            FilteringTextInputFormatter.digitsOnly
          ]
              : (isPincodeField)
              ? [
            LengthLimitingTextInputFormatter(6),
            FilteringTextInputFormatter.digitsOnly
          ]
              : null,
          maxLength: isPhoneField
              ? 10
              : isPincodeField
              ? 6
              : null,
          style: const TextStyle(
            color: Color(0xFF999999),
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            counterText: "",
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            hintText: hintText,
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
            prefixIcon: Icon(
              icon,
              color: Color(0xFFFEEB89),
              size: 25,
            ),
            border: InputBorder.none,
          ),
          validator: validator,
        ),
      ),
    );
  }

  Widget _buildCityPincodeFields() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _buildTextField(cityController, "City", Icons.location_city),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: _buildTextField(
              pincodeController,
              "Pincode",
              Icons.pin,
              validator: _validatePincode,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryStateFields() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _buildTextField(countryController, "Country", Icons.pin_drop_outlined),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: _buildTextField(stateController, "State", Icons.share_location_outlined),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePickerField(
      TextEditingController controller, String hintText, IconData icon) {
    final isRequired = hintText.toLowerCase().contains("open time") ||
        hintText.toLowerCase().contains("close time");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
      child: Container(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [
              Colors.white.withAlpha(153),
              const Color(0x19676767),
            ],
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 0.80,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: TextFormField(
          controller: controller,
          readOnly: true,
          onTap: () async {
            final pickedTime = await showTimePicker(
              context: navigatorKey.currentContext!,
              initialTime: TimeOfDay.now(),
            );
            if (pickedTime != null) {
              controller.text = pickedTime.format(navigatorKey.currentContext!);
            }
          },
          style: const TextStyle(
            color: Color(0xFF999999),
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            counterText: "",
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            hintText: null, // Set to null since we're using hintText as RichText
            prefixIcon: Icon(
              icon,
              color: const Color(0xFFFEEB89),
              size: 25,
            ),
            border: InputBorder.none,
            label: RichText(
              text: TextSpan(
                text: hintText,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
                children: isRequired
                    ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ]
                    : [],
              ),
            ),
            floatingLabelBehavior: FloatingLabelBehavior.auto,
          ),
        ),
      ),
    );
  }


  Widget _buildHolidayPickerField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
      child: GestureDetector(
        onTap: _showHolidayDialog,
        child: AbsorbPointer(
          child: Container(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: const Alignment(0.50, -1.64),
                end: const Alignment(0.50, 1.00),
                colors: [
                  Colors.white.withAlpha(153),
                  const Color(0x19676767),
                ],
              ),
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 0.80,
                  color: Color(0x5BD4AD55),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: TextFormField(
              controller: holidayController,
              style: const TextStyle(
                color: Color(0xFF999999),
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                label: RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Holiday',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      TextSpan(
                        text: ' *',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                prefixIcon: const Icon(
                  Icons.holiday_village_outlined,
                  color: Color(0xFFFEEB89),
                  size: 25,
                ),
                border: InputBorder.none,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select at least one holiday';
                }
                return null;
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyTextField(
      TextEditingController controller,
      String hintText,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
      child: GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("You can't edit $hintText. Please contact customer support."),
              backgroundColor: Colors.black87,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 3),
            ),
          );
        },
        child: AbsorbPointer(
          child: Container(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: const Alignment(0.50, -1.64),
                end: const Alignment(0.50, 1.00),
                colors: [
                  Colors.white.withAlpha(153),
                  const Color(0x19676767),
                ],
              ),
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 0.80,
                  color: Color(0x5BD4AD55),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: TextFormField(
              controller: controller,
              readOnly: true,
              style: const TextStyle(
                color: Color(0xFF999999),
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                hintText: hintText,
                hintStyle: const TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: Icon(
                  icon,
                  color: Color(0xFFFEEB89),
                  size: 25,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.only(left: 14.0, right: 14, top: 4, bottom: 4),
        child: GestureDetector(
          onTap: _isSaving
              ? null // Disable tap if saving
              : () {
            final form = _formKey.currentState;
            if (form != null && form.validate()) {
              setState(() {
                _isSaving = true; // Start saving
              });
              _updateVendorData().whenComplete(() {
                setState(() {
                  _isSaving = false; // Re-enable after done
                });
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please enter valid details"),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          child: Opacity(
            opacity: _isSaving ? 0.5 : 1.0, // Visual feedback when disabled
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: const ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFFB27B2B),
                    Color(0xFFFFEC8A),
                    Color(0xFFB37C2C),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(27)),
                ),
              ),
              child: const Center(
                child: Text(
                  'Update Profile',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerContainer({
    required String title,
    required List<String> images,
    required bool isProfile,
    required VoidCallback onUploadTap,
    double? fixedHeight, // add this parameter
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = MediaQuery.of(context).size.width * 0.38;
        // Use fixedHeight if provided, else calculate height
        double height = fixedHeight ?? (width * 0.85);

        // Estimated height for image thumbnails row (33 height + 8 spacing)
        const double thumbnailsHeight = 33 + 8;

        return SizedBox(
          height: height + thumbnailsHeight + 8, // extra spacing for thumbnails row + SizedBox
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onUploadTap,
                child: CustomPaint(
                  painter: DottedBorderPainter(
                    color: const Color(0x5BD4AD55),
                    strokeWidth: 2,
                  ),
                  child: Container(
                    height: height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      gradient: LinearGradient(
                        begin: Alignment(0.50, -1.64),
                        end: Alignment(0.50, 1.00),
                        colors: [
                          Colors.white.withAlpha(153),
                          const Color(0x19676767),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Opacity(
                        opacity: 0.8,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/pickimg.png',
                              width: 30,
                              height: 30,
                              color: Color(0xFF999999),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Upload your\n$title',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Wrap(
                      spacing:3,
                      runSpacing: 3,
                      children: [
                        ...images.asMap().entries.take(3).map((entry) {
                          int index = entry.key;
                          String imageUrl = entry.value;

                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _showImagePreviewDialog(
                                    images: images,
                                    initialIndex: index,
                                    onImagesUpdated: () => setState(() {}),
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Image.network(
                                    imageUrl,
                                    width: 33,
                                    height: 33,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        if (images.length > 3)
                          GestureDetector(
                            onTap: () {
                              _showImagePreviewDialog(
                                images: images,
                                initialIndex: 3,
                                onImagesUpdated: () => setState(() {}),
                              );
                            },
                            child: Container(
                              width: 33,
                              height: 33,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                '+${images.length - 3}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }


  Widget _buildProfileCompletion() {
    final horizontalPadding = MediaQuery.of(context).size.width * 0.05; // 5% of screen width as padding

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Completion (${(profileCompletion * 100).toInt()}%)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 10),
          Container(
            height: 4,
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      width: constraints.maxWidth,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    Container(
                      width: constraints.maxWidth * profileCompletion,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.00, 0.50),
                          end: Alignment(1.00, 0.50),
                          colors: [
                            Color(0xFFB27B2B),
                            Color(0xFFFFEC8A),
                            Color(0xFFB37C2C),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: 8),
        ],
      ),
    );
  }

}
