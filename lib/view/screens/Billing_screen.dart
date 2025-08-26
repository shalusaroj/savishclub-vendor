import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/CreditDropdown.dart';
import '../../widgets/GradientBorderButton.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'helper/hasInternetConnection.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  _BillingScreenState createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  String selectedTip = 'No tip';
  List<Map<String, dynamic>> products = [];
  List<String> messages = [];
  bool isCustomerAdded = false;
  Map<String, dynamic>? customerData;
  List<Map<String, dynamic>> cartItems = [];
  List<String> globalCouponCodes = []; // Use a List<String> for multiple coupons
  double globalTipAmount = 0.00;
  bool _isLoadingBillSummary = true;
  String _billSummaryErrorMessage  = '';
  Map<String, dynamic>? _billSummaryData;
  late TextEditingController _tipAmountController;
  late TextEditingController couponCodeController;
  bool _isLoading = true;
  String _selectedPaymentMethod = "Cash";
  bool _isCouponApplied = false;
  bool isExpanded = false;
  String selectedCouponCode = '';



  @override
  void initState() {
    super.initState();

    _tipAmountController = TextEditingController(
      text: globalTipAmount.toStringAsFixed(2),
    );
    couponCodeController = TextEditingController();

    _tipAmountController.addListener(_onTipTextChanged);

    print('🚀 initState has been triggered in billing screen');
    _fetchBillSummary();
  }

  void _onTipTextChanged() {
    final input = _tipAmountController.text.trim();
    final value = double.tryParse(input);

    if (value != null && value != globalTipAmount) {
      setState(() {
        globalTipAmount = value;
        selectedTip = value.toStringAsFixed(2);
      });

      // Optionally debounce this call to avoid too many executions
      _fetchBillSummary();
    }
  }

  Future<void> _applyCouponCode() async {

    final String code = couponCodeController.text.trim();

    if (code.isNotEmpty) {
      if (!globalCouponCodes.contains(code)) {
        setState(() {
          globalCouponCodes.add(code);
        });
      } else {
        _showDialog(
          context,
          title: 'Coupon Info',
          content: "Coupon cannot be reapplied.",
        );
        return;
      }

      couponCodeController.clear();

      await _fetchBillSummary();

      if (messages.isNotEmpty) {
        final String latestMessage = messages.last;

        if (latestMessage.toLowerCase().contains("invalid") ||
            latestMessage.toLowerCase().contains("not applied")) {
          _showErrorDialog(
            context,
            title: 'Coupon Error',
            content: latestMessage,
          );
        } else {
          _showDialog(
            context,
            title: 'Coupon Applied',
            content: latestMessage,
          );
        }
      }

    } else {
      _showErrorDialog(
        context,
        title: 'Missing Coupon',
        content: 'Please enter a coupon code.',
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


  void _onTipAmountChanged() {
    double newTip = double.tryParse(_tipAmountController.text) ?? 0.00;
    if (newTip != globalTipAmount) {
      setState(() {
        globalTipAmount = newTip;
      });
      _fetchBillSummary(); // Trigger bill recalculation
    }
  }

  Future<void> _placeOrder() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _placeOrder(); // Retry with same phone
              },
            ),
          ),
        );
      }
      return;
    }


    if (_billSummaryData == null || customerData == null) {
      _showThemedDialog(
        title: "Missing Data",
        content: "Cannot place order: Bill summary or customer data missing.",
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    setState(() {
      _isLoading = true;
    });

    try {
      final String customerPhone = customerData!['phone'] as String;
      final String customerAddress = customerData!['address'] as String? ?? '';
      final String customerCity = customerData!['city'] as String? ?? '';
      final String customerState = customerData!['state'] as String? ?? '';
      final String customerCountry = customerData!['country'] as String? ?? 'India';
      final String customerPincode = customerData!['pincode'] as String? ?? '';

      final Map<String, dynamic> requestBody = {
        "phone": customerPhone,
        "vendor_id": vendorId,
        "address": customerAddress,
        "city": customerCity,
        "state": customerState,
        "country": customerCountry,
        "pincode": customerPincode,
        "people": 1,
        "d_date": DateFormat('yyyy-MM-dd').format(DateTime.now()),
        "d_time": DateFormat('HH:mm:ss').format(DateTime.now()),
        "subscription": "",
        "location": "",
        "items": _billSummaryData!['items'],
        "grand_total": _billSummaryData!['grand_total'],
        "subtotal_raw": _billSummaryData!['subtotal_raw'],
        "gst_amount": _billSummaryData!['gst_amount'],
        "delivery_fee": _billSummaryData!['delivery_fee'],
        "coupon_discount": _billSummaryData!['coupon_discount'],
        "tip_amount": _billSummaryData!['tip_amount'],
        "delivery_partner_fee": _billSummaryData!['delivery_partner_fee'],
        "coupon_codes_applied": _billSummaryData!['coupon_codes_applied'],
        "payment_method": _selectedPaymentMethod,
        "payment_mode": "Offline",
        "payment_status": "pending",
        "reference_id": null,
      };

      print('Sending order request: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/createOrder.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['status'] == 'success') {
          _clearAllBillingState();

          _showDialog(
            context,
            title: "Order Placed",
            content: "Order placed successfully! Order ID: ${responseData['order_id']}",
            onOkay: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DashBoardScreen(initialIndex: 1),
                ),
              );
            },
          );
        } else {
          await _showThemedDialog(
            title: "Order Failed",
            content: responseData['message'] ?? 'Unknown error',
          );
        }
      } else {
        await _showThemedDialog(
          title: "Server Error",
          content: "Server error during order placement: ${response.statusCode}",
        );
      }
    } catch (e) {
      print('Error placing order: $e');
      await _showThemedDialog(
        title: "Network Error",
        content: "Failed to place order: $e",
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showThemedDialog({
    required String title,
    required String content,
  }) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFFEEB89)),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFEEB89),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            content,
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              child: const Text("OK", style: TextStyle(color: Color(0xFFFEEB89))),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearAllBillingState() async {
    await _setCustomerAddedStatus(false); // Reset customer status
    await _clearCartItemsFromPrefs();      // Clear cart from prefs
  }

  Future<void> _clearCartItemsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cart_items');
    print('🛒 Cart items cleared from SharedPreferences.');
  }

  Future<void> _setCustomerAddedStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isCustomerAdded', value);
  }

  Future<Map<String, dynamic>> loadAllBillingDataFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    // --- 1. Load Customer Data ---
    bool isCustomerAdded = prefs.getBool('isCustomerAdded') ?? false;
    final String? customerJson = prefs.getString('current_customer_data');
    debugPrint("📄 Raw customerJson from SharedPreferences:$customerJson", wrapWidth: 1024);

    Map<String, dynamic>? customerData;

    if (isCustomerAdded && customerJson != null && customerJson.isNotEmpty) {
      try {
        customerData = json.decode(customerJson) as Map<String, dynamic>;
        print("📦 CustomerDATA: $customerData");
      } catch (e) {
        print('❌ Error decoding customer data from SharedPreferences: $e');
        customerData = null;
        await prefs.remove('current_customer_data');
        await prefs.remove('isCustomerAdded');
      }
    }

    // --- 2. Load Cart Items ---
    List<Map<String, dynamic>> cartItems = [];
    final String? cartJson = prefs.getString('cart_items');
    debugPrint("📄 Raw cart from SharedPreferences:$cartJson", wrapWidth: null);
    if (cartJson != null && cartJson.isNotEmpty) {
      try {
        print("🛒 Loaded cart JSON: $cartJson");
        final List<dynamic> decodedList = json.decode(cartJson);
        cartItems = decodedList.map((item) {
          double effectivePrice = (item['effectivePrice'] as num).toDouble();
          int quantity = item['quantity'] as int;

          return {
            'id': item['id'],
            'title': item['title'],
            'type': item['type'],
            'basePrice': item['basePrice'],
            'selectedAttributes': item['selectedAttributes'] ?? {},
            'effectivePrice': effectivePrice,
            'image': item['image'],
            'quantity': quantity,
            'amountController': TextEditingController(
                text: (effectivePrice * quantity).toStringAsFixed(2)),
            'nameController': TextEditingController(text: item['title'] ?? ''),
          };
        }).toList();
      } catch (e) {
        print('❌ Error decoding cart items from SharedPreferences: $e');
        await prefs.remove('cart_items');
      }
    }

    // --- 3. Build the API Request Body for Bill Summary ---
    final String? vendorIdString = prefs.getString('vendor_id');
    final int vendorId = int.tryParse(vendorIdString ?? '0') ?? 0;

    List<Map<String, dynamic>> apiItems = [];
    for (int i = 0; i < cartItems.length; i++) {
      final cartItem = cartItems[i];
      print("🧾 Raw cartItem #${i + 1}: $cartItem");

      final dynamic itemId = cartItem['id'];
      int parsedItemId = itemId is int ? itemId : int.tryParse(itemId.toString()) ?? 0;

      final dynamic itemQuantity = cartItem['quantity'];
      int parsedQuantity = itemQuantity is int ? itemQuantity : int.tryParse(itemQuantity.toString()) ?? 0;

      final dynamic selectedAttributes = cartItem['selectedAttributes'];
      List<int> attributeIds = [];

      print("🧩 [#${i + 1}] selectedAttributes: $selectedAttributes");

      if (selectedAttributes == null) {
        print("⚠️ [#${i + 1}] No selectedAttributes found for item ID $parsedItemId");
      } else if (selectedAttributes is Map<String, dynamic>) {
        if (selectedAttributes.isEmpty) {
          print("⚠️ [#${i + 1}] selectedAttributes is an empty map for item ID $parsedItemId");
        }
        selectedAttributes.forEach((key, attr) {
          if (attr is Map<String, dynamic>) {
            final dynamic attrId = attr['id'];
            if (attrId is int) {
              attributeIds.add(attrId);
            } else if (attrId is String) {
              final parsedId = int.tryParse(attrId);
              if (parsedId != null) attributeIds.add(parsedId);
            } else {
              print("❓ [#${i + 1}] Invalid attr ID format for key: $key → $attrId");
            }
          } else {
            print("❌ [#${i + 1}] Attribute for key: $key is not a valid Map → $attr");
          }
        });
      } else {
        print("⚠️ [#${i + 1}] selectedAttributes is not a Map → $selectedAttributes");
      }

      print("🔗 [#${i + 1}] API Item → ID: $parsedItemId, Quantity: $parsedQuantity, Attribute IDs: $attributeIds");

      apiItems.add({
        'type': cartItem['type'],
        'id': parsedItemId,
        'quantity': parsedQuantity,
        'attribute_ids': attributeIds,
      });
    }

    Map<String, dynamic> billSummaryRequestBody = {
      "vendor_id": vendorId,
      "items": apiItems,
      "coupon_codes": globalCouponCodes,
      "tip_amount": selectedTip,
      "user_location": customerData?['city'] ?? "Unknown",
    };

    print('✅ Built Bill Summary Request Body: ${json.encode(billSummaryRequestBody)}');

    return {
      'isCustomerAdded': isCustomerAdded,
      'customerData': customerData,
      'cartItems': cartItems,
      'billSummaryRequestBody': billSummaryRequestBody,
    };
  }



  Future<void> _fetchBillSummary() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _fetchBillSummary(); // Retry with same phone
              },
            ),
          ),
        );
      }
      return;
    }


    setState(() {
      _isLoadingBillSummary = true;
      _billSummaryErrorMessage = '';
    });

    const String apiUrl = 'https://www.savieshclub.com/restapi/vendor/billSummary.php';

    try {
      final Map<String, dynamic> loadedData = await loadAllBillingDataFromPrefs();
      final Map<String, dynamic> requestBody = loadedData['billSummaryRequestBody'] as Map<String, dynamic>;
      print("recieved from billing screen$requestBody");
      if (requestBody['items'].isEmpty) {
        setState(() {
          _billSummaryData = null;
          products = [];
          _isLoadingBillSummary = false;
          _billSummaryErrorMessage = 'No items in cart to calculate bill.';
        });

        _showErrorDialog(
          context,
          title: 'Cart Empty',
          content: _billSummaryErrorMessage,
        );
        return;
      }

      print('Sending API request with body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        print('🔵 Bill Summary API Raw Response body: ${response.body}');

        if (responseData['status'] == 'success') {
          setState(() {
            _billSummaryData = responseData['bill_summary'];
            _isLoading = false;

            if (_billSummaryData != null &&
                _billSummaryData!.containsKey('coupon_messages') &&
                _billSummaryData!['coupon_messages'] is List) {
              messages = List<String>.from(_billSummaryData!['coupon_messages']);
            }

            if (_billSummaryData != null &&
                _billSummaryData!.containsKey('items') &&
                _billSummaryData!['items'] is List) {
              products = List<Map<String, dynamic>>.from(_billSummaryData!['items']);
              print("Updated products list: $products");
            } else {
              products = [];
              print("Warning: 'items' not found or not a list in _billSummaryData, products list cleared.");
            }

            print("summary response $_billSummaryData");
          });

        } else {
          setState(() {
            _billSummaryErrorMessage = responseData['message'] ?? 'Failed to calculate bill summary.';
            products = [];
          });

          _showErrorDialog(
            context,
            title: 'Billing Error',
            content: _billSummaryErrorMessage,
          );
        }
      } else {
        setState(() {
          _billSummaryErrorMessage = 'Server error: ${response.statusCode}';
          products = [];
        });

        _showErrorDialog(
          context,
          title: 'Server Error',
          content: _billSummaryErrorMessage,
        );
      }
    } catch (e) {
      print('❌ Error fetching bill summary: $e');
      setState(() {
        _billSummaryErrorMessage = 'Network error or invalid response: $e';
        products = [];
      });

      _showErrorDialog(
        context,
        title: 'Network Error',
        content: _billSummaryErrorMessage,
      );
    } finally {
      setState(() {
        _isLoadingBillSummary = false;
      });
    }
  }

  void _showErrorDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismiss on tap outside
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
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
                    Icons.error,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.red,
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
                      backgroundColor: Colors.red,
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

  int getTotalAmount() {
    return products.fold(0, (sum, item) {
      int quantity = item["quantity"] as int;
      int unitPrice = item["unit_price"] as int;
      return sum + (quantity * unitPrice);
    });
  }

  void incrementQuantity(int index) {
    setState(() {
      products[index]["quantity"] += 1;
    });
  }

  void decrementQuantity(int index) {
    setState(() {
      if (products[index]["quantity"] > 1) {
        products[index]["quantity"] -= 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body:  _isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.yellowHead,
          ),
        )
            :
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Row(
                  children: [
                    const BackButtonWidget(),
                    const SizedBox(width: 77),
                    const Text(
                      'Bill Summary',
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
                Container(
                  width: double.infinity,
                  decoration: ShapeDecoration(
                    color: const Color(0xFF303030),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(
                        width: 0.50,
                        color: Color(0x5BD4AD55),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 15, 8, 15),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,  // Make column wrap content height
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Product added',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            GradientBorderButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DashBoardScreen(initialIndex: 3),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        const Divider(color: Color(0xFFB27B2B), thickness: 0.4),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Item name',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Quantity',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Price',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),

                        const Divider(color: Color(0xFFB27B2B), thickness: 0.4),

                        const SizedBox(height: 8),
                        // Use Expanded here so ListView takes available space and scrolls inside
                        Flexible(
                          child:// 👇 REPLACE your existing ListView.builder block with this 👇

                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(), // Prevent ListView from interfering with scroll
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: 88,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 27,
                                            height: 25,
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(4.0),
                                              child: (product["image"] == null || product["image"].toString().isEmpty)
                                                  ? Container(
                                                color: Colors.grey[400],
                                                child: const Icon(
                                                  Icons.shopping_bag,
                                                  size: 18,
                                                  color: Color(0xFFB27B2B),
                                                ),
                                              )
                                                  : FadeInImage(
                                                placeholder: const AssetImage('assets/images/placeholder.png'),
                                                image: NetworkImage(product["image"]),
                                                fit: BoxFit.cover,
                                                imageErrorBuilder: (context, error, stackTrace) {
                                                  return Container(
                                                    color: Colors.grey[400],
                                                    child: const Icon(
                                                      Icons.shopping_bag,
                                                      size: 18,
                                                      color: Color(0xFFB27B2B),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: StatefulBuilder(
                                              builder: (context, setState) {
                                                final String name = product["name"];
                                                return GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      isExpanded = !isExpanded;
                                                    });
                                                  },
                                                  child: RichText(
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: isExpanded
                                                              ? name
                                                              : (name.length > 30 ? "${name.substring(0, 30)}... " : name),
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 14,
                                                            fontFamily: 'Urbanist',
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                        if (name.length > 30)
                                                          TextSpan(
                                                            text: isExpanded ? " Read less" : " Read more",
                                                            style: const TextStyle(
                                                              color: Color(0xFFFEEB89),
                                                              fontSize: 14,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 70,
                                      child: Container(
                                        height: 30,
                                        decoration: ShapeDecoration(
                                          color: const Color(0xFF303030),
                                          shape: RoundedRectangleBorder(
                                            side: const BorderSide(
                                              width: 0.5,
                                              color: Color(0xFFB27B2B),
                                            ),
                                            borderRadius: BorderRadius.circular(17),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                                          children: [
                                            Text(
                                              '${product["quantity"]}',
                                              style: const TextStyle(color: Colors.white, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 88,
                                      child: Text(
                                        '₹${product["unit_price"] * product["quantity"]}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontFamily: 'Urbanist',
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                        ),

                        const SizedBox(height: 5),
                        const Divider(color: Color(0xFFB27B2B), thickness: 0.3),
                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '₹${getTotalAmount()}',
                              style: const TextStyle(
                                color: Color(0xFFFEEB89),
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),


                Text(
                  'Charges & fees',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'GST',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['total_gst_amount']).toString(),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery fee',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['delivery_fee']).toString(),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery partner’s fee',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['delivery_partner_fee']).toString(),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Discount ${(_billSummaryData!['subtotal_after_item_discounts']).toString()}',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['subtotal_after_item_discounts']).toString(),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                const Divider(color: Color(0xFFB27B2B),thickness: 0.4,),

                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(
                //       'Subtotal',
                //       style: TextStyle(
                //         color: const Color(0xFF999999) /* light-grey */,
                //         fontSize: 14,
                //         fontFamily: 'Urbanist',
                //         fontWeight: FontWeight.w600,
                //       ),
                //     ),
                //     Text(
                //       (((_billSummaryData!['subtotal_raw']+ _billSummaryData!['total_gst_amount'] + _billSummaryData!['delivery_fee'] +_billSummaryData!['delivery_partner_fee'])-)).toString(),
                //       textAlign: TextAlign.right,
                //       style: TextStyle(
                //         color: const Color(0xFFFEEB89) /* head */,
                //         fontSize: 16,
                //         fontFamily: 'Urbanist',
                //         fontWeight: FontWeight.w600,
                //       ),
                //     ),
                //   ],
                // ),



                const SizedBox(height: 15),

                Container(
                  // You might want to give the container some padding for the text
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  decoration: const BoxDecoration(
                    // Applying the linear gradient background
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft, // Corresponds to 0% in CSS 90deg
                      end: Alignment.centerRight,  // Corresponds to 100% in CSS 90deg
                      colors: [
                        Color(0xFFB27B2B), // #B27B2B
                        Color(0xFFFFED8A), // #FFED8A
                        Color(0xFFB37C2C), // #B37C2C
                      ],
                      stops: [0.0, 0.4606, 0.9702], // Corresponds to 0%, 46.06%, 97.02%
                    ),
                    // Optional: Add a border radius if you want rounded corners for the container
                    borderRadius: BorderRadius.all(Radius.circular(8.0)), // Example radius
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tip',
                        style: TextStyle(
                          color:  Colors.grey[700], // Original light-grey color for "Tip" label
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        // Ensure _billSummaryData and tip_amount are not null
                        (_billSummaryData!['tip_amount'] as num?)?.toStringAsFixed(2) ?? '₹0.00',
                        textAlign: TextAlign.right,
                        style:  TextStyle( // Make TextStyle const if possible
                          color:  Colors.grey[700], // Original light-grey color for "Tip" label
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),
                // Check if _billSummaryData is not null AND if coupon_codes_applied exists and is not empty
                // Assuming this code is within a Column, Row, or other widget that takes a List<Widget> for its children property.
            // Example context:
                Column(
                  children: [
                    // ... potentially other widgets above this ...

                    // THIS IS THE BLOCK YOU NEED TO CHECK AND CORRECT
                    // Ensure there are NO curly braces {} around this 'if' statement.
                    if (_billSummaryData != null &&
                        _billSummaryData!['coupon_codes_applied'] is List &&
                        (_billSummaryData!['coupon_codes_applied'] as List).isNotEmpty)
                      Container(
                        // Add some margin here if you want space above this row
                        margin: const EdgeInsets.only(top: 8.0), // Example: 8.0 pixels top margin
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFFB27B2B), // #B27B2B
                              Color(0xFFFFED8A), // #FFED8A
                              Color(0xFFB37C2C), // #B37C2C
                            ],
                            stops: [0.0, 0.4606, 0.9702],
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(8.0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Displaying applied coupon codes (label)
                             Text(
                              'Applied Coupon(s):', // Added a clearer label
                              style: TextStyle(
                                color: Colors.grey[700], // White for label on gradient
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            // Displaying applied coupon codes (values)
                            Expanded( // Use Expanded to ensure text doesn't overflow
                              child: Text(
                                (_billSummaryData!['coupon_codes_applied'] as List<dynamic>?)
                                    ?.cast<String>()
                                    .join(', ')
                                    .toUpperCase() ??
                                    'N/A', // Changed 'None' to 'N/A' if list is empty after conditional check
                                textAlign: TextAlign.right, // Align text to the right
                                style:  TextStyle(
                                  color: Colors.grey[700], // White for label on gradient
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8.0), // Space between codes and discount amount
                            // Displaying coupon discount amount
                            Text(
                              // Format as negative currency, e.g., -₹15.00
                              '-₹${(_billSummaryData!['coupon_discount'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                              textAlign: TextAlign.right,
                              style:  TextStyle(
                                color: Colors.grey[700], // White for label on gradient
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Ensure there's a comma AFTER this 'if' block if there are more widgets below it.
                    // Example:
                    const SizedBox(height: 16.0), // Spacer after the conditional coupon row

                    // ... potentially other widgets below this ...
                  ],
                ),
                const SizedBox(height: 6),

                const Divider(color: Color(0xFFB27B2B),thickness: 0.4,),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Grand total',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['grand_total']).toString(),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: const Color(0xFFFEEB89) /* head */,
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFB27B2B),thickness: 0.4,),

                const SizedBox(height: 10),

                Text(
                  'Apply Coupon',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),


                if (!_isCouponApplied)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: SizedBox(
                          height: 42,
                          child: TextField(
                            controller: couponCodeController,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Enter coupon code',
                              hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              filled: true,
                              fillColor: const Color(0xFF303030),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(width: 1, color: Color(0x5BD4AD55)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(width: 1.5, color: Color(0xFFFEEB89)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: _applyCouponCode,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Ink(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFFB27B2B),
                                  Color(0xFFFFEC8A),
                                  Color(0xFFB37C2C),
                                ],
                              ),
                              borderRadius: BorderRadius.all(Radius.circular(8)),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: const Text(
                                "Apply",
                                style: TextStyle(
                                  color: Color(0xFF545454),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                SizedBox(height: 15,),
                Text(
                  'Tip',
                  style: TextStyle(
                    color:  Colors.white /* grey */,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 10,),

                Row(
                  children: [
                    tipButton(
                      'No tip',
                      isSelected: selectedTip == '0.00', // Check against the value string
                      onTap: () {
                        setState(() {
                          selectedTip = '0.00'; // Update selectedTip to the value string
                          _tipAmountController.text = '0.00'; // Update TextField
                          globalTipAmount = 0.00; // Update global numerical value
                        });
                        _fetchBillSummary(); // Recalculate bill summary
                      },
                    ),
                    const SizedBox(width: 8),
                    tipButton(
                      '₹10',
                      isSelected: selectedTip == '10.00', // Check against the value string
                      onTap: () {
                        setState(() {
                          selectedTip = '10.00'; // Update selectedTip to the value string
                          _tipAmountController.text = '10.00'; // Update TextField
                          globalTipAmount = 10.00; // Update global numerical value
                        });
                        _fetchBillSummary(); // Recalculate bill summary
                      },
                    ),
                    const SizedBox(width: 8),
                    tipButton(
                      '₹20',
                      isSelected: selectedTip == '20.00', // Check against the value string
                      onTap: () {
                        setState(() {
                          selectedTip = '20.00'; // Update selectedTip to the value string
                          _tipAmountController.text = '20.00'; // Update TextField
                          globalTipAmount = 20.00; // Update global numerical value
                        });
                        _fetchBillSummary(); // Recalculate bill summary
                      },
                    ),
                    const SizedBox(width: 8),
                    tipButton(
                      '₹100',
                      isSelected: selectedTip == '100.00', // Check against the value string
                      onTap: () {
                        setState(() {
                          selectedTip = '100.00'; // Update selectedTip to the value string
                          _tipAmountController.text = '100.00'; // Update TextField
                          globalTipAmount = 100.00; // Update global numerical value
                        });
                        _fetchBillSummary(); // Recalculate bill summary
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Text(
                      'Other',
                      style: TextStyle(
                        color: AppColors.yellowHead,
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Flexible(
                      child: Container(
                        height: 30,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0x5BD4AD55),
                              width: 1,
                            ),
                          ),
                        ),
                        child: TextField(
                          controller: _tipAmountController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: Color(0x5BD4AD55),
                            fontSize: 14,
                          ),
                          cursorColor: const Color(0x5BD4AD55),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                          ),
                        ),

                      ),
                    ),
                  ],
                ),

                SizedBox(height: 18,),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Payment Method',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    Align( // Use Align or Center if you want to position it
                      alignment: Alignment.centerLeft,
                      child: CreditDropdown(
                        onPaymentSelected: (method) {
                          setState(() {
                            _selectedPaymentMethod = method;
                          });
                          print("Payment method selected in parent: $_selectedPaymentMethod");
                          // You can then use _selectedPaymentMethod when placing the order
                        },
                      ),
                    ),

                  ],
                ),
                SizedBox(height: 18,),

                const SizedBox(height: 20),

                Container(
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.all(16),
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(0.50, -1.64),
                      end: Alignment(0.50, 1.00),
                      colors: [
                        Color(0xFF1C1C1E),
                        Color(0xFF121212),
                      ],
                    ),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(
                        width: 0.5,
                        color: Color(0x5BD4AD55),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Builder(
                    builder: (context) {
                      final List<Map<String, dynamic>> availableCoupons =
                      List<Map<String, dynamic>>.from(
                          _billSummaryData?['available_for_future_purchase'] ?? []);

                      final Map<String, dynamic>? minimumCoupon = availableCoupons.firstWhere(
                            (c) => c['distribution_strategy'] == 'minimum_purchase_value',
                        orElse: () => {},
                      );

                      return minimumCoupon != null && minimumCoupon.isNotEmpty
                          ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    text: '${minimumCoupon['value_coupon_type'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFE6E6E6),
                                      fontFamily: 'Urbanist',
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                        ' (${minimumCoupon['code'] ?? ''})',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xFF999999),
                                          fontFamily: 'Urbanist',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFD4AD55)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {
                                  final List<Map<String, dynamic>> allCoupons = List<Map<String, dynamic>>.from(
                                    _billSummaryData?['available_for_future_purchase'] ?? [],
                                  );

                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.transparent,
                                    isScrollControlled: true,
                                    builder: (_) => DraggableScrollableSheet(
                                      expand: false,
                                      initialChildSize: 0.6,
                                      maxChildSize: 0.9,
                                      builder: (context, scrollController) {
                                        return Container(
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF1C1C1E),
                                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                          ),
                                          padding: const EdgeInsets.all(16),
                                          child: SingleChildScrollView(
                                            controller: scrollController,
                                              child: couponSelector(
                                                context: context, // 👈 required for Navigator.pop()
                                                couponsList: (_billSummaryData?['available_for_future_purchase'] as List?)
                                                    ?.whereType<Map<String, dynamic>>()
                                                    .toList() ?? [],
                                                selectedCouponCode: selectedCouponCode,
                                                onCouponSelected: (code) {
                                                  setState(() {
                                                    selectedCouponCode = code;
                                                  });
                                                },
                                              )


                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },

                                child: const Text(
                                  "Change",
                                  style: TextStyle(
                                    color: Color(0xFFD4AD55),
                                    fontFamily: 'Urbanist',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Shop Name: ${minimumCoupon['vendor_shop_name'] ?? ''}",
                            style: const TextStyle(
                              color: Color(0xFF999999),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Discount Type: ${minimumCoupon['discount_type'] == 'fixed' ? 'Fixed' : 'Percentage'}",
                            style: const TextStyle(
                              color: Color(0xFF999999),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Discount Value: "
                                "${minimumCoupon['discount_type'] == 'fixed' && minimumCoupon['discount_value'] != null ? '₹${minimumCoupon['discount_value']}' :
                            minimumCoupon['discount_type'] == 'percentage' && minimumCoupon['discount_percentage'] != null ? '${minimumCoupon['discount_percentage']}%' : 'N/A'}",
                            style: const TextStyle(
                              color: Color(0xFF999999),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                            ),
                          ),

                        ],
                      )
                          : const SizedBox.shrink();
                    },
                  ),
                ),


                SizedBox(height: 45,),








              ],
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Cancel Button
              Container(
                height: 49,
                decoration: ShapeDecoration(
                  color: const Color(0xFF303030),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 1,
                      color: Color(0xFFB27B2B),
                    ),
                    borderRadius: BorderRadius.circular(80),
                  ),
                ),
                child: TextButton(
                  onPressed: () {
                    // Handle cancel logic here
                    _clearAllBillingState();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DashBoardScreen(initialIndex: 3),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // Confirm Order Button
              Container(
                height: 49,
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
                ),
                child: TextButton(
                  onPressed: () {
                    // Handle confirm order logic here
                    _placeOrder();
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Text(
                      'Confirm Order',
                      style: TextStyle(
                        color: Color(0xFF545454),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

      ),

    );
  }

  Widget tipButton(String text, {required bool isSelected, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 75,
        height: 35,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          )
              : null,
          color: isSelected ? null : const Color(0xFF303030),
          border: Border.all(
            color: const Color(0x5BD4AD55),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.grey[700] : Colors.white,
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

Widget couponSelector({
  required BuildContext context, // 👈 added context
  required List<Map<String, dynamic>> couponsList,
  required String selectedCouponCode,
  required ValueChanged<String> onCouponSelected,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'AVAILABLE COUPONS',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 20),
      ...couponsList.map((coupon) {
        final String code = coupon['code'] ?? '';
        final String discount = coupon['discount_type'] == 'fixed' && coupon['discount_value'] != null
            ? '₹${coupon['discount_value']}'
            : coupon['discount_type'] == 'percentage' && coupon['discount_percentage'] != null
            ? '${coupon['discount_percentage']}%'
            : 'N/A';

        final String minPurchase = coupon['minimum_purchase_value'] != null
            ? '₹${coupon['minimum_purchase_value']}'
            : 'N/A';

        final String expiry = coupon['distribution_expiry_date']?.toString() ?? '';

        return GestureDetector(
          onTap: () {
            onCouponSelected(code);
            Navigator.of(context).pop(); // close popup
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: ShapeDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0.50, -1.64),
                end: Alignment(0.50, 1.00),
                colors: [
                  Color(0xFF1C1C1E),
                  Color(0xFF121212),
                ],
              ),
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 0.5,
                  color: Color(0x5BD4AD55),
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Radio<String>(
                      value: code,
                      groupValue: selectedCouponCode,
                      activeColor: Color(0xFFD4AD55),
                      onChanged: (value) {
                        if (value != null) {
                          onCouponSelected(value);
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coupon['value_coupon_type'] ?? '',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFE6E6E6),
                              fontFamily: 'Urbanist',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            code,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF999999),
                              fontFamily: 'Urbanist',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(
                  height: 24,
                  thickness: 1,
                  color: Color(0xFF2E2E2E),
                ),
                _infoRow('Applies to', coupon['vendor_shop_name'] ?? ''),
                _infoRow('Discount', discount),
                _infoRow('Min. purchase', minPurchase),
                _infoRow('Exp. date', expiry),
                _infoRow('Strategy', coupon['distribution_strategy'] ?? ''),
              ],
            ),
          ),
        );
      }).toList(),
    ],
  );
}


Widget _infoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF999999),
              fontFamily: 'Urbanist',
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFEEB89),
              fontFamily: 'Urbanist',
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    ),
  );
}
