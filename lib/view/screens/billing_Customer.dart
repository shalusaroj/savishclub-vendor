import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/InputDecoration.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/PhoneInputField.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';
import '../../widgets/state_city_selector.dart';
import 'Billing_screen.dart';
import 'helper/hasInternetConnection.dart';


class BillingCustomerScreen extends StatefulWidget {

  const BillingCustomerScreen({Key? key}) : super(key: key);


  @override
  _BillingCustomerScreenState createState() => _BillingCustomerScreenState();
}

class _BillingCustomerScreenState extends State<BillingCustomerScreen> {

  TextEditingController _partyNameController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _AphoneController = TextEditingController();
  TextEditingController _gstinController = TextEditingController();
  TextEditingController _address1Controller = TextEditingController();
  TextEditingController _address2Controller = TextEditingController();
  TextEditingController _pincodeController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _dobController = TextEditingController();

  String _selectedGender = "MALE";
  bool _showGstinFields = false;
  bool _isShippingSameAsBilling = false;
  bool isLoading = false;
  List<Map<String, dynamic>> states = [];

  String? _selectedState; // To hold the selected state
  int? _selectedStateId; // To hold the state ID
  String? _selectedCity; // To hold the selected city
  bool _isFetching = false; // To prevent multiple API calls
  int? _selectedCityId;

  List<Map<String, dynamic>> cities = []; // List to hold city data
  bool isCityLoading = false; // City loading state
  bool isSubmitting = false;
  DateTime? _selectedDate;
  final _formKey = GlobalKey<FormState>();
  bool isStatesLoading = false;
  bool isCitiesLoading = false;
  bool _isCustomerAdded = false;
  Map<String, dynamic>? _currentCustomerData;


  FocusNode _focusNode = FocusNode();


  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }


  Future<void> fetchStates() async {
    // 🔌 Check internet connection
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchStates();          // Retry fetching states
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      isStatesLoading = true;
    });

    const String url = 'https://www.savieshclub.com/restapi/vendor/getStates.php';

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
        if (data['states'] is List) {
          setState(() {
            states = List<Map<String, dynamic>>.from(data['states']);
          });
        }
      }
    } catch (e) {
      print("❌ Error fetching states: $e");
    } finally {
      if (mounted) {
        setState(() {
          isStatesLoading = false;
        });
      }
    }
  }

  Future<void> fetchCities(int stateId) async {
    // 🔌 Check internet connection
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchCities(stateId);   // Retry with same stateId
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      isCitiesLoading = true;
    });

    String url = 'https://www.savieshclub.com/restapi/vendor/getCities.php?state_id=$stateId';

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
        final List<Map<String, dynamic>> fetchedCities = List<Map<String, dynamic>>.from(data['data']);

        setState(() {
          cities = fetchedCities;

          if (_selectedCityId != null) {
            final city = fetchedCities.firstWhere(
                  (c) => c['id'] == _selectedCityId,
              orElse: () => {},
            );
            if (city.isNotEmpty) {
              _selectedCity = city['city'];
            }
          }
        });
      }
    } catch (e) {
      print("❌ Error fetching cities: $e");
    } finally {
      if (mounted) {
        setState(() {
          isCitiesLoading = false;
        });
      }
    }
  }

  Future<void> _setCustomerAddedStatusAndData(bool value, Map<String, dynamic>? customerData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isCustomerAdded', value);
    if (value && customerData != null) {
      await prefs.setString('current_customer_data', json.encode(customerData));
    } else {
      await prefs.remove('current_customer_data');
    }
    setState(() {
      _isCustomerAdded = value;
      _currentCustomerData = customerData;
      print('Customer status set to: $_isCustomerAdded');
      print('Customer Data set to: $_currentCustomerData');
    });
  }

  Future<void> _fetchUserByPhone(String phoneNumber) async {
    if (_isFetching) return;

    // 🔌 Check internet connection
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _fetchUserByPhone(phoneNumber); // Retry with same phone
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      _isFetching = true;
    });

    final String url = 'https://www.savieshclub.com/restapi/vendor/getCustomer.php?phone=$phoneNumber';

    print('🔵 Calling API: $url');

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

      print('🟢 Response Status Code: ${response.statusCode}');
      print('🟢 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = jsonDecode(response.body);
          print('🟢 Parsed JSON Data: $data');

          if (data.containsKey('status') &&
              data['status'] == "success" &&
              data.containsKey('data')) {
            final user = data['data'];

            setState(() {
              _partyNameController.text = user['name'] ?? "";
              _phoneController.text = user['phone'] ?? "";
              _AphoneController.text = user['a_phone'] ?? "";
              _gstinController.text = user['gst'] ?? "";
              _emailController.text = user['email'] ?? "";
              _pincodeController.text = user['location'] ?? "";
              _address1Controller.text = user['address'] ?? "";
              _address2Controller.text = user['address'] ?? "";
              _selectedGender = user['gender']?.toUpperCase() ?? "";

              _selectedState = user['state'] ?? "";
              _selectedCity = user['city'] ?? "";

              _selectedStateId = (states.firstWhere(
                    (state) => state['name'] == _selectedState,
                orElse: () => {'id': 0},
              )['id']) ?? 0;

              if (_selectedStateId != null) {
                fetchCities(_selectedStateId!);
              }
            });

            print('✅ User data successfully updated in the UI.');
          } else {
            print('❌ Error: "data" key is missing or "status" is not "success"');
          }
        } catch (e) {
          print('❌ Error parsing JSON: $e');
        }
      } else {
        print('❌ Failed to load data. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Network Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isFetching = false;
        });
      }
    }
  }

  Future<void> _addCustomer() async {
    // ✅ Validate form before submission

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _addCustomer(); // Retry with same phone
              },
            ),
          ),
        );
      }
      return;
    }


    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar(); // hide any previous one
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields correctly.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // 🔌 Check internet connection
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _addCustomer();         // Retry form submission
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      isSubmitting = true; // Show loading indicator
    });

    final String url = 'https://www.savieshclub.com/restapi/vendor/addCustomer.php';

    Map<String, dynamic> requestData = {
      "name": _partyNameController.text,
      "email": _emailController.text,
      "phone": _phoneController.text,
      "a_phone": _AphoneController.text,
      "address": _address1Controller.text,
      "location": _pincodeController.text,
      "city": _selectedCity ?? "",
      "state": _selectedState ?? "",
      "country": "India",
      "gst": _gstinController.text,
      "booking": 5,
      "premium": "yes",
      "dob": _dobController.text,
      "gender": _selectedGender.toLowerCase(),
      "last_login": DateFormat('dd-MM-yyyy').format(DateTime.now()),
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestData),
      );

      print('🔵 API Response: ${response.body}');
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData["status"] == "success") {
        // Prepare the customer data to be returned/saved
        Map<String, dynamic> customerToSave = {
          'customer_id': responseData['customer_id'] ?? requestData['phone'],
          'name': requestData['name'],
          'email': requestData['email'],
          'phone': requestData['phone'],
          'address': requestData['address'],
          'city': requestData['city'],
          'state': requestData['state'],
          'gst': requestData['gst'],
        };

        _setCustomerAddedStatusAndData(true, customerToSave);

        // ✅ Show dialog and navigate only after OK
        _showDialog(
          context,
          title: "Customer Added",
          content: "Customer has been added successfully!",
          onOkay: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => BillingScreen()),
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to add customer: ${responseData['message']}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong!"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false; // Hide loading indicator
        });
      }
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


  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.yellowHead,     // header background color
              onPrimary: Colors.black,    // header text color
              surface: Colors.black,      // background color
              onSurface:AppColors.yellowHead,   // text color for dates
            ),
            dialogBackgroundColor: Colors.black,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Widget _buildDarkGenderOption(String gender) {
    final bool isSelected = _selectedGender == gender;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = gender;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFB37C2C) // Border color when selected (golden-brown)
                : const Color(0xFF999999), // Border color when not selected (light grey)
            width: 1.5,
          ),
        ),
        child: Text(
          gender,
          style: TextStyle(
            color: isSelected ? AppColors.charcoal : Colors.white,
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 300), () {
      FocusScope.of(context).requestFocus(_focusNode);
    });
    fetchStates();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: isLoading
            ? Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
       : SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 60,),
                  Row(
                    children: [
                      BackButtonWidget(),
                      SizedBox(width: 77,),
                      Text(
                        'Add Customer',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFFFEEB89) /* head */,
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 30),
                  Container(
                    decoration: sharedContainerDecoration(),
                    child: TextFormField(
                      controller: _partyNameController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Party Name is required';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        label: RichText(
                          text: TextSpan(
                            text: 'Party Name',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                            children: const [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  PhoneInputField(
                    controller: _phoneController,
                    onChanged: _fetchUserByPhone,
                    decoration: InputDecoration(
                      label: RichText(
                        text: const TextSpan(
                          text: 'Phone Number',
                          style: TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Phone number is required';
                      }
                      if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                        return 'Enter a valid 10-digit phone number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          text: "Choose Gender",
                          style: TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(0.5, -1.64),
                            end: Alignment(0.5, 1.0),
                            colors: [
                              AppColors.charcoal,
                              AppColors.charcoalDark,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Color(0x5BD4AD55)),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildDarkGenderOption("MALE"),
                            _buildDarkGenderOption("FEMALE"),
                            _buildDarkGenderOption("OTHERS"),
                          ],
                        ),
                      ),
                    ],
                  ),



                  SizedBox(height: 16),

                  InkWell(
                    onTap: () => setState(() => _showGstinFields = !_showGstinFields),
                    child: Row(
                      children: [
                        Icon(
                          _showGstinFields ? Icons.remove : Icons.add,
                          color: _showGstinFields ? Color(0xFFFEEB89) : Color(0xFF999999), // 🔄 Dynamic color
                        ),
                        SizedBox(width: 8),
                        Text(
                          "ADD GSTIN ADDRESS",
                          style: TextStyle(
                            color: _showGstinFields ? Color(0xFFFEEB89) : Color(0xFF999999), // 🔄 Matches icon
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Expanded Section for GSTIN and Address
                  if (_showGstinFields) ...[
                    SizedBox(height: 12),

                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _emailController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email is required';
                          }
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'Email',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _AphoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'Alternate Mobile Number',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        validator: (value) {
                          if (value != null && value.isNotEmpty && !RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                            return 'Enter a valid 10-digit mobile number';
                          }
                          return null;
                        },
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),


                    SizedBox(height: 12),

                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _dobController,
                        readOnly: true,
                        onTap: () => _selectDate(context),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Date Of Birth is required' : null,
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'Date of Birth',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF999999)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                      ),
                    ),

                    SizedBox(height: 12),

                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _gstinController,
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'GST NO',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _address1Controller,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Flat / Building is required' : null,
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'Flat / Building Number',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _address2Controller,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Area / Locality is required' : null,
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'Area / Locality',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Pincode is required';
                          if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) return 'Enter a valid 6-digit pincode';
                          return null;
                        },
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'Pincode',
                              style: TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    StateCitySelector(
                      states: states,
                      cities: cities,
                      selectedStateId: _selectedStateId,
                      selectedCity: _selectedCity,
                      selectedCityId: _selectedCityId,
                      isStatesLoading: isStatesLoading,
                      isCitiesLoading: isCitiesLoading,
                      onStateChanged: (int? newStateId, String? newStateName) {
                        setState(() {
                          _selectedStateId = newStateId;
                          _selectedState = newStateName;
                          if (newStateId != null) fetchCities(newStateId);
                          _selectedCityId = null; // Clear city if state changes
                          _selectedCity = null;
                        });
                      },
                      onCityChanged: (int? newCityId, String? newCityName) {
                        setState(() {
                          _selectedCityId = newCityId;
                          _selectedCity = newCityName;
                        });
                      },
                    ),


                    SizedBox(height: 12),

                    // CheckboxListTile(
                    //   title: Text(
                    //     "Shipping address same as billing address?",
                    //     style:TextStyle(
                    //       color: const Color(0xFF999999),
                    //       fontSize: 14,
                    //       fontFamily: 'Urbanist',
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ),
                    //   value: _isShippingSameAsBilling,
                    //   onChanged: (bool? value) {
                    //     setState(() {
                    //       _isShippingSameAsBilling = value ?? true;
                    //     });
                    //   },
                    //   controlAffinity: ListTileControlAffinity.leading,
                    // ),
                  ],
                ],
              ),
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
          child: isSubmitting
              ?  Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
              : Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
              ),
              borderRadius: BorderRadius.circular(80),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(80),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _addCustomer,
              child: isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                "Add Customer",
                style: TextStyle(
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
    );
  }
}