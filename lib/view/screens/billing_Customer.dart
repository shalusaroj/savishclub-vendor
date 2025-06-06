import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';

import '../../widgets/InputDecoration.dart';
import '../../widgets/PhoneInputField.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';
import '../../widgets/state_city_selector.dart';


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


  String _selectedGender = "MALE"; // Default selection
  bool _showGstinFields = false; // Controls visibility of additional fields
  bool _isShippingSameAsBilling = false; // Tracks checkbox state
  bool isLoading = false; // For state dropdown loader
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



  FocusNode _focusNode = FocusNode();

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
      isCityLoading = true;
    });

    try {
      final response = await http.get(Uri.parse(url));
      print("Raw Responsec: ${response.body}"); // ✅ Fix: Properly print response body

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          cities = List<Map<String, dynamic>>.from(data['data']);
          _selectedCity = null; // Reset city when state changes
        });
      } else {
        print("Failed to load cities. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        isCityLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserByPhone(String phoneNumber) async {
    if (_isFetching) return;

    setState(() {
      _isFetching = true;
    });

    final String url = 'https://www.savieshclub.com/restapi/vendor/getCustomer.php?phone=$phoneNumber';

    print('🔵 Calling API: $url');

    try {
      final response = await http.get(Uri.parse(url));

      print('🟢 Response Status Code: ${response.statusCode}');
      print('🟢 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = jsonDecode(response.body);
          print('🟢 Parsed JSON Data: $data');

          if (data.containsKey('status') && data['status'] == "success" && data.containsKey('data')) {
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
                  orElse: () => {'id': 0})['id']) ?? 0;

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
      setState(() {
        _isFetching = false;
      });
    }
  }

  Future<void> _addCustomer() async {
    // ✅ Validate form before submission
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required field valid.')),
      );
      return; // 🔴 Stop if form is invalid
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
        _showPaymentDialog(); // ✅ Success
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
      setState(() {
        isSubmitting = false; // Hide loading indicator
      });
    }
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
              primary: Colors.orange,     // header background color
              onPrimary: Colors.black,    // header text color
              surface: Colors.black,      // background color
              onSurface: Colors.orange,   // text color for dates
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

  Future<void> _createOrder({
    required String paymentMode,
    required String couponCode,
  }) async {
    final String url = 'https://www.savieshclub.com/restapi/vendor/createOrder.php';

    // Prepare order data. Adjust values as needed.
    Map<String, dynamic> orderData = {
      "phone": _phoneController.text,
      "vendor_id": "127", // Replace with actual vendor id if available
      "amount": 100.50, // Replace with actual amount if available
      "address": _address1Controller.text,
      "city": _selectedCity ?? "",
      "state": _selectedState ?? "",
      "country": "USA", // Replace or retrieve from form if needed
      "pincode": _pincodeController.text,
      "people": 2, // Hardcoded for now
      "d_date": _dobController.text, // Using DOB as delivery date (adjust as needed)
      "d_time": "18:30", // Hardcoded delivery time
      "subscription": "monthly", // Hardcoded subscription
      "location": "Downtown", // Hardcoded location
      "payment_status": "completed", // Hardcoded payment status
      "payment_method": "credit_card", // Hardcoded payment method
      "payment_mode": paymentMode.toLowerCase(),
      "reference_id": "REF123456", // Hardcoded reference id
      "products": [
        {
          "product_id": "P001",
          "product_name": "Product 1",
          "product_image": "https://example.com/product1.jpg",
          "quantity": 2
        },
        {
          "product_id": "P002",
          "product_name": "Product 2",
          "product_image": "https://example.com/product2.jpg",
          "quantity": 1
        }
      ]
    };

    try {
      print("🔵 Sending Order Data: $orderData");
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(orderData),
      );
      print("🟢 Order Response Status: ${response.statusCode}");
      print("🟢 Order Response Body: ${response.body}");

      final Map<String, dynamic> responseData = jsonDecode(response.body);
      if (response.statusCode == 200 && responseData["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Order created successfully!"), backgroundColor: Colors.green),
        );
        // Navigate to OrderScreen after successful order creation
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MyOrder()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to create order: ${responseData['message']}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("❌ Error creating order: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong while creating order!"), backgroundColor: Colors.red),
      );
    }
  }


  void _showPaymentDialog() {
    String? _selectedPaymentMode;
    TextEditingController _couponCodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent, // Transparent to allow gradient
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1F1F1F), // dark gray top
                  Color(0xFF2C2C2C), // darker gray bottom
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Payment & Coupon",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Payment Mode Dropdown
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.2),
                    labelText: "Select Payment Mode",
                    labelStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  dropdownColor: Colors.black87,
                  iconEnabledColor: Colors.white70,
                  value: _selectedPaymentMode,
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: "Cash", child: Text("Cash")),
                    DropdownMenuItem(value: "Card", child: Text("Card")),
                    DropdownMenuItem(value: "UPI", child: Text("UPI")),
                    DropdownMenuItem(value: "Bank Transfer", child: Text("Bank Transfer")),
                  ],
                  onChanged: (value) {
                    _selectedPaymentMode = value;
                  },
                ),
                const SizedBox(height: 12),

                // Coupon Code TextField
                TextField(
                  controller: _couponCodeController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.2),
                    labelText: "Enter Coupon Code",
                    labelStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      child: const Text("Cancel", style: TextStyle(color: Color(0xFFB37C2C))),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        backgroundColor: Color(0xFFB37C2C),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Confirm Order", style: TextStyle(color: Colors.black)),
                      onPressed: () async {
                        String paymentMode = _selectedPaymentMode ?? "Not Selected";
                        String couponCode = _couponCodeController.text;
                        Navigator.of(context).pop();

                        await _createOrder(paymentMode: paymentMode, couponCode: couponCode);

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => MyOrder()),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
            ? Center(child: CircularProgressIndicator())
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
                  RichText(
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
                  const SizedBox(height: 4), // Optional spacing between label and field
                  PhoneInputField(
                    controller: _phoneController,
                    onChanged: _fetchUserByPhone,
                    decoration: customInputDecoration("", isRequired: false, useRichLabel: false), // no label inside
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
                      decoration: sharedContainerDecoration(), // Your gradient decoration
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
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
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
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextFormField(
                        controller: _AphoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'ALTERNATIVE Mobile Number',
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
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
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
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextField(
                        controller: _dobController,
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                        readOnly: true,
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
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today, color: Color(0xFF999999)),
                            onPressed: () => _selectDate(context),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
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
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextFormField(
                        controller: _gstinController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'GSTIN is required';
                          }
                          // Optional: Add GSTIN format validation here
                          return null;
                        },
                        decoration: InputDecoration(
                          label: RichText(
                            text: const TextSpan(
                              text: 'GSTIN',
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
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999), // light-grey
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextField(
                        controller: _address1Controller,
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
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999), // light-grey
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextField(
                        controller: _address2Controller,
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
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF999999), // light-grey
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextFormField(
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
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
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Pincode is required';
                          if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) return 'Enter a valid 6-digit pincode';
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

                    StateCitySelector(
                      states: states,
                      cities: cities,
                      selectedStateId: _selectedStateId,
                      selectedCity: _selectedCity,
                      selectedCityId: _selectedCityId,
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

                    CheckboxListTile(
                      title: Text(
                        "Shipping address same as billing address?",
                        style:TextStyle(
                          color: const Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _isShippingSameAsBilling,
                      onChanged: (bool? value) {
                        setState(() {
                          _isShippingSameAsBilling = value ?? true;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        bottomNavigationBar: Container(
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, -2),
                spreadRadius: 0,
              )
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: isSubmitting
              ? Center(child: CircularProgressIndicator())
              :
          Container(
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
                  color: const Color(0xFF545454),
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
