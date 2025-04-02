import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savishclub_vendor/core/controller/SignupController.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/login_screen.dart';
import 'package:savishclub_vendor/view/screens/map_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dropdown_search/dropdown_search.dart';


class SinupScreen extends StatefulWidget {
  @override
  _SinupScreenState createState() => _SinupScreenState();
}

class _SinupScreenState extends State<SinupScreen> {
  final SignupController controller = SignupController();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _businessnameController = TextEditingController();
  final _ReferralController = TextEditingController();

  final _formKey = GlobalKey<FormState>();


  String? _selectedSubcategory;
  String? _selectedCompanyTypeId;
  String? selectedCompanyName;
  String? location;
  String? _selectedSubcategoryId;   // Stores selected subcategory ID
  String? _selectedSubcategoryName; // Stores selected subcategory name
  String? _selectedCategoryId;   // Stores selected category ID
  String? _selectedCategoryName;
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _subcategories = [];
  List<dynamic> states = [];
  String? selectedState;
  List<String> stateNames = []; // Yeh list dropdown items ke liye hai
  List<Map<String, dynamic>> cities = []; // API se cities aayengi
  String? selectedCity; // Selected City Name
  int? selectedStateId; //
  bool isLoading = false; // For state dropdown loader
  bool isCityLoading = false;
  List<Map<String, dynamic>> companyTypes = [];


  @override
  void initState() {
    super.initState();
    fetchStates();
    fetchCategoryData();
  }

  Future<void> signup(BuildContext context) async {
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty ||
        _selectedSubcategoryId == null || _selectedSubcategoryId!.isEmpty) {
      print("⚠️ Error: Category ID and Subcategory ID are required.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select both a category and a subcategory.')),
      );
      return;
    }

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/signup.php');

    final body = {
      "name": _nameController.text.trim(),
      "email": _emailController.text.trim(),
      "phone": _phoneController.text.trim(),
      "address": _addressController.text.trim(),
      "city": selectedCity,
      "state": selectedState,
      "location": location,
      "latitude": controller.latitude.toString(),
      "longitude": controller.longitude.toString(),
      "catid": _selectedCategoryId,  // ✅ Send category ID
      "category": _selectedCategoryName, // ✅ Ensure this is not null
      "referral_code": _ReferralController.text.trim(),
      "subcatid": _selectedSubcategoryId, // ✅ Send subcategory ID
      "subcategory": _selectedSubcategoryName ?? "", // ✅ Prevent null value
      "businessname": _businessnameController.text.trim(),
      "companytypeid": _selectedCompanyTypeId,
      "companytype": selectedCompanyName,
    };

    print("Request Body: ${json.encode(body)}");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);

        if (responseBody['status'] == 'success') {
          print("✅ Signup successful, OTP sent to email.");

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('email', responseBody['email']);
          await prefs.setString('password', "asdgh");
          await prefs.setString('vendor_id', responseBody['vendor_id']); // Save vendor_id

          _showDialog(
            context,
            title: 'Signup Successful',
            content: 'Signup successful. Please verify your email with the OTP sent.',
            isError: false,
            onOkay: () {
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
          );
        } else {
          throw Exception('${responseBody['message']}');
        }
      } else {
        throw Exception('Failed with status code: ${response.statusCode}');
      }
    } catch (error) {
      print("❌ Error occurred: $error");
      _showDialog(
        context,
        title: 'Error',
        content: error.toString(),
        isError: true,
      );
    }
  }



  Future<void> fetchCategoryData() async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/home/category.php');
    print("Fetching category data from: $url");

    try {
      final response = await http.get(url);
      print("Response received with status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Response Data: $data");

        if (data['status'] == 'success' && data['data'] != null) {
          setState(() {
            _categories = List<Map<String, dynamic>>.from(data['data']);
          });
          print("Categories Loaded Successfully: $_categories");
        } else {
          print("Error: API response did not return 'success' or data is null.");
        }
      } else {
        print("Error: Server returned status code ${response.statusCode} with body: ${response.body}");
      }
    } catch (e) {
      print("Exception occurred while fetching category data: $e");
    }
  }

  Future<void> fetchSubcategoryData(String categoryId) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/home/subcategory.php?category_id=$categoryId');
    print("Fetching subcategory data from: $url");

    try {
      final response = await http.get(url);
      print("Response received with status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Subcategory Response Data: $data");

        if (data['status'] == 'success' && data['data'] != null) {
          // Extract the 'subcategories' list from 'data'
          setState(() {
            _subcategories = List<Map<String, dynamic>>.from(data['data']['subcategories']);
          });
          print("Subcategories Loaded Successfully: $_subcategories");
        } else {
          print("Error: Subcategory API response did not return 'success' or data is null.");
        }
      } else {
        print("Error: Server returned status code ${response.statusCode} with body: ${response.body}");
      }
    } catch (e) {
      print("Exception occurred while fetching subcategory data: $e");
    }
  }

  Future<void> fetchStates() async {
    const String url = 'https://www.savieshclub.com/restapi/vendor/getStates.php';

    setState(() {
      isLoading = true; // Start loading
    });

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Response: $data");

        if (data != null) {
          // ✅ Extract `states` safely
          if (data['states'] is List) {
            setState(() {
              states = List<Map<String, dynamic>>.from(data['states']);
            });
          } else {
            print("Error: 'states' key is missing or is not a list");
            setState(() {
              states = []; // Avoid crashes
            });
          }

          // ✅ Extract `companyTypes` safely
          if (data['companyTypes'] is List) {
            setState(() {
              companyTypes = List<Map<String, dynamic>>.from(data['companyTypes']);
            });
          } else {
            print("Error: 'companyTypes' key is missing or is not a list");
            setState(() {
              companyTypes = []; // Avoid crashes
            });
          }
        } else {
          print("Error: Response data is null");
        }
      } else {
        print("Failed to load. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        isLoading = false; // Stop loading in all cases
      });
    }
  }

  Future<void> fetchCities(int stateId) async {
    String url = 'https://www.savieshclub.com/restapi/vendor/getCities.php?state_id=$stateId';

    setState(() {
      isCityLoading = true; // Start loading for city
    });

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          cities = List<Map<String, dynamic>>.from(data['data']);
          selectedCity = null; // Reset city when state changes
          isCityLoading = false; // Stop loading
        });
      } else {
        print("Failed to load cities. Status Code: ${response.statusCode}");
        setState(() {
          isCityLoading = false;
        });
      }
    } catch (e) {
      print("Error: $e");
      setState(() {
        isCityLoading = false;
      });
    }
  }



  void _showDialog(BuildContext context, {
    required String title,
    required String content,
    required bool isError,
    VoidCallback? onOkay
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (onOkay != null) onOkay(); // Proceed to the next screen if "OK" is clicked
              },
              child: Text(isError ? 'Login' : 'OK'),
            ),
          ],
        );
      },
    );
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
            child: LocationPickerScreen(
              onLocationPicked: (latitude, longitude) {
                setState(() {
                  controller.latitude = latitude;
                  controller.longitude = longitude;
                  location = latitude.toString() +"," +longitude.toString();
                });
                Navigator.pop(context); // Close the map dialog after selecting location
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Image.asset(
            "assets/images/sinup.png",
            fit: BoxFit.cover,
            height: screenHeight, // Full screen height
            width: screenWidth,   // Full screen width
          ),
          // Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.black.withOpacity(0.3),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          // Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          // Form Section
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: screenHeight * 0.4, // Use 60% of screen height for the form
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        'Account'.tr,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'account1'.tr,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 5,),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.email_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.person, color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      // Phone Field
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone number',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.phone, color: Colors.grey),
                        ),
                        maxLength: 10,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                            return 'Please enter a valid 10-digit phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedCategoryId, // Store ID
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          labelText: 'Select Category',
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category['id'].toString(), // Use category ID
                            child: Text(category['category']), // Display category name
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCategoryId = newValue;  // Store the selected category ID

                            // Find the selected category name by matching the ID
                            final selectedCategory = _categories.firstWhere(
                                  (category) => category['id'].toString() == newValue,
                            );
                            _selectedCategoryName = selectedCategory['category'];  // Store category name

                            _selectedSubcategoryId = null;   // Reset subcategory
                            _selectedSubcategoryName = null; // Reset subcategory name
                            _subcategories = [];             // Clear subcategories list
                          });

                          fetchSubcategoryData(newValue ?? "");
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedSubcategoryId, // Store ID
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          labelText: 'Select Subcategory',
                        ),
                        items: _subcategories.map((sub) {
                          return DropdownMenuItem<String>(
                            value: sub['id'].toString(), // Store subcategory ID
                            child: Text(sub['name']),    // Display subcategory name
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedSubcategoryId = newValue; // Store subcategory ID

                            // Ensure `_selectedSubcategoryName` is also stored correctly
                            final selectedSubcategory = _subcategories.firstWhere(
                                  (sub) => sub['id'].toString() == newValue,
                            );
                            _selectedSubcategoryName = selectedSubcategory['name'] ?? ""; // Prevent null values
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller:_businessnameController ,
                        decoration: InputDecoration(
                          labelText: 'businessname',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: Colors.grey,
                              width: 0.5,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.person, color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your Full Name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _selectedCompanyTypeId,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          labelText: 'Company Type',
                        ),
                        items: companyTypes.map((sub) {
                          return DropdownMenuItem<String>(
                            value: sub['id'].toString(), // ID is stored as a string
                            child: Text(
                              sub['name'],
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCompanyTypeId = newValue; // Store selected ID

                            // Find the corresponding company type by ID
                            var selectedCompany = companyTypes.firstWhere(
                                  (company) => company['id'].toString() == newValue,
                              orElse: () => {'id': '', 'name': ''}, // Default fallback
                            );

                            selectedCompanyName = selectedCompany['name']; // Store selected name
                          });
                        },
                      ),

                      const SizedBox(height: 10),


                      TextFormField(
                        controller:_ReferralController,
                        decoration: InputDecoration(
                          labelText: 'Referral Code',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: Colors.grey,
                              width: 0.5,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.qr_code, color: Colors.grey),
                        ),
                      ),


                      const SizedBox(height: 10),


                      isLoading
                          ? Center(child: CircularProgressIndicator()) // Loader for states
                          :DropdownSearch<String>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true, // Enable search
                        ),
                        items: states.map((state) => state['name'].toString()).toList(),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: "Select State",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            prefixIcon: const Icon(Icons.location_on, color: Colors.grey),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            selectedState = value;
                            selectedStateId = states.firstWhere((state) => state['name'] == value)['id'];
                            fetchCities(selectedStateId!); // Call API for cities
                          });
                        },
                        selectedItem: selectedState,
                      ),

                      const SizedBox(height: 10),

                      isLoading
                          ? Center(child: CircularProgressIndicator()) // Loader for states
                          :DropdownSearch<String>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                        ),
                        items: cities.map((city) => city['name'].toString()).toList(),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: "Select City",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            prefixIcon: const Icon(Icons.location_city, color: Colors.grey),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            selectedCity = value;
                          });
                        },
                        selectedItem: selectedCity,
                      ),

                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _addressController,
                        decoration: InputDecoration(
                          labelText: 'Address',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: Colors.grey,
                              width: 0.5,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.person, color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your Full Name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      const SizedBox(height: 15),

                      ElevatedButton.icon(
                        icon: const Icon(Icons.map, color: Colors.white),
                        label: const Text("Select Location on Map"),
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



                      const SizedBox(height: 20),
                      // Signup Button
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            if (controller.latitude != null &&
                                controller.longitude != null) {
                              signup(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Please select a location.',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please fill all required fields.',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF7871B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      // Sign Up Options
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'account'.tr,
                            style: TextStyle(color: Colors.black),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => AuthLoginScreen()),
                              );
                            },
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),


                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

