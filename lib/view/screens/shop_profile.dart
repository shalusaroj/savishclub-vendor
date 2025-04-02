import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:http/http.dart' as http; // For making the API call
import 'package:image_picker/image_picker.dart';
import 'package:savishclub_vendor/core/controller/SignupController.dart';
import 'package:savishclub_vendor/view/screens/map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({Key? key}) : super(key: key);

  @override
  State<ShopProfileScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<ShopProfileScreen> {
  File? _selectedImage;
  double profileCompletion = 0.0; // To track the progress
  File? _profileImage;
  File? _logoImage;
  String lat = '';
  String long = '';
  String? _profileImageUrl;
  String? _logoImageUrl;

  final SignupController controller = SignupController();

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

  bool _isLoading = false;


  @override
  void initState() {
    super.initState();
    _getVendorData(); // Fetch the vendor data when the screen loads
  }

  Future<void> _getVendorData() async {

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
      final response = await http.get(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/vendor.php?vendor_id=$vendorId'),
      );

      // Print the raw response data for debugging
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');  // Printing the response body

      if (response.statusCode == 200) {
        // Successful API response
        final data = json.decode(response.body);

        // Check if data is returned and populate the fields
        if (data != null) {
          // Populate fields with data from the response
          nameController.text = data['name'] ?? '';
          addressController.text = data['address'] ?? '';
          cityController.text = data['city'] ?? '';
          pincodeController.text = data['pincode'] ?? '';
          countryController.text = data['country'] ?? '';
          phoneController.text = data['phone'] ?? '';
          stateController.text = data['state'] ?? '';
          emailController.text = data['email'] ?? '';
          businessNameController.text = data['businessname'] ?? '';
          businessPhoneController.text = data['businessphone'] ?? '';
          taglineController.text = data['tagline'] ?? '';
          personalinfoController.text = data['personalinfo'] ?? '';
          mapController.text = data['map'] ?? '';
          opentimeController.text = data['opentime'] ?? '';
          closetimeController.text = data['closetime'] ?? '';
          holidayController.text = data['holiday'] ?? '';
          servicesController.text = data['services'] ?? '';
          facilitiesController.text = data['facilities'] ?? '';
          gstController.text = data['gst'] ?? '';
          disacountController.text = data['discount'] ?? '';
          content1Controller.text = data['content1'] ?? '';
          categoryController.text = data['category'] ?? '';
          subcategoryController.text = data['subcategory'] ?? '';
          content2Controller.text = data['content2'] ?? '';
          lat = data['latitude'];
          long = data['longitude'];

          facebookController.text = data['facebook'] ?? '';
          instagramController.text = data['instagram'] ?? '';
          linkedinController.text = data['linkedin'] ?? '';
          pinterestController.text = data['pinterest'] ?? '';

          // Extracting image URLs
          _profileImageUrl = data['image'] ?? '';  // Assuming the field name in the API response is 'image'
          _logoImageUrl = data['logo'] ?? '';  // Assuming the field name in the API response is 'logo'

          // Count the number of non-empty fields
          int totalFields = 24; // Number of fields excluding images
          int filledFields = 0;

          // Count filled fields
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
          // Calculate profile completion percentage
          setState(() {
            profileCompletion = (filledFields / totalFields).toDouble(); // Initializing with a small value
          });
        }
      } else {
        throw Exception('Failed to load vendor data');
      }
    } catch (e) {
      print('Error: $e');
    }

    // No need to force set the profileCompletion to 1.0 here anymore
  }

  Future<void> _pickImage(ImageSource source, bool isProfile) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        if (isProfile) {
          _profileImage = File(pickedFile.path);
        } else {
          _logoImage = File(pickedFile.path);
        }
      });

      // Image upload karke URL store karein
      String? imageUrl = await _uploadImage(File(pickedFile.path));

      if (imageUrl != null) {
        setState(() {
          if (isProfile) {
            _profileImageUrl = imageUrl;
          } else {
            _logoImageUrl = imageUrl;
          }
        });
      } else {
        print("Image upload failed.");
      }
    }
  }

  void _showImageSourceDialog(bool isProfile) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery, isProfile);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take a Picture'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera, isProfile);
                },
              ),
            ],
          ),
        );
      },
    );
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

    final String apiUrl = 'https://www.savieshclub.com/restapi/vendor/vendor.php';

    // Prepare the data to be sent as JSON
    Map<String, dynamic> data = {
      "id": vendorId,
      "name": nameController.text,
      "email": emailController.text,
      "phone": phoneController.text,
      "businessphone": businessPhoneController.text,
      "personalinfo": personalinfoController.text,
      "logo": _logoImageUrl,
      "image": _profileImageUrl,
      "businessname": businessNameController.text,
      "tagline": taglineController.text,
      "address": addressController.text,
      "location": mapController.text,
      "city": cityController.text,
      "state": stateController.text,
      "country": countryController.text,
      "discount": disacountController.text,
      "content1": content1Controller.text,
      "content2": content2Controller.text,
      "opentime": opentimeController.text,
      "closetime": closetimeController.text,
      "holiday": holidayController.text,
      "services": servicesController.text,
      "facilities": facilitiesController.text,
      "gst": gstController.text,
      "category": categoryController.text,
      "subcategory": subcategoryController.text,
      "facebook": facebookController.text,
      "Instagram": instagramController.text,
      "linkedin": linkedinController.text,
      "pinterest": pinterestController.text,
      "latitude": lat,
      "longitude": long,
    };

    print("requestbody:: ${data}");
    try {
      // Make a post request with JSON data
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json", // Set content type to application/json
        },
        body: json.encode(data), // Encode map to JSON
      );

      // Log response details
      var responseData = response.body;
      print("Response Status Code: ${response.statusCode}");
      print("Response Body: $responseData");

      if (response.statusCode == 200) {
        print("Vendor data updated successfully");
      } else {
        print("Failed to update vendor data");
      }

    } catch (e) {
      // Log any error that occurs during the request process
      print("Error updating vendor data: $e");
    }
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

  Future<String?> _uploadImage(File image) async {
    setState(() {
      _isLoading = true;
    });

    try {
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', image.path));

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var data = jsonDecode(responseData);
        if (data['status'] == 'success') {
          return data['data']['url'];  // Return the image URL
        }
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
    return null;  // Return null if image upload fails
  }





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 22,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context); // This will take the user back to the previous screen
          },
        ),
        title: Text(
          "delivery".tr,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 15),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Column(
            children: [
              SizedBox(height: 20,),

              // Profile Completion Progress Bar
              _buildProfileCompletion(),
              SizedBox(height: 15,),


              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImagePicker("Shop Image", _profileImage, true, _profileImageUrl),  // Profile ke liye true
                  _buildImagePicker("Logo", _logoImage, false, _logoImageUrl), // Logo ke liye false
                ],
              ),



              SizedBox(height: 20),


              _buildTextField(nameController, "Name", Icons.account_circle_outlined),
              _buildTextField(addressController, "Address", Icons.location_on_outlined),
              _buildCityPincodeFields(),
              _buildCountryStateFields(),
              _buildTextField(phoneController, "Phone Number", Icons.phone_outlined),
              _buildTextField(emailController, "Email", Icons.email_outlined),
              _buildTextField(businessPhoneController, "Business PhoneNumber", Icons.phone_outlined),
              _buildTextField(businessNameController, "BusinessName", Icons.business_outlined),
              _buildTextField(personalinfoController, "PersonalInfo", Icons.personal_injury_outlined),
              _buildTextField(taglineController, "tagline", Icons.tag),
              _buildTextField(disacountController, "discount", Icons.discount),
              _buildTextField(content1Controller, "content1", Icons.content_copy_outlined),
              _buildTextField(content2Controller, "content2", Icons.content_copy_outlined),
              _buildTextField(opentimeController, "opentime", Icons.alarm),
              _buildTextField(closetimeController, "closetime", Icons.alarm),
              _buildTextField(holidayController, "holiday", Icons.holiday_village_outlined),
              _buildTextField(facilitiesController, "facilities", Icons.local_offer_outlined),
              _buildTextField(servicesController, "services", Icons.category_outlined),
              _buildTextField(gstController, "GST Number", Icons.confirmation_number_outlined),
              _buildTextField(categoryController, "category", Icons.category_outlined),
              _buildTextField(subcategoryController, "subcategory", Icons.category_outlined),
              _buildTextField(facebookController, "facebook Link", Icons.facebook),
              _buildTextField(instagramController, "instagram Link", Icons.camera_alt),
              _buildTextField(linkedinController, "linkedin Link", Icons.business),
              _buildTextField(pinterestController, "pinterest Link", Icons.pin_drop),
              SizedBox(height: 15,),

              ElevatedButton.icon(
                icon: const Icon(Icons.map, color: Colors.white),
                label: const Text("Select Location"),
                onPressed: () {
                  _openMapDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF7871B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              SizedBox(height: 15,),



            ],
          ),
        ),
      ),
      bottomNavigationBar:  _buildSaveButton(),

    );
  }

  Widget _buildTextField(TextEditingController controller, String hintText, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18), // Left and right padding
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[100],
            hintText: hintText,
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
            prefixIcon: Icon(
              icon,
              color: Colors.grey,
              size: 25,
            ),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(5)),
              borderSide: BorderSide.none,
            ),
          ),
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
            child: _buildTextField(cityController, "City", Icons.pin_drop_outlined),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: _buildTextField(pincodeController, "Pincode", Icons.pin),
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
            child: _buildTextField(stateController, "State", Icons.pin),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCompletion() {
    return Column(
      children: [
        Text('Profile Completion (${(profileCompletion * 100).toInt()}%)',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey)),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 25.0,right: 25),
          child: LinearProgressIndicator(
            value: profileCompletion,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF7871B)),
          ),
        ),
        SizedBox(height: 8),
      ],
    );
  }
  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.only(left: 14.0,right: 14,top: 4,bottom: 4),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: _updateVendorData,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF7871B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'Update Profile',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(String title, File? imageFile, bool isProfile, String? imageUrl) {
    return Column(
      children: [
        Stack(
          children: [
            // Check if imageUrl is available
            imageUrl != null && imageUrl.isNotEmpty
                ? GestureDetector(
              onTap: () {
                // Trigger image picker here
                _showImageSourceDialog(isProfile);
              },
              child: CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(imageUrl),// Edit icon
              ),
            )
                : GestureDetector(
              onTap: () {
                // Trigger image picker here
                _showImageSourceDialog(isProfile);
              },
              child: CircleAvatar(
                radius: 40,
                backgroundImage: imageFile != null
                    ? FileImage(imageFile)
                    : (imageUrl != null && imageUrl.isNotEmpty
                    ? NetworkImage(imageUrl)
                    : AssetImage('assets/placeholder.png')) as ImageProvider,
              ),
            ),
            // Positioned edit icon to the bottom right of the image
            if (imageUrl != null && imageUrl.isNotEmpty)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    // Trigger image picker here
                    _showImageSourceDialog(isProfile);
                  },
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.orange,
                    child: Icon(Icons.edit, size: 16, color: Colors.white),  // Edit icon color
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 10),
        Text(title, style: TextStyle(fontSize: 14)),
      ],
    );
  }


}
