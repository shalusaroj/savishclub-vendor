import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/CreditDropdown.dart';
import '../../widgets/GradientBorderButton.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  _BillingScreenState createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  String selectedTip = 'No tip';
  List<Map<String, dynamic>> products = [];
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

  @override
  void initState() {
    super.initState();
    _tipAmountController = TextEditingController(text: globalTipAmount.toStringAsFixed(2));
    _tipAmountController.addListener(_onTipAmountChanged);
    couponCodeController = TextEditingController();
    print('🚀 initState has been triggered in billing screen');
    _fetchBillSummary();
  }

  // New method to handle coupon application
  void _applyCouponCode() {
    final String code = couponCodeController.text.trim();

    if (code.isNotEmpty) {
      setState(() {
        // Add the coupon code to the global list
        // Consider if you want to allow duplicate codes or only unique ones
        // For now, we'll just add it. If you want unique codes:
         if (!globalCouponCodes.contains(code)) {
           globalCouponCodes.add(code);
         }
        // globalCouponCodes = [code]; // If you want to replace previous codes with the new one
        //  globalCouponCodes.add(code); // If you want to add multiple codes without replacing
      });

      // Clear the TextField after applying (optional, but common UX)
      couponCodeController.clear();

      // Trigger bill summary recalculation
      _fetchBillSummary();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon "$code" applied!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a coupon code.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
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

  // The _placeOrder function with API call and response handling
  Future<void> _placeOrder() async {
    if (_billSummaryData == null || customerData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot place order: Bill summary or customer data missing.')),
      );
      return;
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    setState(() {
      _isLoading = true; // Show loading indicator
    });

    try {
      // Extract customer data (ensure these fields are not null)
      final String customerPhone = customerData!['phone'] as String;
      final String customerAddress = customerData!['address'] as String? ?? '';
      final String customerCity = customerData!['city'] as String? ?? '';
      final String customerState = customerData!['state'] as String? ?? '';
      final String customerCountry = customerData!['country'] as String? ?? 'India'; // Default to India
      final String customerPincode = customerData!['pincode'] as String? ?? '';


      // Construct the request body as per your PHP API's expectations
      final Map<String, dynamic> requestBody = {
        "phone": customerPhone,
        "vendor_id": vendorId, // Use the defined vendor ID
        "address": customerAddress,
        "city": customerCity,
        "state": customerState,
        "country": customerCountry,
        "pincode": customerPincode,
        "people": 1, // Defaulting as per your PHP script
        "d_date": DateFormat('yyyy-MM-dd').format(DateTime.now()), // Current date
        "d_time": DateFormat('HH:mm:ss').format(DateTime.now()),   // Current time
        "subscription": "", // Example default, fetch from app state if available
        "location": "",     // Example default, fetch from app state if available
        "items": _billSummaryData!['items'], // Send the items list from bill summary
        "grand_total": _billSummaryData!['grand_total'],
        "subtotal_raw": _billSummaryData!['subtotal_raw'],
        "gst_amount": _billSummaryData!['gst_amount'],
        "delivery_fee": _billSummaryData!['delivery_fee'],
        "coupon_discount": _billSummaryData!['coupon_discount'],
        "tip_amount": _billSummaryData!['tip_amount'],
        "delivery_partner_fee": _billSummaryData!['delivery_partner_fee'],
        "coupon_codes_applied": _billSummaryData!['coupon_codes_applied'],
        // These fields should come from user selection or payment gateway
        "payment_method": _selectedPaymentMethod, // Example: Replace with actual method
        "payment_mode": "Offline",           // Example: Replace with actual mode
        "payment_status": "pending",         // Example: Initial status, updated after payment gateway success
        "reference_id": null,                // Populate with actual transaction ID from gateway
      };

      print('Sending order request: ${jsonEncode(requestBody)}'); // For debugging

      final response = await http.post(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/createOrder.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          // Order placed successfully!
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order placed successfully! Order ID: ${responseData['order_id']}'),
              backgroundColor: Colors.green,
            ),
          );
          _clearAllBillingState();

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DashBoardScreen(initialIndex: 1),
            ),
          );
          // TODO:
          // 1. Clear the cart (e.g., call a function to clear 'items' and update SharedPreferences)
          // 2. Navigate to an order confirmation screen, passing order_id, transaction_id
          // 3. Refresh the bill summary data
          // Example: Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OrderConfirmationScreen(orderId: responseData['order_id'])));
          // Or just pop the screen:
          // Navigator.pop(context);

        } else {
          // API returned an error status
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order placement failed: ${responseData['message'] ?? 'Unknown error'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        // HTTP status code is not 200 (e.g., 404, 500)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server error during order placement: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Network or other unexpected error
      print('Error placing order: $e'); // For debugging
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false; // Hide loading indicator
      });
    }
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


  Future<Map<String, dynamic>> loadAllBillingDataFromPrefs() async { // Removed couponCode parameter
    final prefs = await SharedPreferences.getInstance();

    // --- 1. Load Customer Data ---
    bool isCustomerAdded = prefs.getBool('isCustomerAdded') ?? false;

    final String? customerJson = prefs.getString('current_customer_data');

    if (isCustomerAdded && customerJson != null && customerJson.isNotEmpty) {
      try {
        customerData = json.decode(customerJson) as Map<String, dynamic>;
        print("CustomerDATA::::$customerData");
      } catch (e) {
        print('❌ Error decoding customer data from SharedPreferences: $e');
        customerData = null;
        await prefs.remove('current_customer_data');
        await prefs.remove('isCustomerAdded'); // Clear flag if data is corrupt
      }
    }

    // --- 2. Load Cart Items ---
    List<Map<String, dynamic>> cartItems = [];
    final String? cartJson = prefs.getString('cart_items');

    if (cartJson != null && cartJson.isNotEmpty) {
      try {
        final List<dynamic> decodedList = json.decode(cartJson);
        cartItems = decodedList.map((item) {
          // Re-create TextEditingController when loading, as they are not serialized
          double effectivePrice = (item['effectivePrice'] as num).toDouble();
          int quantity = item['quantity'] as int;
          return {
            'id': item['id'],
            'title': item['title'],
            'type': item['type'],
            'basePrice': item['basePrice'],
            'selectedAttribute': item['selectedAttribute'],
            'effectivePrice': effectivePrice,
            'image': item['image'],
            'quantity': quantity,
            'amountController': TextEditingController(text: (effectivePrice * quantity).toStringAsFixed(2)),
            'nameController': TextEditingController(text: item['title'] ?? ''),
          };
        }).toList();
      } catch (e) {
        print('❌ Error decoding cart items from SharedPreferences: $e');
        await prefs.remove('cart_items'); // Clear corrupted data
      }
    }

    // --- 3. Build the API Request Body for Bill Summary ---
    final String? vendorIdString = prefs.getString('vendor_id');
    final int vendorId = int.tryParse(vendorIdString ?? '0') ?? 0;

    List<Map<String, dynamic>> apiItems = cartItems.map((cartItem) {
      final dynamic itemId = cartItem['id'];
      int parsedItemId = 0;
      if (itemId is String) {
        parsedItemId = int.tryParse(itemId) ?? 0;
      } else if (itemId is int) {
        parsedItemId = itemId;
      }

      final dynamic itemQuantity = cartItem['quantity'];
      int parsedQuantity = 0;
      if (itemQuantity is String) {
        parsedQuantity = int.tryParse(itemQuantity) ?? 0;
      } else if (itemQuantity is int) {
        parsedQuantity = itemQuantity;
      }

      final dynamic selectedAttribute = cartItem['selectedAttribute'];
      int attributeId = 0;
      if (selectedAttribute != null && selectedAttribute is Map<String, dynamic>) {
        final dynamic attrId = selectedAttribute['id'];
        if (attrId is String) {
          attributeId = int.tryParse(attrId) ?? 0;
        } else if (attrId is int) {
          attributeId = attrId;
        }
      }

      return {
        'type': cartItem['type'],
        'id': parsedItemId,
        'quantity': parsedQuantity,
        'attribute_id': attributeId,
      };
    }).toList();

    Map<String, dynamic> billSummaryRequestBody = {
      "vendor_id": vendorId,
      "items": apiItems,
      "coupon_codes": globalCouponCodes,
      "tip_amount": selectedTip,
      "user_location": customerData?['city'] ?? "Unknown",
    };

    print('Loaded All Billing Data and Built Request Body:');
    print('  isCustomerAdded: $isCustomerAdded');
    print('  customerData from Bill Summary: $customerData');
    print('  Cart items : $cartItems');
    print('  Cart items count: ${cartItems.length}');
    print('  Built Bill Summary Request Body: ${json.encode(billSummaryRequestBody)}');

    return {
      'isCustomerAdded': isCustomerAdded,
      'customerData': customerData,
      'cartItems': cartItems,
      'billSummaryRequestBody': billSummaryRequestBody, // Include the request body
    };
  }

  Future<void> _fetchBillSummary() async {
    setState(() {
      _isLoadingBillSummary = true;
      _billSummaryErrorMessage = '';
    });

    const String apiUrl = 'https://www.savieshclub.com/restapi/vendor/billSummary.php'; // Your PHP endpoint

    try {
      // Call loadAllBillingDataFromPrefs to get the latest request body
      final Map<String, dynamic> loadedData = await loadAllBillingDataFromPrefs();
      final Map<String, dynamic> requestBody = loadedData['billSummaryRequestBody'] as Map<String, dynamic>;

      if (requestBody['items'].isEmpty) {
        setState(() {
          _billSummaryData = null;
          // Also clear the products list if there are no items
          products = []; // Clear the products list
          _isLoadingBillSummary = false;
          _billSummaryErrorMessage = 'No items in cart to calculate bill.';
        });
        return;
      }

      print('Sending API request with body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      print('🔵 Bill Summary API Raw Response: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        print('🔵 Bill Summary API Raw Response body: ${response.body}');
        if (responseData['status'] == 'success') {
          setState(() {
            _billSummaryData = responseData['bill_summary'];
            _isLoading = false;
            // --- NEW: Update the products list here ---
            // Ensure 'items' key exists and is a List<dynamic> before casting
            if (_billSummaryData != null && _billSummaryData!.containsKey('items') && _billSummaryData!['items'] is List) {
              products = List<Map<String, dynamic>>.from(_billSummaryData!['items']);
              print("Updated products list: $products");
            } else {
              products = []; // Clear products if 'items' is missing or not a list
              print("Warning: 'items' not found or not a list in _billSummaryData, products list cleared.");
            }
            // --- END NEW ---

            print("summry response $_billSummaryData");
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Bill summary updated!"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          setState(() {
            _billSummaryErrorMessage = responseData['message'] ?? 'Failed to calculate bill summary.';
            products = []; // Clear products on API error
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_billSummaryErrorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        setState(() {
          _billSummaryErrorMessage = 'Server error: ${response.statusCode}';
          products = []; // Clear products on server error
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server error: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('❌ Error fetching bill summary: $e');
      setState(() {
        _billSummaryErrorMessage = 'Network error or invalid response: $e';
        products = []; // Clear products on network error
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network error or invalid response: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoadingBillSummary = false;
      });
    }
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
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _isLoading // <--- Check this general loading state here
                ? const Center(child: CircularProgressIndicator()) // Show loader if still loading
                : Column(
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
                const SizedBox(height: 40),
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
                    padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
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
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Item name',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 14,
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
                                  fontSize: 14,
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
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Use Expanded here so ListView takes available space and scrolls inside
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const AlwaysScrollableScrollPhysics(),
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
                                            child: ClipRRect( // Added to apply border radius if needed
                                              borderRadius: BorderRadius.circular(4.0), // Example: slight rounded corners
                                              child: FadeInImage(
                                                placeholder: const AssetImage('assets/images/placeholder.png'), // Your local placeholder
                                                image: NetworkImage(product["image"]), // Your network URL
                                                fit: BoxFit.cover,
                                                imageErrorBuilder: (context, error, stackTrace) {
                                                  return const Icon(Icons.error);
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              product["name"],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontFamily: 'Urbanist',
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 88,
                                      child: Container(
                                        height: 25,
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
                                            // GestureDetector(
                                            //   onTap: () => decrementQuantity(index),
                                            //   child: const Icon(Icons.remove, size: 14, color: Colors.white),
                                            // ),
                                            Text(
                                              '${product["quantity"]}',
                                              style: const TextStyle(color: Colors.white, fontSize: 12),
                                            ),
                                            // GestureDetector(
                                            //   onTap: () => incrementQuantity(index),
                                            //   child: const Icon(Icons.add, size: 14, color: Colors.white),
                                            // ),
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
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'GST (${(_billSummaryData!['gst_rate'] * 100).toString()}%)',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['gst_amount']).toString(),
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

                const Divider(color: Color(0xFFB27B2B),thickness: 0.3,),
                const SizedBox(height: 10),
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      (_billSummaryData!['subtotal_raw']).toString(),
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
          
                const SizedBox(height: 6),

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
                          color: const Color(0xFFFFFFFF), // Original light-grey color for "Tip" label
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        // Ensure _billSummaryData and tip_amount are not null
                        (_billSummaryData!['tip_amount'] as num?)?.toStringAsFixed(2) ?? '₹0.00',
                        textAlign: TextAlign.right,
                        style: const TextStyle( // Make TextStyle const if possible
                          color: Colors.white, // Text color set to white for contrast on gradient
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
                            const Text(
                              'Applied Coupon(s):', // Added a clearer label
                              style: TextStyle(
                                color: Color(0xFFFFFFFF), // White for label on gradient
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
                                style: const TextStyle(
                                  color: Color(0xFFFFFFFF),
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
                              style: const TextStyle(
                                color: Colors.white,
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
                const SizedBox(height: 10),
                const Divider(color: Color(0xFFB27B2B),thickness: 0.3,),
          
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

                const SizedBox(height: 10),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: SizedBox(
                        height: 35,
                        child: TextField(
                          controller: couponCodeController, // Controller assigned
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Enter coupon code',
                            hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            filled: true,
                            fillColor: const Color(0xFF303030),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                width: 1,
                                color: Color(0x5BD4AD55),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                width: 1.5,
                                color: Color(0xFFFEEB89),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 35,
                      child: ElevatedButton(
                        onPressed: _applyCouponCode, // <--- Call the new method here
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

                SizedBox(height: 8,),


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
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Other',
                      style: TextStyle(
                        color: Color(0x5BD4AD55),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Container(
                      width: 120,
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
                        style: TextStyle(
                          color: Color(0x5BD4AD55),
                          fontSize: 14,
                        ),
                        cursorColor: Color(0x5BD4AD55),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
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
                      'Paymant method',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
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
        decoration: ShapeDecoration(
          color: isSelected ? const Color(0xFFFEEB89) : const Color(0xFF303030),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 1,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}