import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:rich_editor/rich_editor.dart';
import 'package:savishclub_vendor/core/controller/SignupController.dart';
import 'package:savishclub_vendor/view/screens/map_screen.dart';
import 'package:savishclub_vendor/view/screens/shop_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter/services.dart';
import '../../widgets/DottedBorderPainter.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/locationwidget.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

import 'helper/hasInternetConnection.dart';


class EditShopProfileScreen extends StatefulWidget {
  const EditShopProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditShopProfileScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<EditShopProfileScreen> {
  double profileCompletion = 0.0; // To track the progress
  String lat = '';
  String long = '';
  double? latitude;
  double? longitude;
  String? _profileImageUrl;
  String? _logoImageUrl;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isPublic = false;
  bool _isHomeDelivery = false;
  bool _isSaving = false; // Define this in your state
  bool _isSnackbarVisible = false; // Add this at class level
  bool _isImageUploading = false;
  bool _imageUploaded = false;
  File? _selectedImage;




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
  String? location;
  String? previewAddress;
  bool _isProcessing = false; // New combined loading flag
  final Set<String> _ongoingUploads = {};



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

      // List to temporarily hold successfully uploaded URLs
      List<String> successfullyUploadedUrls = [];

      // Process each picked image
      for (File file in imageFiles) {
        // Await the upload and check if it was successful
        String? url = await _uploadImage(file);
        if (url != null) {
          // Only add the URL if the upload was successful
          successfullyUploadedUrls.add(url);
        } else {
          // Optionally, show a snackbar or log if an individual image failed to upload
          print('❌ Failed to upload image: ${file.path}');
          // You might want to show a general error message to the user here
          // if this happens during multiple uploads.
          if (mounted) { // Check if the widget is still in the tree before showing SnackBar
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Failed to upload one or more images."),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        }
      }

      // Update the UI only with successfully uploaded images/URLs
      setState(() {
        if (isProfile) {
          // Add only the successfully uploaded image files and URLs
          // You might need a way to link the uploadedUrl back to the original File if _shopImages is used for local display.
          // For simplicity, I'm assuming _shopImages mirrors what's successfully uploaded.
          // If an image failed to upload, it won't be in `successfullyUploadedUrls`, so it shouldn't be in `_shopImages` either.
          // This logic depends on how _shopImages is used. If it's just for display of local files, it could be simpler.
          // Assuming you want _shopImages to reflect only those that *will be* on the server.
          _shopImages.addAll(imageFiles.where((file) => successfullyUploadedUrls.contains('url_for_this_file')).toList()); // This logic needs refining based on actual file-to-URL mapping or re-think _shopImages purpose.
          // A simpler approach for _shopImages (if it's just for local files picked, irrespective of upload success):
          // _shopImages.addAll(imageFiles); // If you want all picked files to show even if upload failed

          _profileImageUrls.addAll(successfullyUploadedUrls);
        } else {
          // For logo, we typically only allow one. If multiple were picked, take the first successfully uploaded.
          if (successfullyUploadedUrls.isNotEmpty) {
            File logoFile = imageFiles.firstWhere((f) => true); // This might be tricky if you need to match specific file
            String logoUrl = successfullyUploadedUrls.first;

            _logoImages = [logoFile]; // Assuming you're fine with the first picked file object
            _logoImageUrls = [logoUrl]; // Replace with only the first successful logo URL
          } else {
            // No logo uploaded successfully
            _logoImages = [];
            _logoImageUrls = [];
          }
        }
      });
      print("Uploaded profile image URLs: $_profileImageUrls");
      print("Uploaded logo image URLs: $_logoImageUrls");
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
      'No Week Offs',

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
    _initData(); // Call the async initializer
  }

  void _initData() async {
    await _getVendorData();           // First fetch vendor data
    _fetchAddressFromCoordinates();   // Then get address from coordinates
  }

  void _fetchAddressFromCoordinates() async {
    double? latDouble = double.tryParse(lat);
    double? longDouble = double.tryParse(long);

    if (latDouble != null && longDouble != null) {
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(latDouble, longDouble);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          String address =
              '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
          latitude = double.tryParse(lat);
          longitude = double.tryParse(long);

          print("recieved latitude::$latitude");

          setState(() {
            previewAddress = address;
          });
        }
      } catch (e) {
        print('❌ Error in reverse geocoding: $e');
      }
    }
  }

  @override
  void dispose() {
    minPurchaseController.dispose();
    deliveryChargeController.dispose();
    super.dispose();
  }

  Future<void> _handleLocationTap(BuildContext context) async {

    _openMapDialog(context);
  }


  Future<void> _getVendorData() async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _getVendorData();             // Retry fetching data
              },
            ),
          ),
        );
      }
      return;
    }
    // 1. START the central processing loader as soon as data fetching begins
    setState(() {
      _isProcessing = true; // Use _isProcessing to control the central overlay
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      // 2. Hide the central loader immediately if there's no vendor ID
      setState(() {
        _isProcessing = false;
      });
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
        Uri.parse('https://www.savieshclub.com/restapi/vendor/vendor.php?vendor_id=$vendorId'),
        headers: headers,
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data != null && data['vendor'] != null) {
          final vendor = data['vendor'];
          final gallery = data['gallery'];

          // Fill form fields
          nameController.text = vendor['name'] ?? '';
          addressController.text = vendor['address'] ?? '';
          cityController.text = vendor['city'] ?? '';
          pincodeController.text = vendor['pincode'] ?? '';
          countryController.text = vendor['country'] ?? '';
          phoneController.text = vendor['phone'] ?? '';
          stateController.text = vendor['state'] ?? '';
          emailController.text = vendor['email'] ?? '';
          businessNameController.text = vendor['businessname'] ?? '';
          businessPhoneController.text = vendor['businessphone'] ?? '';
          taglineController.text = vendor['tagline'] ?? '';
          personalinfoController.text = vendor['personalinfo'] ?? '';
          opentimeController.text = vendor['opentime'] ?? '';
          closetimeController.text = vendor['closetime'] ?? '';
          holidayController.text = vendor['holiday'] ?? '';
          servicesController.text = vendor['services'] ?? '';
          facilitiesController.text = vendor['facilities'] ?? '';
          gstController.text = vendor['gst'] ?? '';
          disacountController.text = vendor['discount'] ?? '';
          content1Controller.text = vendor['content1'] ?? '';
          content2Controller.text = vendor['content2'] ?? '';
          categoryController.text = vendor['category'] ?? '';
          subcategoryController.text = vendor['subcategory'] ?? '';
          facebookController.text = vendor['facebook'] ?? '';
          instagramController.text = vendor['instagram'] ?? '';
          linkedinController.text = vendor['linkedin'] ?? '';
          pinterestController.text = vendor['pinterest'] ?? '';
          deliveryChargeController.text = vendor['deliveryCharge']?.toString() ?? '';
          minPurchaseController.text = vendor['minimumPurchaseValue']?.toString() ?? '';

          content1Html = vendor['content1'] ?? '<p>Add Description</p>';

          _profileImageUrl = vendor['image'] ?? '';
          _logoImageUrl = vendor['logo'] ?? '';
          _isHomeDelivery = vendor['providesDelivery']?.toString() == "1";

          if (vendor['latitude'] != null && vendor['longitude'] != null) {
            final latDouble = double.tryParse(vendor['latitude'].toString());
            final longDouble = double.tryParse(vendor['longitude'].toString());

            if (latDouble != null && longDouble != null) {
              lat = latDouble.toStringAsFixed(6);
              long = longDouble.toStringAsFixed(6);
              location = "$lat, $long";
              mapController.text = location!;
            }
          }

          // Clear existing image lists before adding fetched URLs to prevent duplicates
          _logoImageUrls.clear();
          _profileImageUrls.clear();

          if (_logoImageUrl!.isNotEmpty) {
            _logoImageUrls.add(_logoImageUrl!);
          }

          if (gallery != null && gallery is List) {
            _profileImageUrls.addAll(gallery
                .where((item) => item['image'] != null)
                .map<String>((item) => item['image'].toString())
                .toList());
          }

          // Calculate profile completion from vendor data
          int totalFields = 31; // Re-evaluate this count based on actual fields
          int filledFields = 0;

          void count(dynamic value) {
            if (value != null && value.toString().trim().isNotEmpty) filledFields++;
          }

          count(vendor['name']);
          count(vendor['address']);
          count(vendor['city']);
          count(vendor['pincode']);
          count(vendor['country']);
          count(vendor['phone']);
          count(vendor['state']);
          count(vendor['email']);
          count(vendor['businessname']);
          count(vendor['businessphone']);
          count(vendor['tagline']);
          count(vendor['personalinfo']);
          // map field depends on location != null
          if (location != null) filledFields++; // Count location only if set
          count(vendor['opentime']);
          count(vendor['closetime']);
          count(vendor['holiday']);
          count(vendor['services']);
          count(vendor['facilities']);
          count(vendor['gst']);
          count(vendor['discount']);
          count(vendor['content1']);
          count(vendor['content2']);
          count(vendor['category']);
          count(vendor['subcategory']);

          // Conditional fields for Home Delivery
          if (_isHomeDelivery) {
            filledFields++; // if providesDelivery is true, it's counted
            count(vendor['deliveryCharge']);
            count(vendor['minimumPurchaseValue']);
          }

          count(vendor['image']); // _profileImageUrl
          count(vendor['logo']); // _logoImageUrl
          count(vendor['facebook']);
          count(vendor['instagram']);
          count(vendor['linkedin']);
          count(vendor['pinterest']);

          setState(() {
            profileCompletion = (filledFields / totalFields).clamp(0.0, 1.0);
          });
        } else {
          throw Exception('Vendor data is null or incomplete');
        }
      } else {
        throw Exception('Failed to load vendor data. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading vendor data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: ${e.toString()}')),
      );
    } finally {
      // 3. Always hide the central loader when the operation completes (success or failure)
      // Only set _isProcessing to false if NO saving and NO ongoing uploads.
      // This ensures the loader stays if another operation is active.
      setState(() {
        if (!_isSaving && _ongoingUploads.isEmpty) {
          _isProcessing = false;
        }
      });
    }
  }


  Future<void> _updateVendorData() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _updateVendorData();             // Retry fetching data
              },
            ),
          ),
        );
      }
      return;
    }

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
      "pincode": pincodeController.text,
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
      "facebook": facebookController.text,
      "instagram": instagramController.text,
      "linkedin": linkedinController.text,
      "pinterest": pinterestController.text,
      "latitude": latitude?.toString() ?? '',
      "longitude": longitude?.toString() ?? '',
      "service_type": _isHomeDelivery ? "delivery" : "pickup",
      "providesDelivery": _isHomeDelivery ? "1" : "0",
      "deliveryCharge": deliveryChargeController.text,
      "minimumPurchaseValue": minPurchaseController.text,
      "gallery": jsonEncode(galleryJson),
    };

    print("imageUrls::::$_profileImageUrls");
    print("logoURls:::$_logoImageUrls");

    print("🛵 providesDelivery: ${_isHomeDelivery ? "1" : "0"}");
    print("💰 deliveryCharge: ${deliveryChargeController.text}");
    print("🧾 minimumPurchaseValue: ${minPurchaseController.text}");
    print("🗺️ Latitude before sending: ${latitude?.toString()}");
    print("🗺️ Longitude before sending: ${longitude?.toString()}");


    print("🚀 Request body update: ${jsonEncode(data)}");

    print("🚀 Request body update: ${jsonEncode(data)}");

    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: data,
      );

      print("✅ Response Status Code: ${response.statusCode}");
      print("📦 Response Body update: ${response.body}");

      if (response.statusCode == 200) {
        print("Vendor data updated successfully");

        _showDialog(
          context,
          title: 'Success',
          content: 'Your profile has been updated successfully!',
          onOkay: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => ShopProfileScreen()),
                  (route) => false,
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
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            height: 400,
            child: LocationPickerScreen(initialLatitude:  double.tryParse(lat),initialLongitude: double.tryParse(long),

              onLocationPicked: (lat, long) async {
                String address = 'Location selected';
                try {
                  List<Placemark> placemarks =
                  await placemarkFromCoordinates(lat, long);
                  if (placemarks.isNotEmpty) {
                    final place = placemarks.first;
                    address =
                    '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
                  }
                } catch (e) {
                  print('❌ Error in reverse geocoding: $e');
                }

                setState(() {
                  this.latitude = lat;
                  this.longitude = long;
                  previewAddress = address;
                });

                // Navigator.pop(context); // Close the dialog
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

    final uploadId = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() {
      _ongoingUploads.add(uploadId);
      // When any image upload starts, show the central processing loader
      _isProcessing = true;
    });

    print("uploadImageTriggered");

    try {
      final bytes = await image.readAsBytes();
      final originalImage = img.decodeImage(Uint8List.fromList(bytes));

      if (originalImage == null) {
        print("❌ Failed to decode image");
        return null;
      }

      final fixedImage = img.bakeOrientation(originalImage);
      final fixedBytes = Uint8List.fromList(img.encodeJpg(fixedImage));
      final tempDir = image.parent;

      final fixedImageFile = await File(
        '${tempDir.path}/fixed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ).writeAsBytes(fixedBytes);

      print("📤 Sending image upload request...");
      print("📁 Image path: ${fixedImageFile.path}");

      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', fixedImageFile.path));

      var response = await request.send();
      print("✅ Upload Response Status Code: ${response.statusCode}");

      var responseData = await response.stream.bytesToString();
      print("📦 Upload Response Body: $responseData");

      var data = jsonDecode(responseData);
      if (data['status'] == 'success') {
        String imageUrl = data['data']['url'];
        print("🖼️ Image uploaded successfully: $imageUrl");
        // _imageUploaded = true; // This flag might be redundant, manage URLs directly
        return imageUrl;
      } else {
        print("❌ Upload failed. Server response: $data");
      }
    } catch (e) {
      print("🔥 Error uploading image: $e");
    } finally {
      setState(() {
        _ongoingUploads.remove(uploadId);
        // _isImageUploading is true if _ongoingUploads is not empty.
        // _isProcessing should only be false if NO saving AND NO ongoing uploads.
        if (_ongoingUploads.isEmpty && !_isSaving) {
          _isProcessing = false;
        }
      });
    }

    return null;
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

  @override
  Widget build(BuildContext context) {
    final double fixedContainerHeight = MediaQuery.of(context).size.width * 0.38 * 0.85;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.black,
      body: Stack( // This Stack enables the overlay
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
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
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => ShopProfileScreen()),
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
                  // Your content goes here (always visible, overlay will cover it)
                  Column(
                    children: [
                       SizedBox(height: 15),
                      _buildProfileCompletion(),
                      const SizedBox(height: 24),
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
                            padding:  EdgeInsets.symmetric(horizontal: 18.0),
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
                          if (_isHomeDelivery) ...[
                            _buildTextField(
                              minPurchaseController,
                              "Minimum Purchase Value",
                              Icons.money,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              deliveryChargeController,
                              "Delivery Charges",
                              Icons.local_shipping_outlined,
                              keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.phone,
                      ),
                      _buildReadOnlyTextField(emailController, "Email", Icons.email_outlined),
                      _buildTextField(
                        businessPhoneController,
                        "Business PhoneNumber",
                        Icons.phone_outlined,
                        validator: _validateOptionalPhoneNumber,
                        keyboardType: TextInputType.phone,
                      ),
                      _buildTextField(businessNameController, "BusinessName", Icons.add_business),
                      _buildTextField(taglineController, "tagline", Icons.tag),
                      _buildTextField(disacountController, "discount", Icons.discount, keyboardType: TextInputType.number),
                      _buildTimePickerField(context, opentimeController, "Open Time", Icons.access_time),
                      _buildTimePickerField(context, closetimeController, "Close Time", Icons.access_time),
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
                                  editorOptions:  RichEditorOptions(
                                    placeholder: 'Start typing...',
                                    barPosition: BarPosition.TOP,
                                    padding: EdgeInsets.symmetric(horizontal: 8),
                                    baseFontFamily: 'sans-serif',
                                  ),
                                  getImageUrl: (image) {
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
                      GestureDetector(
                        onTap: () => _openMapDialog(context),
                        child: (previewAddress == null || previewAddress!.isEmpty)
                            ? Locationwidget(onTap: () => _handleLocationTap(context))
                            : Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF151616),
                            border: Border.all(color: const Color(0xFFB27B2B), width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_outline, color: Color(0xFFB27B2B)),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Location selected:\n$previewAddress',
                                      style: const TextStyle(
                                        color: Color(0xFFB27B2B),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: const [
                                        Icon(Icons.location_on_outlined, size: 18, color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                          'Change Location',
                                          style: TextStyle(
                                            color: Colors.white,
                                            decoration: TextDecoration.underline,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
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
          _buildLoadingOverlay(), // Add the loading overlay here
        ],
      ),
      bottomNavigationBar: _buildSaveButton(),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hintText,
      IconData icon, {
        String? Function(String?)? validator,
        // Add the keyboardType parameter here
        TextInputType? keyboardType, // Make it optional and nullable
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
          // Use the passed keyboardType, otherwise default based on hintText, otherwise default to text
          keyboardType: keyboardType ??
              ((isPhoneField || isPincodeField)
                  ? TextInputType.number
                  : TextInputType.text),
          inputFormatters: (isPhoneField)
              ? [
            LengthLimitingTextInputFormatter(10),
            FilteringTextInputFormatter.digitsOnly,
          ]
              : (isPincodeField)
              ? [
            LengthLimitingTextInputFormatter(6),
            FilteringTextInputFormatter.digitsOnly,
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
              color: const Color(0xFFFEEB89),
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
      BuildContext context,
      TextEditingController controller,
      String hintText,
      IconData icon,
      ) {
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
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
          onTap: () async {
            FocusScope.of(context).unfocus(); // Hide keyboard
            final pickedTime = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: AppColors.yellowHead,
                        onPrimary: Colors.black,
                        surface: Colors.grey[900]!,
                        onSurface: Colors.white,
                      ),
                      dialogBackgroundColor: const Color(0xFF1E1E1E),
                    ),
                    child: child!,
                  ),
                );
              },
            );
            if (pickedTime != null) {
              controller.text = pickedTime.format(context);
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            hintText: null,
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


  Widget _buildLoadingOverlay() {
    return _isProcessing
        ? Positioned.fill(
      child: Container(
        color: Colors.black54, // Semi-transparent overlay
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFEEB89)),
          ),
        ),
      ),
    )
        : const SizedBox.shrink(); // Hide if not loading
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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    // Button is disabled if:
    // 1. We are currently saving the main form (_isSaving)
    // 2. Or, there are ongoing image uploads (_ongoingUploads is not empty)
    final bool isButtonDisabled = _isSaving || _ongoingUploads.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        top: 10,
        bottom: bottomInset > 0 ? bottomInset : 10,
      ),
      child: GestureDetector(
        // The onTap is null if the button is disabled, making it non-tappable.
        onTap: isButtonDisabled
            ? null // Button is disabled
            : () async {
          final form = _formKey.currentState;
          if (form != null && form.validate()) {
            setState(() {
              _isProcessing = true; // Start central processing loader
              _isSaving = true;     // Indicate main saving process is starting
            });

            try {
              // Note: The _pickImage and _pickMultipleImages functions already
              // call _uploadImage which sets _isProcessing and affects _ongoingUploads.
              // So, by the time this 'onTap' is executed, if the user has selected
              // images, _ongoingUploads will be populated and `isButtonDisabled`
              // would have been true, preventing this onTap until uploads finish.
              // Therefore, you generally don't need to await _uploadImage here
              // again unless you have a specific scenario where images are chosen
              // and immediately re-uploaded upon save *without* already being uploaded.

              await _updateVendorData(); // Proceed with saving main data
            } catch (e) {
              print("Error: $e");
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Something went wrong."),
                  backgroundColor: Colors.redAccent,
                ),
              );
            } finally {
              setState(() {
                _isSaving = false; // End saving process
                // Only set _isProcessing to false if NO saving and NO ongoing uploads
                if (!_isSaving && _ongoingUploads.isEmpty) {
                  _isProcessing = false; // End central processing loader
                }
              });
            }
          } else {
            if (!_isSnackbarVisible) {
              _isSnackbarVisible = true;
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text("Please enter valid details"),
                  backgroundColor: Colors.redAccent,
                  duration: Duration(seconds: 2),
                ),
              )
                  .closed
                  .then((_) => _isSnackbarVisible = false);
            }
          }
        },
        child: Container(
          width: double.infinity,
          height: 50,
          decoration: ShapeDecoration(
            gradient: isButtonDisabled
                ? LinearGradient( // Greyed out gradient when disabled
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.grey.shade700,
                Colors.grey.shade600,
                Colors.grey.shade700,
              ],
              stops: [0.0, 0.5, 1.0],
            )
                : const LinearGradient( // Active gradient when enabled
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
          child: Center(
            child: Text(
              'Update Profile',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isButtonDisabled ? Colors.white54 : Color(0xFF545454), // Faded text color when disabled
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
