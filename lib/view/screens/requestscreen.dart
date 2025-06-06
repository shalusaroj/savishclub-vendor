import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/crossbranding_home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../widgets/InputDecoration.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/sharedContainerDecoration.dart';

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
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.orange,      // Header background color & selected date
              onPrimary: Colors.black,     // Color of text on selected date
              surface: Colors.grey[900]!,  // Background of the calendar
              onSurface: Colors.white,     // Text color on calendar
            ),
            dialogBackgroundColor: Colors.black,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        onDatePicked(picked);
      });
    }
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

  Future<void> _requestApproval() async {
    if (_selectedCouponType == null || _selectedCouponType!.isEmpty) {
      _showError("Please select a coupon type");
      return;
    }

    if (_selectedCouponType == 'Discount Coupon' || _selectedCouponType == 'Cash Coupon') {
      if (_customValueController.text.isEmpty) {
        _showError("Please enter a value for the coupon");
        return;
      }
    }

    if (_selectedCouponType == 'Service Coupon') {
      if (_selectedService == null || _selectedService!.isEmpty) {
        _showError("Please select a service");
        return;
      }
      if (_originalPriceController.text.isEmpty || _offerPriceController.text.isEmpty) {
        _showError("Please enter original and offer price");
        return;
      }
    }

    if (_selectedCouponType == 'Product Coupon') {
      if (_selectedProduct == null || _selectedProduct!.isEmpty) {
        _showError("Please select a product");
        return;
      }
      if (_originalPriceController.text.isEmpty || _offerPriceController.text.isEmpty) {
        _showError("Please enter original and offer price");
        return;
      }
    }

    if (_couponController.text.isEmpty) {
      _showError("Please enter a description");
      return;
    }

    if (_availblecopunsController.text.isEmpty) {
      _showError("Please enter number of available coupons");
      return;
    }

    if (_distributionExpiryDate == null) {
      _showError("Please select distribution expiry date");
      return;
    }

    if (_couponsExpiryDate == null) {
      _showError("Please select coupons expiry date");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      _showError("Vendor ID not found. Please log in again.");
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final url = "https://www.savieshclub.com/restapi/vendor/createCrossBranding.php";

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

    print("Request Body: $body");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      final responseData = jsonDecode(response.body);
      setState(() {
        _isLoading = false;
      });

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return Theme(
              data: Theme.of(context).copyWith(
                dialogBackgroundColor: Colors.black,
              ),
              child: AlertDialog(
                title: Text(
                  "Success",
                  style: TextStyle(color: Colors.white),
                ),
                content: Text(
                  "Coupon request submitted successfully for approval!",
                  style: TextStyle(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    child: Text(
                      "OK",
                      style: TextStyle(color: Colors.yellow),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close the dialog
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CrossBrandingHome(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );

      } else {
        _showError("Failed to send request. Try again later.");
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      _showError("An error occurred. Try again.");
      print("Request Error: $error");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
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
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 60),
              Row(
                children: [
                  BackButtonWidget(),
                  const SizedBox(width: 77),
                  const Text(
                    'Create Request',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 35),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.5, -1.64),
                    end: Alignment(0.5, 1.0),
                    colors: [
                      AppColors.charcoal,
                      AppColors.charcoalDark,
                    ],
                  ),
                  border: Border.all(color: Color(0x5BD4AD55), width: 1),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownSearch<String>(
                  items: _couponTypes,
                  selectedItem: _selectedCouponType,
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration: InputDecoration(
                      hintText: 'Select Coupon Type',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                    ),
                  ),
                  dropdownBuilder: (context, selectedItem) => Text(
                    selectedItem ?? 'Select Coupon Type',
                    style: TextStyle(color: Colors.grey),
                  ),
                  popupProps: PopupProps.menu(
                    showSearchBox: true,
                    searchFieldProps: TextFieldProps(
                      decoration: InputDecoration(
                        hintText: 'Search Here',
                        hintStyle: TextStyle(color: Colors.white70),
                        border: OutlineInputBorder(),
                      ),
                      style: TextStyle(color: Colors.white),
                    ),
                    fit: FlexFit.loose,
                    constraints: BoxConstraints(maxHeight: 300),
                    menuProps: MenuProps(
                      backgroundColor: AppColors.charcoal,
                    ),
                    itemBuilder: (context, item, isSelected) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Text(
                        item,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCouponType = newValue!;
                      _selectedService = null;
                      _selectedProduct = null;
                      _customValueController.clear();
                    });
                  },
                ),
              ),

              if (_selectedCouponType == 'Discount Coupon' || _selectedCouponType == 'Cash Coupon') ...[
                SizedBox(height: 16),
                Container(
                  decoration: sharedContainerDecoration(),
                  child: TextField(
                    controller: _customValueController,
                    style: TextStyle(color: Color(0xFF999999)),
                    keyboardType: TextInputType.number,
                    decoration: customInputDecoration(
                      _selectedCouponType == 'Discount Coupon' ? 'Enter Discount %' : 'Enter Cash Value',
                    ),
                  ),
                ),
              ],

              if (_selectedCouponType == 'Product Coupon') ...[
                SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(0.5, -1.64),
                      end: Alignment(0.5, 1.0),
                      colors: [
                        AppColors.charcoal,
                        AppColors.charcoalDark,
                      ],
                    ),
                    border: Border.all(color: Color(0x5BD4AD55), width: 1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownSearch<String>(
                    items: _products.map((product) => product['product'].toString()).toList(),
                    selectedItem: _selectedProduct,
                    dropdownDecoratorProps: DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        hintText: 'Select Product',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                      ),
                    ),
                    dropdownBuilder: (context, selectedItem) => Text(
                      selectedItem ?? 'Select Product',
                      style: TextStyle(color: Colors.grey),
                    ),
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        decoration: InputDecoration(
                          hintText: 'Search product name...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(),
                        ),
                        style: TextStyle(color: Colors.white),
                      ),
                      fit: FlexFit.loose,
                      constraints: BoxConstraints(maxHeight: 300),
                      menuProps: MenuProps(
                        backgroundColor: AppColors.charcoal,
                      ),
                      itemBuilder: (context, item, isSelected) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(
                          item,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedProduct = newValue!;
                      });
                    },
                  ),
                ),
                if (_selectedProduct != null) ..._buildPriceFields(),
              ],

              if (_selectedCouponType == 'Service Coupon') ...[
                SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(0.5, -1.64),
                      end: Alignment(0.5, 1.0),
                      colors: [
                        AppColors.charcoal,
                        AppColors.charcoalDark,
                      ],
                    ),
                    border: Border.all(color: Color(0x5BD4AD55), width: 1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownSearch<String>(
                    items: _services.map((service) => service['servicename'].toString()).toList(),
                    selectedItem: _selectedService,
                    dropdownDecoratorProps: DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        hintText: 'Select Service',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                      ),
                    ),
                    dropdownBuilder: (context, selectedItem) => Text(
                      selectedItem ?? 'Select Service',
                      style: TextStyle(color: Colors.grey),
                    ),
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        decoration: InputDecoration(
                          hintText: 'Search service name...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(),
                        ),
                        style: TextStyle(color: Colors.white),
                      ),
                      fit: FlexFit.loose,
                      constraints: BoxConstraints(maxHeight: 300),
                      menuProps: MenuProps(
                        backgroundColor: AppColors.charcoal,
                      ),
                      itemBuilder: (context, item, isSelected) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(
                          item,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedService = newValue!;
                      });
                    },
                  ),
                ),
                if (_selectedService != null) ..._buildPriceFields(),
              ],

              SizedBox(height: 16),
              Container(
                decoration: sharedContainerDecoration(),
                child: TextField(
                  controller: _couponController,
                  style: TextStyle(color: Color(0xFF999999)),
                  maxLines: 4, // Increased height
                  minLines: 3, // Base height (you can increase this too)
                  decoration: customInputDecoration("Enter Description*").copyWith(
                    contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 12), // Add padding
                  ),
                ),
              ),
              SizedBox(height: 16),
              Container(
                decoration: sharedContainerDecoration(),
                child: TextField(
                  controller: _availblecopunsController,
                  style: TextStyle(color: Color(0xFF999999)),
                  decoration: customInputDecoration('No. of Available Coupons'),
                ),
              ),
              SizedBox(height: 16),
              _buildDatePicker(
                context,
                label: 'Distribution Expiry Date',
                date: _distributionExpiryDate,
                onSelect: (date) => _distributionExpiryDate = date,
              ),
              SizedBox(height: 16),
              _buildDatePicker(
                context,
                label: 'Coupons Expiry Date',
                date: _couponsExpiryDate,
                onSelect: (date) {
                  setState(() {
                    _couponsExpiryDate = date;
                    _expiryDate = date;
                  });
                },
              ),
              SizedBox(height: 18),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Container(
        height: 112,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 18),
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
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
            ),
          ],
        ),
        child: Center(
          child: InkWell(
            onTap: () {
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
            },
            child: Container(
              width: 344,
              height: 49,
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
              alignment: Alignment.center,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                "Request Approval",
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

// Helper Widgets

  Widget _buildDropdownForm({
    required String? value,
    required String hint,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.5, -1.64),
          end: Alignment(0.5, 1.0),
          colors: [AppColors.charcoal, AppColors.charcoalDark],
        ),
        border: Border.all(color: Color(0x5BD4AD55), width: 1),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        dropdownColor: AppColors.charcoal,
        style: TextStyle(color: Colors.grey),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey),
          contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  List<Widget> _buildPriceFields() {
    return [
      SizedBox(height: 16),
      Container(
        decoration: sharedContainerDecoration(),
        child: TextField(
          controller: _originalPriceController,
          style: TextStyle(color: Colors.grey),
          decoration: _dropdownDecoration('Original Price'),
        ),
      ),
      SizedBox(height: 16),
      Container(
        decoration: sharedContainerDecoration(),
        child: TextField(
          controller: _offerPriceController,
          style: TextStyle(color: Colors.grey),
          decoration: _dropdownDecoration('Offer Price'),
        ),
      ),
    ];
  }

  Widget _buildDatePicker(BuildContext context, {
    required String label,
    required DateTime? date,
    required Function(DateTime) onSelect,
  }) {
    return GestureDetector(
      onTap: () => _pickDate(context, onSelect),
      child: AbsorbPointer(
        child: Container(
          decoration: sharedContainerDecoration(),
          child: TextField(
            decoration: customInputDecoration(
              '$label: ${date != null ? date.toLocal().toString().split(' ')[0] : "Select Date"}',
            ),
          ),
        ),
      ),
    );
  }
}
