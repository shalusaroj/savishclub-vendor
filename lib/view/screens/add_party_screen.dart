import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/InputDecoration.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/PhoneInputField.dart';
import '../../widgets/SubmitButtonBar.dart';
import '../../widgets/UserTypeSelector.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';
import '../../widgets/state_city_selector.dart';
import 'helper/hasInternetConnection.dart';
import 'khata_book_screen.dart';
import 'package:another_flushbar/flushbar.dart';


class AddPartyScreen extends StatefulWidget {
  final String? initialName;
  final String? initialPhone;
  final String? userId;
  final bool? isCustomer;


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
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> cities = [];

  String? _selectedState;
  int? _selectedStateId;
  String? _selectedCity;
  int? _selectedCityId;
  bool isStatesLoading = false;
  bool isCitiesLoading = false;
  OverlayEntry? _overlayEntry;


  String? userId;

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

  Future<void> fetchKhatabookUser({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchKhatabookUser(); // Retry
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUser.php?user_id=${widget.userId}&vendor_id=$vendorId';

    print('Request URL: $url');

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

      print("📦 API Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.isNotEmpty) {
          setState(() {
            userId = data['user_id']?.toString();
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
              _selectedType = (data['customer_type'] ?? "CUSTOMER").toString().toUpperCase();
            }

            _selectedStateId = (data['state_id'] is int) ? data['state_id'] : int.tryParse(data['state_id']?.toString() ?? '');
            _selectedState = data['state'] ?? "";
          });

          if (_selectedStateId != null) {
            await fetchCities(_selectedStateId!);
            setState(() {
              _selectedCityId = (data['city_id'] is int) ? data['city_id'] : int.tryParse(data['city_id']?.toString() ?? '');
              _selectedCity = data['city'] ?? "";
              print("✅ City after fetch: $_selectedCity ($_selectedCityId)");
            });
          }
        }
      }
    } catch (e) {
      print("❌ Error: $e");
    }
  }

  Future<void> fetchStates({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchStates();
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() => isStatesLoading = true);

    const String url = 'https://www.savieshclub.com/restapi/vendor/getStates.php';

    try {
      final response = await http.get(Uri.parse(url), headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      });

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
      setState(() => isStatesLoading = false);
    }
  }

  Future<void> fetchCities(int stateId, {bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchCities(stateId);
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() => isCitiesLoading = true);

    final String url = 'https://www.savieshclub.com/restapi/vendor/getCities.php?state_id=$stateId';

    try {
      final response = await http.get(Uri.parse(url), headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      });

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
      setState(() => isCitiesLoading = false);
    }
  }

  Future<void> _fetchUserByPhone(String phoneNumber) async {
    if (_isFetching) return;

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _fetchUserByPhone(phoneNumber);
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() => _isFetching = true);

    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUserByPhone.php?phone_number=$phoneNumber';
    print('📡 Request URL: $url');

    // ✅ Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFEEB89)),
        ),
      ),
    );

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

      print('📥 Response Body:\n${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['user'] != null) {
        final user = data['user'];

        // ✅ Set user details
        setState(() {
          userId = user['user_id'].toString();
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
        });

        await fetchCities(user['state_id']);

        setState(() {
          _selectedCityId = user['city_id'];
          _selectedCity = user['city'];
          print("✅ Selected City Set: $_selectedCity ($_selectedCityId)");
        });

        // ✅ Hide loader
        Navigator.of(context).pop();

        // ✅ Show custom snackbar
        _showCustomTopSnackbar(
          context,
          "User details fetched successfully. You may proceed with the update.",
        );
      } else {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No user found with this number."),
            backgroundColor:Colors.black,
          ),
        );
      }
    } catch (e) {
      print('❌ Error during fetch: $e');
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to fetch user. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isFetching = false);
    }
  }

  Future<void> updateKhatabookUser() async {
    if (!_validateInputs()) return;

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                updateKhatabookUser(); // Retry
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/khatabookUser.php');

    final Map<String, dynamic> requestPayload = {
      "user_id": userId,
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
    };

    final String body = jsonEncode(requestPayload);

    print('📤 UPDATE REQUEST BODY:\n${const JsonEncoder.withIndent('  ').convert(requestPayload)}');

    setState(() => isSubmitting = true);

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      final int statusCode = response.statusCode;
      print('📡 RESPONSE STATUS: $statusCode');
      print('📥 RAW RESPONSE BODY: ${response.body}');

      final data = jsonDecode(response.body);
      final prettyResponse = const JsonEncoder.withIndent('  ').convert(data);
      print('✅ PARSED RESPONSE BODY:\n$prettyResponse');

      if (statusCode == 200 && data['success'] == true) {
        _showDialog(
          context,
          title: 'Success',
          content: 'Party updated successfully!',
          onOkay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => SingleCusSupScreen(userId: userId.toString()),
              ),
            );
          },
        );
      }
      else {
        print('❌ Update failed. Message: ${data['message'] ?? 'No message returned'}');
      }
    } catch (e) {
      print('❌ Exception during update: $e');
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
    if (!_isGstinSectionValid()) {
      setState(() {
        _showGstinFields = true; // Ensure it's visible for errors to be seen
      });
      return false;
    }

    print('✅ All input validations passed');
    return true;
  }

  bool _isGstinSectionValid() {
    // If GSTIN section is not open, skip validation
    if (!_showGstinFields) return true;

    // GSTIN section is open, so all fields (except GSTIN) must be filled correctly
    return _address1Controller.text.trim().isNotEmpty &&
        _address2Controller.text.trim().isNotEmpty &&
        RegExp(r'^\d{6}$').hasMatch(_pincodeController.text.trim()) &&
        _selectedStateId != null &&
        _selectedCityId != null;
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
      "city_id": _selectedCityId,
      "state_id": _selectedStateId,
      "address1": _address1Controller.text,
      "address2": _address2Controller.text,
    });

    print('📤 Request Bodyttt:\n$body');

    setState(() => isSubmitting = true);

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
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
    final userId = await createKhatabookUser();

    if (userId != null && context.mounted) {
      _showDialog(
        context,
        title: 'Success',
        content: 'Party added successfully!',
        onOkay: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SingleCusSupScreen(userId: userId),
            ),
          );
        },
      );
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


  void _showCustomTopSnackbar(BuildContext context, String message) {
    _overlayEntry?.remove(); // remove previous if any

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 80,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.yellowHead.withOpacity(0.6), width: 1),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.charcoal,
                    AppColors.charcoalDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.yellowHead),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        color: AppColors.yellowHead,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);

    // Auto dismiss after 10 seconds
    Future.delayed(Duration(seconds: 10), () {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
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
          resizeToAvoidBottomInset: true,

          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0,right: 16),
              child: Form(
                key: _formKey,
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
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFFFEEB89), width: 2),
                        ),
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
                    Container(
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: UserTypeSelector(
                        selectedType: _selectedType,
                        onChanged: (value) => setState(() => _selectedType = value),
                      ),

                    ),
                    SizedBox(height: 12),
                    SizedBox(height: 12),
                    Container(
                      decoration: sharedContainerDecoration(), // Apply gradient decoration here
                      child: TextField(
                        controller: _gstinController,
                        decoration: customInputDecoration("GST NO  (Optional)"),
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
                      child: TextFormField(
                        controller: _address1Controller,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Flat / Building is required' : null,
                        decoration: InputDecoration(
                          label: RichText(
                            text: TextSpan(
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
                            borderSide: BorderSide(color: Color(0x5BD4AD55), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: Color(0x5BD4AD55), width: 1.2),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
                      isStatesLoading: isStatesLoading,
                      isCitiesLoading: isCitiesLoading,
                      onStateChanged: (int? newStateId, String? newStateName) {
                        setState(() {
                          _selectedStateId = newStateId;
                          _selectedState = newStateName;
                          if (newStateId != null) fetchCities(newStateId);
                        });
                      },
                      onCityChanged: (int? newCityId, String? newCityName) {
                        setState(() {
                          _selectedCityId = newCityId;
                          _selectedCity = newCityName;
                        });
                      },
                    ),

                    SizedBox(height: 16),
                    // CheckboxListTile(
                    //   title: Text(
                    //     "Shipping address same as billing address?",
                    //     style: TextStyle(
                    //       color: Color(0xFFFEEB89),
                    //       fontSize: 14,
                    //       fontFamily: 'Urbanist',
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ),
                    //   value: _isShippingSameAsBilling,
                    //   onChanged: (value) => setState(() => _isShippingSameAsBilling = value ?? true),
                    //   controlAffinity: ListTileControlAffinity.leading,
                    //   activeColor: Color(0xFFFEEB89), // ✅ Yellow checkbox
                    // ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(
              left: 14,
              right: 14,
              bottom: MediaQuery.of(context).viewInsets.bottom > 0
                  ? MediaQuery.of(context).viewInsets.bottom + 16
                  : 32,
            ),
            child: SubmitButtonBar(
              isSubmitting: isSubmitting,
              isUpdate: widget.userId != null,
              selectedType: _selectedType,
              onPressed: () async {
                FocusScope.of(context).unfocus(); // Hide keyboard

                final isValid = _formKey.currentState?.validate() ?? false;
                if (!isValid || !_validateInputs()) return;

                // ✅ Check Internet
                if (!await hasInternetConnection()) {
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoInternetScreen(
                          onRetry: () {
                            Navigator.pop(context); // close retry screen
                            // Retry same action
                            if (widget.userId != null) {
                              updateKhatabookUser();
                            } else {
                              _validateAndProceed();
                            }
                          },
                        ),
                      ),
                    );
                  }
                  return;
                }

                // ✅ If internet is there, proceed
                if (widget.userId != null) {
                  updateKhatabookUser();
                } else {
                  _validateAndProceed();
                }
              },
            ),

          ),
        ),
      ),
    );
  }
}
