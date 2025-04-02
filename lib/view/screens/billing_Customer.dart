import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';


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
  TextEditingController _cityController = TextEditingController();
  TextEditingController _stateController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _dobController = TextEditingController();



  String _selectedGender = "MALE"; // Default selection
  bool _showGstinFields = false; // Controls visibility of additional fields
  bool _isShippingSameAsBilling = false; // Tracks checkbox state
  bool isLoading = false; // For state dropdown loader
  List<dynamic> states = [];

  String? _selectedState; // To hold the selected state
  int? _selectedStateId; // To hold the state ID
  String? _selectedCity; // To hold the selected city
  bool _isFetching = false; // To prevent multiple API calls

  List<Map<String, dynamic>> cities = []; // List to hold city data
  bool isCityLoading = false; // City loading state
  bool isSubmitting = false;
  DateTime? _selectedDate;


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

  void _onPhoneNumberChanged() {
    if (_phoneController.text.length == 10) {
      _fetchUserByPhone(_phoneController.text);
    }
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
        // ✅ Show the pop-up when customer is added successfully
        _showPaymentDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to add customer: ${responseData['message']}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong!"), backgroundColor: Colors.red),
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
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Widget _buildStateDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedStateId, // This should be nullable
      decoration: InputDecoration(
        labelText: "Select State",
        border: OutlineInputBorder(),
      ),
      onChanged: (int? newValue) {
        if (newValue != null) {
          setState(() {
            _selectedStateId = newValue;
            _selectedState = states.firstWhere(
                    (state) => state['id'] == newValue,
                orElse: () => {'name': ''})['name'];

            fetchCities(newValue);
          });
        }
      },
      items: states.map((state) {
        return DropdownMenuItem<int>(
          value: state['id'],
          child: Text(state['name']),
        );
      }).toList(),
    );
  }

  Widget _buildCityDropdown() {
    final uniqueCities = cities.map((city) => city['name'] as String).toSet().toList();

    return DropdownButtonFormField<String>(
      value: uniqueCities.contains(_selectedCity) ? _selectedCity : null, // Ensure it's valid
      decoration: InputDecoration(
        labelText: "City",
        border: OutlineInputBorder(),
      ),
      items: uniqueCities.map<DropdownMenuItem<String>>((cityName) {
        return DropdownMenuItem<String>(
          value: cityName,
          child: Text(cityName),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCity = value;
        });
      },
    );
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
        return AlertDialog(
          title: Text("Payment & Coupon"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "Select Payment Mode",
                  border: OutlineInputBorder(),
                ),
                value: _selectedPaymentMode,
                items: [
                  DropdownMenuItem(value: "Cash", child: Text("Cash")),
                  DropdownMenuItem(value: "Card", child: Text("Card")),
                  DropdownMenuItem(value: "UPI", child: Text("UPI")),
                  DropdownMenuItem(value: "Bank Transfer", child: Text("Bank Transfer")),
                ],
                onChanged: (value) {
                  _selectedPaymentMode = value;
                },
              ),
              SizedBox(height: 12),
              TextField(
                controller: _couponCodeController,
                decoration: InputDecoration(
                  labelText: "Enter Coupon Code",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: Text("Confirm Order"),
              onPressed: () async {
                String paymentMode = _selectedPaymentMode ?? "Not Selected";
                String couponCode = _couponCodeController.text;
                print("Payment Mode: $paymentMode, Coupon Code: $couponCode");
                Navigator.of(context).pop(); // Close the dialog

                // Call create order API with payment mode and coupon code
                await _createOrder(paymentMode: paymentMode, couponCode: couponCode);

                // After create order API completes, navigate to OrderScreen.
                // Replace OrderScreen() with your actual order screen widget.
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MyOrder()),
                );
              },
            ),
          ],
        );
      },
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

  void _validateAndProceed() async {
    if (_partyNameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Party Name and Mobile Number are required!"), backgroundColor: Colors.red),
      );
      return;
    }

  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Add Customer",
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
       : SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8),
                TextField(
                  controller: _partyNameController,
                  decoration: InputDecoration(
                    labelText: "Party Name *",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),

                // Mobile Number Field with India Code & Flag
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Image.asset('assets/images/india.png', width: 24, height: 16),
                          SizedBox(width: 4),
                          Text("+91"),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: InputDecoration(
                          labelText: "Mobile Number *",
                          border: OutlineInputBorder(),
                          counterText: "",
                        ),
                        onChanged: (value) {
                          if (value.length == 10) {  // Check if the phone number is 10 digits long
                            _fetchUserByPhone(value);  // Call API if valid phone number
                          }
                        },
                      ),
                    )

                  ],
                ),
                SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Text(
                    "chose gender?",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Radio(
                      value: "MALE",
                      groupValue: _selectedGender,
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value.toString();
                        });
                      },
                    ),
                    Text("MALE"),
                    Radio(
                      value: "FEMALE",
                      groupValue: _selectedGender,
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value.toString();
                        });
                      },
                    ),
                    Text("FEMALE"),
                    Radio(
                      value: "OTHERS",
                      groupValue: _selectedGender,
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value.toString();
                        });
                      },
                    ),
                    Text("OTHERS"),
                  ],
                ),

                SizedBox(height: 16),

                InkWell(
                  onTap: () {
                    setState(() {
                      _showGstinFields = !_showGstinFields; // Toggle visibility
                    });
                  },
                  child: Row(
                    children: [
                      Icon(_showGstinFields ? Icons.remove : Icons.add, color: Color(0xfc369bec)),
                      SizedBox(width: 8),
                      Text(
                        "ADD GSTIN ADDRESS (OPTIONAL)",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xfc369bec),
                        ),
                      ),
                    ],
                  ),
                ),

                // Expanded Section for GSTIN and Address
                if (_showGstinFields) ...[
                  SizedBox(height: 12),

                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _AphoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      labelText: "ALTERNATIVE Mobile Number *",
                      border: OutlineInputBorder(),
                      counterText: "",
                    ),


                  ),

                  SizedBox(height: 12),

                  TextField(
                    controller: _dobController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: "Date of Birth",
                      suffixIcon: IconButton(
                        icon: Icon(Icons.calendar_today),
                        onPressed: () => _selectDate(context),
                      ),
                      border: OutlineInputBorder(),

                    ),
                  ),

                  SizedBox(height: 12),


                  TextField(
                    controller: _gstinController,
                    decoration: InputDecoration(
                      labelText: "GSTIN",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Billing address",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.black45,
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _address1Controller,
                    decoration: InputDecoration(
                      labelText: "Flat / Building Number",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _address2Controller,
                    decoration: InputDecoration(
                      labelText: "Area / Locality",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _pincodeController,
                    decoration: InputDecoration(
                      labelText: "Pincode",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),

                  _buildStateDropdown(),

                  SizedBox(height: 12),


                  _buildCityDropdown(),

                  SizedBox(height: 12),

                  CheckboxListTile(
                    title: Text(
                      "Shipping address same as billing address?",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Color(0xfc369bec)),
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

        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: isSubmitting
              ? Center(child: CircularProgressIndicator())
              :
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              _addCustomer(); // Call the API function when button is clicked
            },
            child: isSubmitting
                ? CircularProgressIndicator(color: Colors.white)
                : Text("Add Customer", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );

  }
}
