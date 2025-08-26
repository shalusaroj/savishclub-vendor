import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/widgets/progressbar.dart';
import 'package:savishclub_vendor/widgets/sinupcustom.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/textfield.dart';
import '../../widgets/custombutton.dart';
import '../../widgets/AuthRedirectText.dart';
import '../view/screens/auth_screen/login_screen.dart';
import '../view/screens/helper/hasInternetConnection.dart';
import '../view/screens/map_screen.dart';
import 'NoInternetScreen.dart';
import 'locationwidget.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';

class SignupScreenCard extends StatefulWidget {
  const SignupScreenCard({
    super.key,
  });

  @override
  State<SignupScreenCard> createState() => _SignupScreenCardState();
}

class _SignupScreenCardState extends State<SignupScreenCard> {
  int currentStep = 1;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController businessCategoryController =
      TextEditingController();
  final TextEditingController subCategoryController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController referralController = TextEditingController();
  final TextEditingController companyTypeController = TextEditingController();
  String? selectedCompanyType;
  double? latitude;
  double? longitude;
  String? location;
  String? previewAddress;

  String? selectedState;
  String? selectedCity;
  List<Map<String, dynamic>> cities = [];
  bool isButtonClicked = false;
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _subcategories = [];
  bool isCategoryLoading = true;
  bool isSubCategoryLoading = false;
  List<Map<String, dynamic>> states = [];
  bool isLoading = false;
  bool isCityLoading = false;
  List<Map<String, dynamic>> companyTypes = [];
  final FocusNode _emailFocusNode = FocusNode(); // Create a FocusNode
  final FocusNode _NameFocusNode = FocusNode(); // Create a FocusNode
  final FocusNode _businessNameNode = FocusNode(); // Create a FocusNode
  final FocusNode _addressNode = FocusNode(); // Create a FocusNode
  final FocusNode _referralNameNode = FocusNode(); // Create a FocusNode
  String lat = '';
  String long = '';

  void _nextStep() {
    if (_formKey.currentState?.validate() ?? false) {
      // STEP 2: Validate Business Category & SubCategory
      if (currentStep == 2) {
        if (businessCategoryController.text.isEmpty ||
            subCategoryController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Please select both a Business Category and SubCategory.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      // STEP 3: Validate Company Type, State, and City
      if (currentStep == 3) {
        if (selectedCompanyType == null ||
            selectedState == null ||
            selectedCity == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please select Company Type, State, and City.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      // STEP 4: Validate Address
      if (currentStep == 4) {
        if (addressController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter your address.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      if (currentStep < 4) {
        setState(() => currentStep++);
      }
    }
  }

  void initState() {
    super.initState();
    fetchStates(context);

    fetchCategoryData();
    _initData(); // Call the async initializer
  }

  Future<void> fetchStates(BuildContext context) async {
    // 🔌 Check Internet
    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context); // Close NoInternetScreen
              fetchStates(context);   // Retry fetch
            },
          ),
        ),
      );
      return;
    }

    const String url =
        'https://www.savieshclub.com/restapi/vendor/getStates.php';

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Response: $data");

        if (data['states'] is List) {
          setState(() {
            states = (data['states'] as List)
                .map((item) => Map<String, dynamic>.from(item))
                .toList();
          });
        } else {
          print("Error: 'states' key missing or not a list");
        }

        if (data['companyTypes'] is List) {
          setState(() {
            companyTypes = (data['companyTypes'] as List)
                .map((item) => Map<String, dynamic>.from(item))
                .toList();
          });
          print("✅ Loaded Company Types: $companyTypes");
        }
      } else {
        print("Failed to load. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> fetchCities(int stateId) async {
    String url =
        'https://www.savieshclub.com/restapi/vendor/getCities.php?state_id=$stateId';

    print("🌐 Fetching cities for state ID: $stateId");
    print("🔗 URL: $url");

    setState(() {
      isCityLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );
      print("📥 Response Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("📦 Response Bodycity: $data");

        final List<Map<String, dynamic>> cityList = (data['data'] as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        print("✅ Cities loaded: ${cityList.length}");
        return cityList;
      } else {
        print("❌ Failed to load cities. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("🛑 Error while fetching cities: $e");
    } finally {
      setState(() {
        isCityLoading = false;
      });
      print("🔄 City loading state set to false");
    }

    return []; // Return empty list on failure
  }

  Future<void> fetchCategoryData() async {
    setState(() {
      isCategoryLoading = true;
    });

    final url =
        Uri.parse('https://www.savieshclub.com/restapi/home/category.php');
    print("Fetching category data from: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );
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
          print(
              "Error: API response did not return 'success' or data is null.");
        }
      } else {
        print(
            "Error: Server returned status code ${response.statusCode} with body: ${response.body}");
      }
    } catch (e) {
      print("Exception occurred while fetching category data: $e");
    } finally {
      setState(() {
        isCategoryLoading = false;
      });
    }
  }

  Future<void> fetchSubcategoryData(String categoryId) async {
    setState(() {
      isSubCategoryLoading = true;
    });
    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/home/subcategory.php?category_id=$categoryId');
    print("Fetching subcategory data from: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      print("Response received with status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Subcategory Response Data: $data");

        if (data['status'] == 'success' && data['data'] != null) {
          // Extract the 'subcategories' list from 'data'
          setState(() {
            _subcategories =
                List<Map<String, dynamic>>.from(data['data']['subcategories']);
          });
          print("Subcategories Loaded Successfully: $_subcategories");
        } else {
          print(
              "Error: Subcategory API response did not return 'success' or data is null.");
        }
      } else {
        print(
            "Error: Server returned status code ${response.statusCode} with body: ${response.body}");
      }
    } catch (e) {
      print("Exception occurred while fetching subcategory data: $e");
    } finally {
      setState(() {
        isSubCategoryLoading = false;
      });
    }
  }

  Future<void> signup(BuildContext context) async {
    if (businessCategoryController.text.isEmpty ||
        subCategoryController.text.isEmpty) {
      _showGradientErrorDialog(
          context, "Please select both business category and subcategory.");
      return;
    }

    // 🔌 Internet check
    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context); // Close NoInternetScreen
              signup(context);        // Retry signup
            },
          ),
        ),
      );
      return;
    }

    final url =
    Uri.parse('https://www.savieshclub.com/restapi/vendor/signup.php');

    final body = {
      "name": fullNameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": mobileController.text.trim(),
      "address": addressController.text.trim(),
      "city": selectedCity ?? '',
      "state": selectedState ?? '',
      "location": location ?? '',
      "latitude": latitude?.toString() ?? '',
      "longitude": longitude?.toString() ?? '',
      "catid": _categories
          .firstWhere(
            (cat) => cat['category'] == businessCategoryController.text,
        orElse: () => {'id': ''},
      )['id']
          .toString(),
      "category": businessCategoryController.text,
      "subcatid": _subcategories
          .firstWhere(
            (sub) => sub['subcategory'] == subCategoryController.text,
        orElse: () => {'id': ''},
      )['id']
          .toString(),
      "subcategory": subCategoryController.text,
      "businessname": businessNameController.text.trim(),
      "companytypeid": companyTypes
          .firstWhere(
            (type) => type['name'] == selectedCompanyType,
        orElse: () => {'id': ''},
      )['id']
          .toString(),
      "companytype": selectedCompanyType ?? '',
      "referral_code": referralController.text.trim(),
    };

    print("📤 Request Body: ${json.encode(body)}");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      print("📥 Response Status Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);

        if (responseBody['status'] == 'success') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('email', responseBody['email']);
          await prefs.setString('password', "asdgh");
          await prefs.setString('vendor_id', responseBody['vendor_id']);

          _showDialog(
            context,
            title: 'Sign-Up Successful!',
            content: 'Please verify your email using the OTP we’ve sent',
            onOkay: () {
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
          );
        } else {
          _showGradientErrorDialog(context, responseBody['message']);
        }
      } else {
        _showGradientErrorDialog(
            context, 'Failed with status code: ${response.statusCode}');
      }
    } catch (error) {
      print("❌ Error occurred: $error");
      _showGradientErrorDialog(context, error.toString());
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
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

  void _showGradientErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
            ),
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Urbanist',
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.charcoalDark,
                    backgroundColor: AppColors.yellowHead,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _fetchAddressFromCoordinates() async {
    double? latDouble = double.tryParse(lat);
    double? longDouble = double.tryParse(long);

    print("🔍 Trying to fetch address from coordinates:");
    print("Parsed Latitude: $latDouble, Longitude: $longDouble");

    if (latDouble != null && longDouble != null) {
      try {
        List<Placemark> placemarks =
            await placemarkFromCoordinates(latDouble, longDouble);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          String address =
              '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';

          latitude = latDouble;
          longitude = longDouble;

          print(
              "✅ Reverse geocoding successful. Latitude: $latitude, Longitude: $longitude");
          print("📍 Address: $address");

          setState(() {
            previewAddress = address;
          });
        }
      } catch (e) {
        print('❌ Error in reverse geocoding: $e');
      }
    } else {
      print('⚠️ Invalid coordinates: lat=[$lat], long=[$long]');
    }
  }

  void _initData() async {
    _fetchAddressFromCoordinates(); // Then get address from coordinates
  }

  Future<void> _openMapDialog(BuildContext context) async {
    print("🟡 _openMapDialog called.");

    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);
              _openMapDialog(context); // Retry map dialog
            },
          ),
        ),
      );
      return;
    }

    final double? currentLat = this.latitude;
    final double? currentLong = this.longitude;

    print("ℹ️ Initial coordinates for dialog: Lat=$currentLat, Long=$currentLong");

    showDialog(
      context: context,
      builder: (dialogContext) {
        print("🟡 showDialog builder started.");
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            height: 400,
            child: LocationPickerScreen(
              initialLatitude: currentLat,
              initialLongitude: currentLong,
              onLocationPicked: (lat, long) async {
                print("🟡 onLocationPicked callback started.");
                print("📌 Location picked by user: Latitude: $lat, Longitude: $long");

                String address = 'Location selected';
                try {
                  print("➡️ Attempting reverse geocoding...");
                  List<Placemark> placemarks = await placemarkFromCoordinates(lat, long);

                  if (placemarks.isNotEmpty) {
                    print("✅ Reverse geocoding successful. Found ${placemarks.length} placemarks.");
                    final place = placemarks.first;
                    address =
                    '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
                    print("✅ Final formatted address: $address");
                  } else {
                    print("⚠️ Reverse geocoding returned no placemarks. Address will be 'Location selected'.");
                  }
                } catch (e) {
                  print('❌ Error in reverse geocoding: $e');
                  address = 'Could not determine address';
                }

                print("📍 Final Address to be used: $address");

                try {
                  setState(() {
                    this.latitude = lat;
                    this.longitude = long;
                    previewAddress = address;
                  });
                  print("✅ setState completed successfully.");
                } catch (e) {
                  print("❌ Error during setState: $e");
                }

                print("📝 Preview Address set to: $previewAddress");
                Navigator.of(dialogContext).pop();
                print("✅ Dialog dismissed.");
              },
            ),
          ),
        );
      },
    );
    print("🟢 _openMapDialog finished.");
  }

  Future<void> _handleLocationTap(BuildContext context) async {
    print("🟡 _handleLocationTap called.");
    _openMapDialog(context);
    print("🟢 _handleLocationTap finished.");
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> stateNames =
        states.map((state) => state['name']?.toString() ?? '').toList();

    final List<String> cityNames =
        cities.map((city) => city['name']?.toString() ?? '').toList();

    return WillPopScope(
      onWillPop: () async {
        if (currentStep > 1) {
          setState(() => currentStep--);
          return false; // prevent default back navigation
        }
        return true; // allow back if on step 1
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 50.0, left: 16, right: 16),
        child: Form(
          key: _formKey,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            decoration: BoxDecoration(
              color: AppColors.charcoalDark,
              border: Border.all(color: AppColors.yellowHead, width: 0.5),
              borderRadius: BorderRadius.circular(23),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create account now',
                    style: TextStyle(
                      fontSize: AppFontSizes.subheading,
                      fontWeight: AppFontWeights.heading1,
                      fontFamily: 'Urbanist',
                      color: AppColors.greyGradientStart,
                    )),
                const SizedBox(height: 6),
                Text('Please Fill Your Details',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading2,
                      fontWeight: AppFontWeights.buttonBold,
                      fontFamily: 'Urbanist',
                      color: AppColors.greyLight,
                    )),
                const SizedBox(height: 24),
                StepProgressBar(currentStep: currentStep),
                const SizedBox(height: 24),

                /// STEP 1
                if (currentStep == 1) ...[
                  CustomDarkTextField(
                    controller: fullNameController,
                    label: 'Full Name',
                    keyboardType: TextInputType.name,
                    obscureText: false,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                    isRequired: true,
                    focusNode: _NameFocusNode, // Assign the FocusNode
                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    obscureText: false,
                    isRequired: true,
                    focusNode: _emailFocusNode,
                    // Assign the FocusNode

                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Required';
                      }
                      // Basic email regex pattern
                      final emailRegex =
                          RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!emailRegex.hasMatch(val)) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: mobileController,
                    label: 'Mobile Number',
                    keyboardType: TextInputType.phone,
                    obscureText: false,
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    isRequired: true,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (!RegExp(r'^\d{10}$').hasMatch(val)) {
                        return 'Enter valid 10-digit number';
                      }
                      return null;
                    },
                  ),
                ],
                if (currentStep == 2) ...[
                  Sinupcustom(
                    label: 'Business Category',
                    value: businessCategoryController.text.isNotEmpty
                        ? businessCategoryController.text
                        : null,
                    items: _categories
                        .map((cat) => cat['category'].toString())
                        .toList(),
                    onChanged: (val) async {
                      businessCategoryController.text = val ?? '';
                      setState(() {
                        subCategoryController.clear();
                      });

                      final selectedCategory = _categories.firstWhere(
                        (cat) => cat['category'] == val,
                        orElse: () => {},
                      );

                      if (selectedCategory.isNotEmpty &&
                          selectedCategory['id'] != null) {
                        await fetchSubcategoryData(
                            selectedCategory['id'].toString());
                      }
                    },
                    isRequired: true,
                    isLoading: isCategoryLoading,
                  ),
                  const SizedBox(height: 16),
                  Sinupcustom(
                    label: 'Business SubCategory',
                    value: subCategoryController.text.isNotEmpty
                        ? subCategoryController.text
                        : null,
                    items: _subcategories
                        .map((sub) => sub['subcategory'].toString())
                        .toList(),
                    onChanged: (val) {
                      if (businessCategoryController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Please select a Business Category first'),
                            backgroundColor: Colors.redAccent,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }
                      subCategoryController.text = val ?? '';
                      setState(() {});
                    },
                    isRequired: true,
                    isLoading: isSubCategoryLoading,
                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: businessNameController,
                    label: 'Business Name',
                    keyboardType: TextInputType.text,
                    obscureText: false,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                    isRequired: true,
                    focusNode: _businessNameNode, // Assign the FocusNode
                  ),
                ],

                /// STEP 3
                if (currentStep == 3) ...[
                  Sinupcustom(
                    label: 'Company Type',
                    value: selectedCompanyType,
                    items: companyTypes
                        .map((type) => type['name'].toString())
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedCompanyType = val;
                      });
                    },
                    isRequired: true,
                  ),
                  const SizedBox(height: 16),
                  Sinupcustom(
                    label: 'State',
                    value: selectedState,
                    items: states.map((s) => s['name'].toString()).toList(),
                    onChanged: (val) async {
                      final selected = states.firstWhere(
                        (s) => s['name'] == val,
                        orElse: () => {},
                      );

                      if (selected.isNotEmpty && selected['id'] != null) {
                        final stateId = int.parse(selected['id'].toString());

                        setState(() {
                          selectedState = val;
                          selectedCity = null;
                          cities = [];
                          isCityLoading = true;
                        });

                        final cityList = await fetchCities(stateId);

                        setState(() {
                          cities = cityList;
                          isCityLoading = false;
                        });
                      }
                    },
                    isLoading: isLoading,
                    // 👈 Add loader here
                    isRequired: true,
                  ),
                  const SizedBox(height: 16),
                  Sinupcustom(
                    label: 'City',
                    value: selectedCity,
                    items: cities.map((c) => c['name'].toString()).toList(),
                    onChanged: (val) => setState(() => selectedCity = val),
                    isLoading: isCityLoading,
                    // 👈 Add loader here
                    isRequired: true,
                  ),
                ],

                /// STEP 4
                if (currentStep == 4) ...[
                  CustomDarkTextField(
                    controller: addressController,
                    label: 'Address',
                    keyboardType: TextInputType.text,
                    obscureText: false,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                    isRequired: true,
                    focusNode: _addressNode, // Assign the FocusNode
                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: referralController,
                    label: 'Referral code (optional)',
                    keyboardType: TextInputType.text,
                    obscureText: false,
                    focusNode: _referralNameNode, // Assign the FocusNode
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      print('GestureDetector tapped: Opening map dialog.');
                      _openMapDialog(context);
                    },
                    child: (previewAddress == null || previewAddress!.isEmpty)
                        ? Locationwidget(
                      onTap: () {
                        print('Locationwidget tapped: Handling location tap.');
                        _handleLocationTap(context);
                      },
                    )
                        : Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151616),
                        border: Border.all(
                            color: const Color(0xFFB27B2B), width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline,
                              color: Color(0xFFB27B2B)),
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
                                    Icon(Icons.location_on_outlined,
                                        size: 18, color: Colors.white),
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
                  GradientButton(
                    text: 'Finish',
                    isLoading: isButtonClicked, // 👈 will show loader
                    onTap: isButtonClicked
                        ? null
                        : () async {
                            setState(() => isButtonClicked = true);
                            await signup(context);
                            if (mounted) {
                              setState(() => isButtonClicked = false);
                            }
                          },
                  ),
                ],

                const SizedBox(height: 38),

                if (currentStep < 4)
                  GradientButton(
                    text: 'Next',
                    isLoading: isButtonClicked,
                    onTap: isButtonClicked
                        ? null
                        : () async {
                      FocusScope.of(context).unfocus();
                      setState(() => isButtonClicked = true);

                      if (!await hasInternetConnection()) {
                        setState(() => isButtonClicked = false); // Stop loader
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NoInternetScreen(
                              onRetry: () {
                                Navigator.pop(context); // close NoInternetScreen
                                // Retry button tap
                              },
                            ),
                          ),
                        );
                        return;
                      }

                      _nextStep();

                      Future.delayed(const Duration(milliseconds: 500), () {
                        if (mounted) {
                          setState(() => isButtonClicked = false);
                        }
                      });
                    },
                  ),


                const SizedBox(height: 16),

                AuthRedirectText(
                  questionText: 'Already have an account?',
                  actionText: 'Login',
                  questionColor: AppColors.greyLight,
                  actionColor: AppColors.yellowHead,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AuthLoginScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
