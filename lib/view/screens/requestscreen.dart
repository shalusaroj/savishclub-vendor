import 'dart:convert';
import 'dart:ffi';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/crossbranding_home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class CreateRequestScreen extends StatefulWidget {
  @override
  _CreateRequestScreenState createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  bool _isLoading = true;
  List<dynamic> _products = [];
  List<dynamic> _services = [];

  final TextEditingController _couponController = TextEditingController();
  final TextEditingController _maxDiscountController = TextEditingController();
  final TextEditingController _minOrderController = TextEditingController();
  final TextEditingController _customValueController = TextEditingController();
  final TextEditingController _originalPriceController = TextEditingController();
  final TextEditingController _offerPriceController = TextEditingController();
  final TextEditingController _availblecopunsController = TextEditingController();


  DateTime? _expiryDate;
  DateTime? _distributionExpiryDate;
  DateTime? _couponsExpiryDate;
  String _selectedCouponType = 'Discount Coupon';
  String? _selectedService;
  String? _selectedProduct;
  double? _discountper;
  double? _disvalue;



  final List<String> _couponTypes = [
    'Discount Coupon',
    'Cash Coupon',
    'Service Coupon',
    'Product Coupon'
  ];

  Future<void> _pickDate(BuildContext context, Function(DateTime) onDatePicked) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        onDatePicked(picked);
      });
    }
  }

  InputDecoration _customInputDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
    );
  }

  void _sendRequest() {
    print("Coupon Type: $_selectedCouponType");
    print("Coupon Code: ${_couponController.text}");
    print("Max Discount: ${_maxDiscountController.text}");
    print("Min Order Value: ${_minOrderController.text}");
    print("Custom Value: ${_customValueController.text}");
    print("Selected Service: $_selectedService");
    print("Selected Product: $_selectedProduct");
    print("Original Price: ${_originalPriceController.text}");
    print("Offer Price: ${_offerPriceController.text}");
    print("Expiry Date: ${_expiryDate?.toLocal().toString().split(' ')[0]}");
  }

  Future<void> _requestApproval() async {
    setState(() {
      _isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final url = "https://www.savieshclub.com/restapi/vendor/createCrossBranding.php";

    final body = jsonEncode({
      "created_by": "vendor",
      "vendor_id": vendorId,
      "product_name": _selectedProduct,
      "service_name": _selectedService,
      "value_coupon_type": _selectedCouponType,
      "discount_percentage": _discountper,
      "discount_value": _disvalue,
      "available_coupons": _availblecopunsController.text,
      "expiry_date": _expiryDate?.toIso8601String().split('T')[0],
      "distribution_expiry_date": _distributionExpiryDate?.toIso8601String().split('T')[0],
      "admin_approval_status": "pending"
    });

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      final responseData = jsonDecode(response.body);
      setState(() {
        _isLoading = false;
      });

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        String couponCode = responseData['coupon_code'];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CrossBrandingHome(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send request. Try again later.')),
        );
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred. Try again.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProducts();
    getVendorServices();
  }

  Future<void> fetchProducts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    String apiUrl =
        "https://www.savieshclub.com/restapi/vendor/getAllProducts.php?vendorid=$vendorId";

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final productsData = data['products'] ?? [];

        setState(() {
          _products = productsData.map((productItem) {
            return {
              'id': productItem['product']['id'],
              'product': productItem['product']['product'],
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        print("Failed to load products: ${response.statusCode}");
        setState(() {
          _isLoading = false;
        });
      }
    } catch (error) {
      print("Error fetching products: $error");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> getVendorServices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final String url =
        "https://www.savieshclub.com/restapi/vendor/getVendorServices.php?vendorid=$vendorId";
    final Map<String, String> headers = {"Content-Type": "application/json"};

    try {
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _services = data['services'] ?? [];
        });
      } else {
        print("Failed to fetch services. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching services: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 22, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          "Create Request",
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12,),
              DropdownButtonFormField<String>(
                value: _selectedCouponType,
                items: _couponTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCouponType = newValue!;
                    _selectedService = null;
                    _selectedProduct = null;
                    _customValueController.clear();
                  });
                },
                decoration: _customInputDecoration('Select Coupon Type'),
              ),



              if (_selectedCouponType == 'Discount Coupon' || _selectedCouponType == 'Cash Coupon') ...[
                SizedBox(height: 16),
                TextField(
                  controller: _customValueController,
                  keyboardType: TextInputType.number,
                  decoration: _customInputDecoration(
                    _selectedCouponType == 'Discount Coupon' ? 'Enter Discount %' : 'Enter Cash Value',
                  ),
                ),
              ],

              if (_selectedCouponType == 'Service Coupon') ...[
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedService,
                  items: _services.map((service) {
                    return DropdownMenuItem<String>(
                      value: service['servicename'].toString(),
                      child: Text(service['servicename']),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedService = newValue!;
                    });
                  },
                  decoration: _customInputDecoration('Select Service'),
                ),

                if (_selectedService != null) ...[
                  SizedBox(height: 16),
                  TextField(controller: _originalPriceController, decoration: _customInputDecoration('Original Price')),
                  SizedBox(height: 16),
                  TextField(controller: _offerPriceController, decoration: _customInputDecoration('Offer Price')),
                ],
              ],

              if (_selectedCouponType == 'Product Coupon') ...[
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedProduct,
                  items: _products.map((product) {
                    return DropdownMenuItem<String>(
                      value: product['product'].toString(),
                      child: Text(product['product']),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedProduct = newValue!;
                    });
                  },
                  decoration: _customInputDecoration('Select Product'),
                ),
                if (_selectedProduct != null) ...[
                  SizedBox(height: 16),
                  TextField(controller: _originalPriceController, decoration: _customInputDecoration('Original Price')),
                  SizedBox(height: 16),
                  TextField(controller: _offerPriceController, decoration: _customInputDecoration('Offer Price')),
                ],

              ],

              SizedBox(height: 16),


              TextField(
                controller: _couponController,
                decoration: _customInputDecoration('Enter Description'),
              ),


              SizedBox(height: 16),


              TextField(
                controller: _availblecopunsController,
                decoration: _customInputDecoration('No. of Available Coupons'),
              ),

              SizedBox(height: 16),
              GestureDetector(
                onTap: () => _pickDate(context, (date) => _distributionExpiryDate = date),
                child: AbsorbPointer(
                  child: TextField(
                    decoration: _customInputDecoration(
                      'Distribution Expiry Date: ${_distributionExpiryDate != null ? _distributionExpiryDate!.toLocal().toString().split(' ')[0] : "Select Date"}',
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16),
              GestureDetector(
                onTap: () => _pickDate(context, (date) {
                  setState(() {
                    _couponsExpiryDate = date;
                    _expiryDate = date; // Assigning _couponsExpiryDate to _expiryDate
                  });
                }),
                child: AbsorbPointer(
                  child: TextField(
                    decoration: _customInputDecoration(
                      'Coupons Expiry Date: ${_couponsExpiryDate != null ? _couponsExpiryDate!.toLocal().toString().split(' ')[0] : "Select Date"}',
                    ),
                  ),
                ),
              ),

              SizedBox(height: 18),


            ],
          ),
        ),
      ),

      bottomNavigationBar: Padding(
        padding:  EdgeInsets.all(10.0),
        child: ElevatedButton(
          onPressed: () {
            _disvalue = double.tryParse(_customValueController.text);
            if (_originalPriceController.text.isNotEmpty && _offerPriceController.text.isNotEmpty) {
              double originalPrice = double.tryParse(_originalPriceController.text) ?? 0.0;
              double offerPrice = double.tryParse(_offerPriceController.text) ?? 0.0;

              if (originalPrice > 0 && offerPrice > 0) {
                _discountper = ((originalPrice - offerPrice) / originalPrice) * 100;
              }
            } else {
              _discountper = double.tryParse(_maxDiscountController.text) ?? 0.0;
            }
             _requestApproval();
             Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CreateRequestScreen()), // Change NextScreen to your actual screen
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            padding: EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          child:
          _isLoading
              ? CircularProgressIndicator(color: Colors.white)
              : Text(
            "Request Approval",
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),


        ),
      ),





    );
  }
}
