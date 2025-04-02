import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'cus_supp_profile _screen.dart';



class AddPartyScreen extends StatefulWidget {
  final String? initialName;
  final String? initialPhone;
  final String? userId;



  AddPartyScreen({
    this.initialName,
    this.initialPhone,
    this.userId

  });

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
  String _selectedType = "CUSTOMER"; // Default selection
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
  String partyName = "Loading...";
  String userType = "Loading...";
  String phoneNumber = "Loading...";
  String gstin = "N/A";
  String pincode = "N/A";
  String city = "N/A";
  String state = "N/A";
  String address1 = "N/A";
  String address2 = "N/A";
  int? userId; // API se aane wala user_id
  FocusNode _focusNode = FocusNode();


  Future<void> fetchKhatabookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUser.php?user_id=${widget.userId}&vendor_id=$vendorId';

    print("🔹 Request URL: $url");

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      print("✅ Response Status: ${response.statusCode}");
      print("📌 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.isNotEmpty) {
          setState(() {
            userId = data['user_id'];
            _partyNameController.text = data['name'] ?? "";
            _phoneController.text = data['phone_number'] ?? "";
            _gstinController.text = data['GSTIN'] ?? "";
            _pincodeController.text = data['pincode'] ?? "";
            _cityController.text = data['city'] ?? "";
            _stateController.text = data['state'] ?? "";
            _address1Controller.text = data['address1'] ?? "";
            _address2Controller.text = data['address2'] ?? "";
            _selectedType = data['customer_type']?.toUpperCase() ?? "CUSTOMER";
            _selectedStateId = data['state_id'];
            _selectedState = data['state'];
            _selectedCity = data['city'];
            isLoading = false;
          });

          print("✅ Stored user_id: $userId, vendor_id: $vendorId");

          if (_selectedStateId != null) {
            fetchCities(_selectedStateId!); // Fetch cities based on state
          }
        } else {
          print("❌ No user data found.");
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ Exception: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> updateKhatabookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/khatabookUser.php');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      "user_id": widget.userId,
      "vendor_id": vendorId,
      "customer_type": _selectedType.toLowerCase(),
      "name": _partyNameController.text,
      "phone_number": _phoneController.text,
      "GSTIN": _gstinController.text,
      "pincode": _pincodeController.text,
      "city": _selectedState,
      "state": _selectedCity,
      "city_id": 1,
      "state_id": 5,
      "address1": _address1Controller.text,
      "address2": _address2Controller.text,
    });

    setState(() {
      isSubmitting = true; // Show loading indicator
    });

    try {
      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("User updated successfully!"), backgroundColor: Colors.green),
          );

          // ✅ Navigate to the next screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ProfileDetailsScreen(userId: widget.userId!),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Update failed"), backgroundColor: Colors.red),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.reasonPhrase}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        isSubmitting = false; // Hide loading indicator
      });
    }
  }


  Future<String?> createKhatabookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/khatabookUser.php');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      "vendor_id": vendorId,
      "customer_type": _selectedType.toLowerCase(),
      "name": _partyNameController.text,
      "phone_number": _phoneController.text,
      "GSTIN": _gstinController.text,
      "pincode": _pincodeController.text,
      "city": _cityController.text,
      "state": _stateController.text,
      "city_id": 1,
      "state_id": 5,
      "address1": _address1Controller.text,
      "address2": _address2Controller.text,
    });

    setState(() {
      isSubmitting = true;
    });

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['user_id'].toString(); // ✅ Return user_id
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Failed to create user"), backgroundColor: Colors.red),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.reasonPhrase}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
    return null; // Return null in case of failure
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

    final String url =
        'https://www.savieshclub.com/restapi/vendor/getKhatabookUserByPhone.php?phone_number=$phoneNumber';

    print('Calling API: $url');

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        print('Response Body: ${response.body}');
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['user'] != null) {
          final user = data['user'];

          setState(() {
            // Populate the fields with the response data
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
            _selectedCity = user['city'];
          });
        } else {
          print('Error: User not found or response is invalid');
        }
      } else {
        print('Failed to load data. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() {
        _isFetching = false;
      });
    }
  }



  Widget _buildStateDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedStateId,
      decoration: InputDecoration(
        labelText: "Select State",
        border: OutlineInputBorder(
        ),
      ),
      onChanged: (int? newValue) {
        setState(() {
          _selectedStateId = newValue!;
          _selectedState = states.firstWhere((state) => state['id'] == newValue)['name'];
          fetchCities(newValue); // Fetch cities when state changes
        });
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
    final uniqueCities = cities.map((city) => city['name']).toSet().toList(); // Remove duplicates

    return DropdownButtonFormField<String>(
      value: uniqueCities.contains(_selectedCity) ? _selectedCity : (_selectedCity ?? uniqueCities.firstOrNull),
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




  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 300), () {
      FocusScope.of(context).requestFocus(_focusNode);
    });
    fetchKhatabookUser();
    fetchStates();
    _partyNameController = TextEditingController(text: widget.initialName ?? "");
    _phoneController = TextEditingController(text: widget.initialPhone ?? "");
  }

  void _validateAndProceed() async {
    if (_partyNameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Party Name and Mobile Number are required!"), backgroundColor: Colors.red),
      );
      return;
    }

    String? userId = await createKhatabookUser(); // ✅ Fetch userId here

    if (userId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SingleCusSupScreen(
            userId: userId, // ✅ Pass userId
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            userId != null ? "Update $_selectedType" : "Add Party",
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
        body: SingleChildScrollView(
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

                // "Who are they?" Selection
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Who are they?",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                    ),
                    Radio(
                      value: "CUSTOMER",
                      groupValue: _selectedType,
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value.toString();
                        });
                      },
                    ),
                    Text("Customer"),
                    Radio(
                      value: "SUPPLIER",
                      groupValue: _selectedType,
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value.toString();
                        });
                      },
                    ),
                    Text("Supplier"),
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
              backgroundColor: _selectedType == "CUSTOMER" ? Colors.black : Color(0xff084002),
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              if (userId != null) {
                updateKhatabookUser(); // 🔹 Call update API if updating
              } else {
                _validateAndProceed(); // 🔹 Call add function if adding a new user
              }
            },
            child: Text(
              userId != null ? "Update $_selectedType" : "Add $_selectedType",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ),
    );

  }
}
