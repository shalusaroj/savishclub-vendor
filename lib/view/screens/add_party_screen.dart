import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/InputDecoration.dart';
import '../../widgets/PhoneInputField.dart';
import '../../widgets/SubmitButtonBar.dart';
import '../../widgets/UserTypeSelector.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';
import '../../widgets/state_city_selector.dart';
import 'cus_supp_profile _screen.dart';
import 'khata_book_screen.dart';

class AddPartyScreen extends StatefulWidget {
  final String? initialName;
  final String? initialPhone;
  final String? userId;
  final bool? isCustomer;  // <-- add this parameter (optional)


  AddPartyScreen({this.initialName, this.initialPhone, this.userId,this.isCustomer});

  @override
  _AddPartyScreenState createState() => _AddPartyScreenState();
}

class _AddPartyScreenState extends State<AddPartyScreen> {
  TextEditingController _partyNameController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _gstinController = TextEditingController();
  TextEditingController _address1Controller = TextEditingController();
  TextEditingController _address2Controller = TextEditingController();
  TextEditingController _pincodeController = TextEditingController();
  TextEditingController _cityController = TextEditingController();
  TextEditingController _stateController = TextEditingController();

  String _selectedType = "CUSTOMER";
  bool _showGstinFields = false;
  bool _isShippingSameAsBilling = false;
  bool isSubmitting = false;
  bool _isFetching = false;

  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> cities = [];

  String? _selectedState;
  int? _selectedStateId;
  String? _selectedCity;
  int? _selectedCityId;

  int? userId;
  FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    print("🟡 initialName: ${widget.initialName}");
    print("🟡 initialPhone: ${widget.initialPhone}");
    print("🟡 userId: ${widget.userId}");
    print("🟡 isCustomer flag from previous screen: ${widget.isCustomer}");

    // Initialize party name and phone if provided
    if (widget.initialName != null) _partyNameController.text = widget.initialName!;
    if (widget.initialPhone != null) _phoneController.text = widget.initialPhone!;

    // Set _selectedType based on isCustomer flag if provided,
    // else default to CUSTOMER
    if (widget.isCustomer != null) {
      _selectedType = widget.isCustomer! ? "CUSTOMER" : "SUPPLIER";
    } else {
      _selectedType = "CUSTOMER"; // fallback default
    }

    fetchKhatabookUser();
    fetchStates();
  }



  Future<void> fetchKhatabookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUser.php?user_id=${widget.userId}&vendor_id=$vendorId';

    print('Request URL: $url'); // <-- Print full URL (request info)

    try {
      final response = await http.get(Uri.parse(url));
      // 👇 Debug print full response body
      print("📦 API Response: ${response.body}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.isNotEmpty) {
          setState(() {
            userId = data['user_id'];

            if ((_partyNameController.text.isEmpty) && data['name'] != null) {
              _partyNameController.text = data['name'];
            }
            if ((_phoneController.text.isEmpty) && data['phone_number'] != null) {
              _phoneController.text = data['phone_number'];
            }

            _gstinController.text = data['GSTIN'] ?? "";
            _pincodeController.text = data['pincode'] ?? "";
            _cityController.text = data['city'] ?? "";
            _stateController.text = data['state'] ?? "";
            _address1Controller.text = data['address1'] ?? "";
            _address2Controller.text = data['address2'] ?? "";
            if (widget.isCustomer == null) {
              _selectedType = data['customer_type']?.toUpperCase() ?? "CUSTOMER";
            }
            _selectedStateId = data['state_id'];
            _selectedState = data['state'];
            _selectedCityId= data['city_id'];
            _selectedCity = data['city'];
          });

          if (_selectedStateId != null) {
            fetchCities(_selectedStateId!);
          }
        }
      }
    } catch (e) {
      print("❌ Error: $e");
    }
  }

  Future<void> fetchStates() async {
    const String url = 'https://www.savieshclub.com/restapi/vendor/getStates.php';
    try {
      final response = await http.get(Uri.parse(url));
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
    }
  }

  Future<void> fetchCities(int stateId) async {
    String url = 'https://www.savieshclub.com/restapi/vendor/getCities.php?state_id=$stateId';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Map<String, dynamic>> fetchedCities = List<Map<String, dynamic>>.from(data['data']);

        setState(() {
          cities = fetchedCities;

          // ✅ Only set selected city if we have a city ID and the list includes it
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
    }
  }

  Future<void> _fetchUserByPhone(String phoneNumber) async {
    if (_isFetching) return;
    setState(() => _isFetching = true);
    final String url = 'https://www.savieshclub.com/restapi/vendor/getKhatabookUserByPhone.php?phone_number=$phoneNumber';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['user'] != null) {
          final user = data['user'];
          setState(() {
            _partyNameController.text = user['name'] ?? "";
            _phoneController.text = user['phone_number'] ?? "";
            _gstinController.text = user['GSTIN'] ?? "";
            _pincodeController.text = user['pincode'] ?? "";
            _cityController.text = user['city'] ?? "";
            _stateController.text = user['state'] ?? "";
            _address1Controller.text = user['address1'] ?? "";
            _address2Controller.text = user['address2'] ?? "";
            _selectedType = user['customer_type']?.toUpperCase() ?? "CUSTOMER";
            _selectedStateId = user['state_id'];
            _selectedState = user['state'];
            _selectedCityId = user['city_id'];
            _selectedCity = user['city'];
          });
        }
      }
    } catch (e) {
      print('❌ Phone fetch error: $e');
    } finally {
      setState(() => _isFetching = false);
    }
  }

  Future<void> updateKhatabookUser() async {
    if (!_validateInputs()) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/khatabookUser.php');

    final body = jsonEncode({
      "user_id": widget.userId,
      "vendor_id": vendorId,
      "customer_type": _selectedType.toLowerCase(),
      "name": _partyNameController.text,
      "phone_number": _phoneController.text,
      "GSTIN": _gstinController.text,
      "pincode": _pincodeController.text,
      "city": _selectedCity,
      "state": _selectedState,
      "city_id": _selectedCityId,
      "state_id": _selectedStateId,
      "address1": _address1Controller.text,
      "address2": _address2Controller.text,
    });

    print('🔼 Update Request Body:\n${const JsonEncoder.withIndent('  ').convert(jsonDecode(body))}');

    setState(() => isSubmitting = true);

    try {
      final response = await http.put(url, headers: {'Content-Type': 'application/json'}, body: body);

      final prettyResponse = const JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
      print('✅ Response Status: ${response.statusCode}');
      print('📥 Response Body:\n$prettyResponse');

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        showUpdateSuccessDialog();
      } else {
        print('❌ Update failed');
      }
    } catch (e) {
      print('❌ Update Error: $e');
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  void showUpdateSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.charcoal, AppColors.charcoalDark],
              ),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Success",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.yellowHead,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "User updated successfully",
                  style: TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      Navigator.pop(context, true); // Go back and trigger refresh
                    },
                    child: const Text("OK", style: TextStyle(color: AppColors.yellowHead)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  bool _validateInputs() {
    final phone = _phoneController.text.trim();
    final name = _partyNameController.text.trim();
    final pincode = _pincodeController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Party Name and Mobile Number are required!"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Phone number must be exactly 10 digits."),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    if (pincode.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(pincode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pincode must be 6 digits."),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }



  Future<String?> createKhatabookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/khatabookUser.php');

    final body = jsonEncode({
      "vendor_id": vendorId,
      "customer_type": _selectedType.toLowerCase(),
      "name": _partyNameController.text,
      "phone_number": _phoneController.text,
      "GSTIN": _gstinController.text,
      "pincode": _pincodeController.text,
      "city": _selectedCity,
      "state": _selectedState,
      "city_id": 1,
      "state_id": _selectedStateId,
      "address1": _address1Controller.text,
      "address2": _address2Controller.text,
    });
    print('📤 Request Body:\n$body');


    setState(() => isSubmitting = true);

    try {
      final response = await http.post(url, headers: {'Content-Type': 'application/json'}, body: body);
      print('📥 Response Body:\n${response.body}');

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['user_id'].toString();
      }
    } catch (e) {
      print("❌ Create Error: $e");
    } finally {
      setState(() => isSubmitting = false);
    }
    return null;
  }

  void _validateAndProceed() async {
    final phone = _phoneController.text.trim();
    final name = _partyNameController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Party Name and Mobile Number are required!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Phone number must be exactly 10 digits."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final pincode = _pincodeController.text.trim();
    if (pincode.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(pincode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pincode must be 6 digits."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String? newUserId = await createKhatabookUser();
    if (newUserId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SingleCusSupScreen(userId: newUserId)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Selected City ID: $_selectedCityId');
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => KhataBookScreen()), // 🧠 Replace with your khatabook screen widget
        );
        return false; // Prevent default back action
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0,right: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 60,),
                  Row(
                    children: [
                      BackButtonWidget(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => KhataBookScreen()),
                          );
                        },
                      ),

                      SizedBox(width: 77,),
                      Text(
                        'Add party',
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
                  SizedBox(height: 35,),

                  Container(
                    decoration: sharedContainerDecoration(), // Apply gradient decoration here
                    child: TextField(
                      controller: _partyNameController,
                      decoration: customInputDecoration("Party Name *"),
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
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
                    decoration: customInputDecoration("Phone Number"),
                  ),

                  SizedBox(height: 16),
                  Container(
                    decoration: sharedContainerDecoration(), // Apply gradient decoration here
                    child: UserTypeSelector(
                      selectedType: _selectedType,
                      onChanged: (value) => setState(() => _selectedType = value),
                    ),

                  ),
                  SizedBox(height: 30),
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
                          "ADD GSTIN ADDRESS (OPTIONAL)",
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
                  if (_showGstinFields) ...[
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextField(
                        controller: _gstinController,
                        decoration: customInputDecoration("GSTIN"),
                        style: TextStyle(
                          color: const Color(0xFF999999) /* light-grey */,
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    SizedBox(height: 12),
                    Container(
                        decoration: sharedContainerDecoration(), // Apply gradient decoration here
                        child: TextField(controller: _address1Controller, decoration: customInputDecoration("Flat / Building Number"),
                            style: TextStyle(
                            color: const Color(0xFF999999) /* light-grey */,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),)),
                    SizedBox(height: 12),
                    Container(
                        decoration: sharedContainerDecoration(), // Apply gradient decoration here

                        child: TextField(controller: _address2Controller,
                            decoration: customInputDecoration("Area / Locality"),
                          style: TextStyle(
                            color: const Color(0xFF999999) /* light-grey */,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        )),
                       SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(),
                      child: TextFormField(
                        controller: _pincodeController,
                        decoration: customInputDecoration("Pincode"),
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Pincode is required';
                          } else if (!RegExp(r'^\d{6}\$').hasMatch(value)) {
                            return 'Pincode must be 6 digits';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 12),
                       StateCitySelector(
                      states: states,
                      cities: cities,
                      selectedStateId: _selectedStateId,
                      selectedCity: _selectedCity,
                      selectedCityId: _selectedCityId, // ✅ Pass the ID too

                      onStateChanged: (int? newStateId, String? newStateName) {
                        setState(() {
                          _selectedStateId = newStateId;
                          _selectedState = newStateName;
                          if (newStateId != null) fetchCities(newStateId);
                        });
                      },
                      onCityChanged: (int? newCityId, String? newCityName) => setState(() {
                        _selectedCityId = newCityId;  // if you track city id
                        _selectedCity = newCityName;  // your city name variable
                      }),
                    ),

                       SizedBox(height: 12),
                       CheckboxListTile(
                      title: Text("Shipping address same as billing address?", style: TextStyle(color: Color(0xFFFEEB89),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),),
                      value: _isShippingSameAsBilling,
                      onChanged: (value) => setState(() => _isShippingSameAsBilling = value ?? true),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ],
              ),
            ),
          ),
          bottomNavigationBar: SubmitButtonBar(
            isSubmitting: isSubmitting,
            isUpdate: userId != null,
            selectedType: _selectedType,
            onPressed: () => userId != null ? updateKhatabookUser() : _validateAndProceed(),
          ),
        ),
      ),
    );
  }
}
