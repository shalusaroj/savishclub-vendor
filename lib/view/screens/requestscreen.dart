import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/crossbranding_home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../widgets/InputDecoration.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';
import 'helper/hasInternetConnection.dart';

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
  final TextEditingController _customValueController = TextEditingController();
  final TextEditingController _originalPriceController = TextEditingController();
  final TextEditingController _offerPriceController = TextEditingController();
  final TextEditingController _availblecopunsController = TextEditingController();
  final TextEditingController _distributionDateController = TextEditingController();
  final TextEditingController _couponsDateController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();




  DateTime? _expiryDate;
  DateTime? _distributionExpiryDate;
  DateTime? _couponsExpiryDate;
  String? _selectedCouponType = 'Select Coupon Type';
  String? _selectedService;
  String? _selectedProduct;
  double? _discountper;
  double? _disvalue;
  String? _couponTypeError;

  String? _customValueError;
  String? _productError;
  String? _serviceError;
  String? _descriptionError;
  String? _couponCountError;
  String? _distributionExpiryDateError;
  String? _couponsExpiryDateError;
  String? _originalPriceError;
  String? _offerPriceError;


  void _onSubmit() {
    bool hasError = false;

    // Validate Coupon Type
    if (_selectedCouponType == null || _selectedCouponType == 'Select Coupon Type') {
      setState(() {
        _couponTypeError = "Please select coupon type";
      });
      hasError = true;
    } else {
      _couponTypeError = null;
    }

    // Validate Discount / Cash Value
    if ((_selectedCouponType == 'Discount Coupon' || _selectedCouponType == 'Cash Coupon')) {
      final value = double.tryParse(_customValueController.text);
      if (value == null || value <= 0) {
        setState(() {
          _customValueError = "Value must be greater than 0";
        });
        hasError = true;
      } else {
        _customValueError = null;
      }
    }

    // Validate Product Coupon
    if (_selectedCouponType == 'Product Coupon') {
      if (_selectedProduct == null) {
        setState(() {
          _productError = "Please select product";
        });
        hasError = true;
      } else {
        _productError = null;
      }

      final original = double.tryParse(_originalPriceController.text);
      final offer = double.tryParse(_offerPriceController.text);

      if (original == null || original <= 0) {
        setState(() {
          _originalPriceError = "Original price must be greater than 0";
        });
        hasError = true;
      } else {
        _originalPriceError = null;
      }

      if (offer == null || offer < 0) {
        setState(() {
          _offerPriceError = "Offer price cannot be negative";
        });
        hasError = true;
      } else {
        _offerPriceError = null;
      }
    }

    // Validate Service Coupon
    if (_selectedCouponType == 'Service Coupon') {
      if (_selectedService == null) {
        setState(() {
          _serviceError = "Please select service";
        });
        hasError = true;
      } else {
        _serviceError = null;
      }

      final original = double.tryParse(_originalPriceController.text);
      final offer = double.tryParse(_offerPriceController.text);

      if (original == null || original <= 0) {
        setState(() {
          _originalPriceError = "Original price must be greater than 0";
        });
        hasError = true;
      } else {
        _originalPriceError = null;
      }

      if (offer == null || offer < 0) {
        setState(() {
          _offerPriceError = "Offer price cannot be negative";
        });
        hasError = true;
      } else {
        _offerPriceError = null;
      }
    }

    // Validate Description
    if (_descriptionController.text.trim().isEmpty) {
      setState(() {
        _descriptionError = "Please enter description";
      });
      hasError = true;
    } else {
      _descriptionError = null;
    }

    // Validate Coupon Count
    final count = int.tryParse(_availblecopunsController.text);
    if (count == null || count <= 0) {
      setState(() {
        _couponCountError = "Count must be greater than 0";
      });
      hasError = true;
    } else {
      _couponCountError = null;
    }

    // Validate Dates
    if (_distributionExpiryDate == null) {
      setState(() {
        _distributionExpiryDateError = "Please select distribution expiry date";
      });
      hasError = true;
    } else {
      _distributionExpiryDateError = null;
    }

    if (_couponsExpiryDate == null) {
      setState(() {
        _couponsExpiryDateError = "Please select coupons expiry date";
      });
      hasError = true;
    } else {
      _couponsExpiryDateError = null;
    }

    // Final check
    if (hasError) return;

    // ✅ All validations passed
    _requestApproval();
  }


  final List<String> _couponTypes = [
    'Discount Coupon',
    'Cash Coupon',
    'Service Coupon',
    'Product Coupon'
  ];

  Future<DateTime?> _pickDate(
      BuildContext context,
      DateTime? initialDate, {
        DateTime? firstDate,
      }) async {
    DateTime safeInitialDate = initialDate ?? DateTime.now();

    if (firstDate != null && safeInitialDate.isBefore(firstDate)) {
      safeInitialDate = firstDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: safeInitialDate,
      firstDate: firstDate ?? DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.orange,
              onPrimary: Colors.black,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: Colors.black,
          ),
          child: child!,
        );
      },
    );

    return picked;
  }


  InputDecoration _dropdownDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: Colors.grey,fontSize: 14),
      filled: false, // Don't fill here; use container gradient
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD4AD55), width: 1.5),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0x5BD4AD55), width: 1),
      ),
    );
  }

  Future<void> _requestApproval({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _requestApproval(); // 🔁 Retry the request
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      _showError("Vendor ID not found. Please log in again.");
      setState(() => _isLoading = false);
      return;
    }

    final url = "https://www.savieshclub.com/restapi/vendor/createCrossBranding.php";

    double? customValue = double.tryParse(_customValueController.text);

    if (_selectedCouponType == 'Discount Coupon') {
      _discountper = customValue ?? 0.0;
      _disvalue = 0.0;
    } else {
      _disvalue = customValue ?? 0.0;
      _discountper = 0.0;
    }

    if (_originalPriceController.text.isNotEmpty && _offerPriceController.text.isNotEmpty) {
      double originalPrice = double.tryParse(_originalPriceController.text) ?? 0.0;
      double offerPrice = double.tryParse(_offerPriceController.text) ?? 0.0;
      if (originalPrice > 0 && offerPrice > 0) {
        double calculatedDiscount = ((originalPrice - offerPrice) / originalPrice) * 100;
        if (_selectedCouponType == 'Discount Coupon') {
          _discountper = calculatedDiscount;
        }
      }
    }

    final body = jsonEncode({
      "created_by": "vendor",
      "vendor_id": vendorId,
      "product_name": _selectedProduct,
      "service_name": _selectedService,
      "value_coupon_type": _selectedCouponType,
      "discount_percentage": _discountper,
      "discount_value": _disvalue,
      "description": _descriptionController.text,
      "original_price": _originalPriceController.text,
      "discounted_price": _offerPriceController.text,
      "available_coupons": _availblecopunsController.text,
      "expiry_date": _couponsExpiryDate?.toIso8601String().split('T')[0],
      "distribution_expiry_date": _distributionExpiryDate?.toIso8601String().split('T')[0],
      "admin_approval_status": "pending"
    });

    print("📤 Request Body: $body");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      print("✅ Response Status Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      final responseData = jsonDecode(response.body);

      setState(() => _isLoading = false);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        _showDialog(
          context,
          title: 'Success',
          content: 'Coupon request submitted successfully for approval!',
          onOkay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => CrossBrandingHome(initialTabIndex: 4)),
            );
          },
        );
      } else {
        _showError(responseData['message'] ?? "Something went wrong. Please try again.");
      }
    } catch (error) {
      print("❌ Request Error: $error");
      setState(() => _isLoading = false);
      _showError("An error occurred. Try again.");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.grey,
      ),
    );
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


    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    try {
      final response = await http.get(Uri.parse(apiUrl),headers: headers);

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
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',    };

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
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.black,
          resizeToAvoidBottomInset: true,
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  Row(
                    children: const [
                      BackButtonWidget(),
                      SizedBox(width: 77),
                      Text(
                        'Create Request',
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 35),

                  /// ----------  COUPON‑TYPE  ----------
                  Container(
                    decoration: sharedContainerDecoration(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownSearch<String>(
                          items: _couponTypes,
                          selectedItem: _selectedCouponType,
                          dropdownDecoratorProps: DropDownDecoratorProps(
                            dropdownSearchDecoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                              label: _label('Select Coupon Type'),
                            ),
                          ),
                          dropdownBuilder: (_, v) =>
                              Text(v ?? 'Select Coupon Type', style: const TextStyle(color: Colors.grey)),
                          popupProps: PopupProps.menu(
                            showSearchBox: true,
                            searchFieldProps: TextFieldProps(
                              style: TextStyle(color: Colors.grey), // Text color in the search box
                              decoration: InputDecoration(
                                hintText: 'Search Coupon Type',
                                hintStyle: TextStyle(color: Colors.grey),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: Colors.grey), // 🔶 Default border color
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: Colors.grey), // 🔶 Enabled border
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: AppColors.yellowHead, width: 1), // 🔶 Focused border
                                ),
                              ),
                            ),
                            menuProps: const MenuProps(backgroundColor: AppColors.charcoal),
                            itemBuilder: (context, item, isSelected) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Text(
                                  item,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              );
                            },
                            emptyBuilder: (context, searchEntry) {
                              return Center(
                                child: Text(
                                  'No data found',
                                  style: TextStyle(color: AppColors.yellowHead),
                                ),
                              );
                            },
                          ),
                          onChanged: (v) => setState(() {
                            _selectedCouponType = v;
                            _couponTypeError = null;

                            // Clear all dependent form values
                            _selectedProduct = null;
                            _selectedService = null;
                            _discountper = null;
                            _disvalue = null;
                            _descriptionController.clear();
                            _originalPriceController.clear();
                            _offerPriceController.clear();
                            _availblecopunsController.clear();
                            _couponsExpiryDate = null;
                            _distributionExpiryDate = null;
                          }),

                        ),
                        if (_couponTypeError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                            child: _errorText(_couponTypeError),
                          ),
                      ],
                    ),
                  ),


                  /// ----------  DISCOUNT / CASH VALUE  ----------
                  if (_selectedCouponType == 'Discount Coupon' || _selectedCouponType == 'Cash Coupon') ...[
                    const SizedBox(height: 16),
                    Container(
                      decoration: sharedContainerDecoration(),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _customValueController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Color(0xFF999999)),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                              label: _label(
                                _selectedCouponType == 'Discount Coupon'
                                    ? 'Enter Discount %'
                                    : 'Enter Cash Value',
                              ),
                            ),
                            onChanged: (value) {
                              final parsedValue = double.tryParse(value);

                              setState(() {
                                if (parsedValue == null || parsedValue <= 0) {
                                  _customValueError = 'Value must be greater than 0';
                                  _discountper = null;
                                  _disvalue = null;
                                  return;
                                }

                                _customValueError = null;

                                if (_selectedCouponType == 'Discount Coupon') {
                                  _discountper = parsedValue;
                                  _disvalue = 0.0;
                                } else {
                                  _disvalue = parsedValue;
                                  _discountper = 0.0;
                                }
                              });
                            },
                          ),
                          if (_customValueError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 4),
                              child: Text(
                                _customValueError!,
                                style: const TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),

                        ],
                      ),
                    ),
                  ],

                  /// ----------  PRODUCT  ----------
                  if (_selectedCouponType == 'Product Coupon') ...[
                    const SizedBox(height: 16),
                    Container(
                      decoration: sharedContainerDecoration(),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownSearch<String>(
                            items: _products.map((p) => p['product'].toString()).toList(),
                            selectedItem: _selectedProduct,
                            dropdownDecoratorProps: DropDownDecoratorProps(
                              dropdownSearchDecoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                                label: _label('Select Product'),
                              ),
                            ),
                            dropdownBuilder: (_, v) =>
                                Text(v ?? 'Select Product', style: const TextStyle(color: Colors.grey)),
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                style: TextStyle(color: Colors.grey), // Text color in the search box
                                decoration: InputDecoration(
                                  hintText: 'Search By Product Name',
                                  hintStyle: TextStyle(color: Colors.grey),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Colors.grey), // 🔶 Default border color
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Colors.grey), // 🔶 Enabled border
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: AppColors.yellowHead, width: 1), // 🔶 Focused border
                                  ),
                                ),
                              ),
                              menuProps: const MenuProps(backgroundColor: AppColors.charcoal),
                              itemBuilder: (context, item, isSelected) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(
                                    item,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                );
                              },
                              emptyBuilder: (context, searchEntry) {
                                return Center(
                                  child: Text(
                                    'No data found',
                                    style: TextStyle(color: AppColors.yellowHead),
                                  ),
                                );
                              },
                            ),
                            onChanged: (v) => setState(() => {_selectedProduct = v, _productError = null}),
                          ),
                          if (_productError != null) // 👈 error shown inside container
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 4),
                              child: Text(
                                _productError!,
                                style: const TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_selectedProduct != null) ..._buildPriceFields(),
                  ],

                  /// ----------  SERVICE  ----------
                  if (_selectedCouponType == 'Service Coupon') ...[
                    const SizedBox(height: 16),
                    Container(
                      decoration: sharedContainerDecoration(),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownSearch<String>(
                            items: _services.map((s) => s['servicename'].toString()).toList(),
                            selectedItem: _selectedService,
                            dropdownDecoratorProps: DropDownDecoratorProps(
                              dropdownSearchDecoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                                label: _label('Select Service'),
                              ),
                            ),
                            dropdownBuilder: (_, v) =>
                                Text(v ?? 'Select Service', style: const TextStyle(color: Colors.grey)),
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                style: TextStyle(color: Colors.grey), // Text color in the search box
                                decoration: InputDecoration(
                                  hintText: 'Search By Service Name',
                                  hintStyle: TextStyle(color: Colors.grey),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Colors.grey), // 🔶 Default border color
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Colors.grey), // 🔶 Enabled border
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: AppColors.yellowHead, width: 1), // 🔶 Focused border
                                  ),
                                ),
                              ),
                              menuProps: const MenuProps(backgroundColor: AppColors.charcoal),
                              itemBuilder: (context, item, isSelected) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(
                                    item,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                );
                              },
                              emptyBuilder: (context, searchEntry) {
                                return Center(
                                  child: Text(
                                    'No data found',
                                    style: TextStyle(color: AppColors.yellowHead),
                                  ),
                                );
                              },
                            ),
                            onChanged: (v) => setState(() => {_selectedService = v, _serviceError = null}),
                          ),
                          if (_serviceError != null) // 👈 Show error inside container
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 4),
                              child: Text(
                                _serviceError!,
                                style: const TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_selectedService != null) ..._buildPriceFields(),
                  ],

                  /// ----------  DESCRIPTION  ----------
                  const SizedBox(height: 16),
                  Container(
                    decoration: sharedContainerDecoration(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _descriptionController,
                          maxLines: 4,
                          style: const TextStyle(color: Color(0xFF999999)),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                            label: _label('Enter Description'),
                          ),
                        ),
                        if (_descriptionError != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 4),
                            child: Text(
                              _descriptionError!,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),


                  /// ----------  NO. OF COUPONS  ----------
                  const SizedBox(height: 16),
                  Container(
                    decoration: sharedContainerDecoration(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _availblecopunsController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Color(0xFF999999)),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                            label: _label('No. of Available Coupons'),
                          ),
                          onChanged: (value) {
                            final parsed = int.tryParse(value);
                            setState(() {
                              if (parsed == null || parsed <= 0) {
                                _couponCountError = 'Count must be greater than 0';
                              } else {
                                _couponCountError = null;
                              }
                            });
                          },
                        ),
                        if (_couponCountError != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 4),
                            child: Text(
                              _couponCountError!,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),


                  /// ----------  DATE PICKERS  ----------
                  const SizedBox(height: 16),
                  _buildDatePicker(
                    context,
                    label: _label('Distribution Expiry Date', star: true),
                    date: _distributionExpiryDate,
                    controller: _distributionDateController,
                    errorText: _distributionExpiryDateError,
                    onSelect: (d) => setState(() {
                      _distributionExpiryDate = d;
                      _distributionExpiryDateError = null;

                      // 👇 Clear Coupons Expiry Date
                      _couponsExpiryDate = null;
                      _couponsDateController.clear();
                    }),
                  ),
                  const SizedBox(height: 16),
                  _buildDatePicker(
                    context,
                    label: _label('Coupons Expiry Date', star: true),
                    date: _couponsExpiryDate,
                    controller: _couponsDateController,
                    errorText: _couponsExpiryDateError,
                    firstDate: _distributionExpiryDate != null
                        ? _distributionExpiryDate!.add(Duration(days: 1))
                        : DateTime.now(),
                    onSelect: (d) => setState(() {
                      _couponsExpiryDate = d;
                      _couponsExpiryDateError = null;
                    }),
                  ),






                  const SizedBox(height: 18),
                ],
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
            child: InkWell(
              onTap: _onSubmit,
              child: Container(
                height: 49,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
                  ),
                  borderRadius: BorderRadius.circular(80),
                ),
                child: const Text(
                  'Request Approval',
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

        /// ---------- LOADER OVERLAY ----------
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.6),
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFFFEEB89)),
            ),
          ),
      ],
    );
  }

  /// ----------  HELPERS  ----------

  /// Builds a label with a * appended
  Widget _label(String text, {bool star = true}) => RichText(
    text: TextSpan(
      text: text,
      style: const TextStyle(color: Colors.grey),
      children: star ? const [TextSpan(text: '*', style: TextStyle(color: Colors.red))] : [],
    ),
  );

  /// A tiny helper so the same error style stays everywhere
  Widget _errorText(String? err) => err == null
      ? const SizedBox.shrink()
      : Padding(
    padding: const EdgeInsets.only(top: 5, left: 12),
    child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12)),
  );

  /// Date‑picker with its own integrated error support



  List<Widget> _buildPriceFields() {
    return [
      const SizedBox(height: 16),

      // Original Price
      Container(
        decoration: sharedContainerDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _originalPriceController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.grey),
              decoration: _dropdownDecoration('Original Price'),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                setState(() {
                  if (parsed == null || parsed <= 0) {
                    _originalPriceError = 'Original price must be greater than 0';
                  } else {
                    _originalPriceError = null;
                  }
                });
              },
            ),
            if (_originalPriceError != null)
              const SizedBox(height: 4),
            if (_originalPriceError != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  _originalPriceError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
      ),

      const SizedBox(height: 16),

      // Offer Price
      Container(
        decoration: sharedContainerDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _offerPriceController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.grey),
              decoration: _dropdownDecoration('Offer Price'),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                setState(() {
                  if (parsed == null || parsed < 0) {
                    _offerPriceError = 'Offer price can’t be negative';
                  } else {
                    _offerPriceError = null;
                  }
                });
              },
            ),
            if (_offerPriceError != null)
              const SizedBox(height: 4),
            if (_offerPriceError != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  _offerPriceError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _buildDatePicker(
      BuildContext context, {
        required Widget label,
        required DateTime? date,
        required Function(DateTime) onSelect,
        required TextEditingController controller,
        String? errorText,
        DateTime? firstDate, // <-- added this
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () async {
            final pickedDate = await _pickDate(context, date, firstDate: firstDate);
            if (pickedDate != null) {
              controller.text = pickedDate.toLocal().toString().split(' ')[0];
              onSelect(pickedDate);
            }
          },
          child: AbsorbPointer(
            child: Container(
              decoration: sharedContainerDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.grey),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      label: label,
                    ),
                  ),
                  if (errorText != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 5, left: 12),
                      child: Text(
                        errorText,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }





}
