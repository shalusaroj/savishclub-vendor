import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/Billing_screen.dart';
import 'package:savishclub_vendor/view/screens/billing_Customer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/SearchFieldWidget.dart';
import '../../widgets/coloors.dart';
import '../../widgets/empty_state_widget.dart';


class BillingSoftwareScreen extends StatefulWidget {
  const BillingSoftwareScreen({Key? key}) : super(key: key);

  @override
  _BillingSoftwareScreenState createState() => _BillingSoftwareScreenState();
}

class _BillingSoftwareScreenState extends State<BillingSoftwareScreen> {
  double pricePerItem = 50.0; // Example price per item
  List<TextEditingController> quantityControllers = [];
  List<TextEditingController> itemControllers = [];
  List<TextEditingController> amountControllers = [];
  List<double> totalAmounts = [];
  List<Map<String, dynamic>> items = [];
  String activeButton = "";
  Timer? _debounce;
  int itemCount = 3; // Default number of items
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  List<Map<String, dynamic>> _filteredServices = [];
  bool _isLoading = false;
  bool _isCustomerAdded = false;

  @override
  void initState() {
    super.initState();

    print('🚀 initState has been triggered');

    print('🔁 initState: Calling fetchSearchResults with empty query');

    _loadCartItems();
    _checkCustomerStatus();
    // ✅ Call API immediately on screen open
    fetchSearchResults("%20");


    // ✅ Listen for search input changes
    searchController.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 300), () {
        print('🔁 SearchController listener triggered: ${searchController.text.trim()}');
        fetchSearchResults(searchController.text.trim());
      });
    });
  }

  Future<void> _checkCustomerStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isCustomerAdded = prefs.getBool('isCustomerAdded') ?? false;
    });
  }

  Future<void> fetchSearchResults(String query) async {
    print('📡 fetchSearchResults called with query: "$query"');

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('🟡 Retrieved Vendor ID: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      // Use the BuildContext associated with the StatefulWidget
      if (mounted) { // Check if the widget is still mounted before showing SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      return;
    }

    final url = Uri.parse(
      'https://www.savieshclub.com/restapi/home/search.php?query=$query&vendorid=$vendorId',
    );

    print('🔵 Sending GET request to: $url');

    try {
      setState(() {
        _isLoading = true;
      });

      final response = await http.get(
        url,
        // It's good practice to send 'Accept: application/json' if the API expects it.
        // 'Content-Type' is usually for POST/PUT requests with a body.
        headers: {'Cache-Control': 'no-cache'}, // Added no-cache as per previous curl
      );

      print("🟢 API Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🟢 API Response Body: ${jsonEncode(data)}');

        // Check if the widget is still mounted before calling setState
        if (mounted) {
          setState(() {
            // --- Product Mapping (with attributes) ---
            _filteredProducts = (data['data']['products'] as List?)
                ?.map((productItem) {
              // Create a map for the main product details
              Map<String, dynamic> productMap = {
                'product': productItem['product'],
                'rprice': productItem['rprice'],
                'id': productItem['id'],
                'sprice': productItem['sprice'],
                'image': productItem['product_image'] != null && productItem['product_image'].isNotEmpty
                    ? productItem['product_image']
                    : productItem['image'],
              };

              // Add attributes if they exist and are a List
              if (productItem['attributes'] != null && productItem['attributes'] is List) {
                productMap['attributes'] = (productItem['attributes'] as List)
                    .map((attr) => {
                  'id': attr['id'],
                  'product_id': attr['product_id'],
                  'attribute_key': attr['attribute_key'],
                  'attribute_value': attr['attribute_value'],
                  'rprice': attr['rprice'],
                  'dprice': attr['dprice'],
                  'additional_price': attr['additional_price'],
                  'stock': attr['stock'],
                  'sku': attr['sku'],
                  'image': attr['image'],
                  'is_default': attr['is_default'],
                })
                    .toList();
              } else {
                productMap['attributes'] = []; // Ensure it's always a list
              }

              return productMap;
            })
                .toList() ??
                [];

            // --- Service Mapping (with attributes) ---
            _filteredServices = (data['data']['services'] as List?)
                ?.map((serviceItem) {
              // Create a map for the main service details
              Map<String, dynamic> serviceMap = {
                'servicename': serviceItem['servicename'],
                'r_price': serviceItem['r_price'],
                'd_price': serviceItem['d_price'],
                'id': serviceItem['id'],
                'image': serviceItem['service_image'],
                'media': serviceItem['media'] ?? [], // Assuming media is already an array/list
              };

              // Add attributes if they exist and are a List
              if (serviceItem['attributes'] != null && serviceItem['attributes'] is List) {
                serviceMap['attributes'] = (serviceItem['attributes'] as List)
                    .map((attr) => {
                  'id': attr['id'],
                  'service_id': attr['service_id'],
                  'attribute_name': attr['attribute_name'],
                  'attribute_value': attr['attribute_value'],
                  'price': attr['price'],
                  'unit': attr['unit'],
                  'attribute_description': attr['attribute_description'],
                  'attribute_image': attr['attribute_image'],
                  'sort_order': attr['sort_order'],
                })
                    .toList();
              } else {
                serviceMap['attributes'] = []; // Ensure it's always a list
              }
              return serviceMap;
            })
                .toList() ??
                [];

            _isLoading = false;

            print("✅ Filtered Products: ${jsonEncode(_filteredProducts)}");
            print("✅ Filtered Services: ${jsonEncode(_filteredServices)}");
          });
        }
      } else {
        print('🔴 API Error: ${response.statusCode} - ${response.reasonPhrase}');
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('🔴 API Exception: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _clearCartItemsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cart_items');
    print('🛒 Cart items cleared from SharedPreferences.');
  }

  // --- Helper to set customer status in SharedPreferences ---
  Future<void> _setCustomerAddedStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isCustomerAdded', value);
    setState(() {
      _isCustomerAdded = value;
      print('Customer status set to: $_isCustomerAdded');
    });
  }

  // --- NEW: Helper to clear ALL relevant state for a new bill/cancel ---
  Future<void> _clearAllBillingState() async {
    await _setCustomerAddedStatus(false); // Reset customer status
    await _clearCartItemsFromPrefs();      // Clear cart from prefs
    setState(() {
      items.clear(); // Clear cart items from current state
      // Optionally reset other related billing state variables here if any
      print('All billing state cleared (customer status and cart).');
    });
  }

  Future<void> _saveCartItems() async {
    final prefs = await SharedPreferences.getInstance();

    // Convert items to a JSON-serializable format.
    // TextEditingController cannot be directly saved, so we exclude/re-create them.
    final List<Map<String, dynamic>> serializableItems = items.map((item) {
      return {
        'id': item['id'],
        'title': item['title'],
        'type': item['type'],
        'basePrice': item['basePrice'],
        'selectedAttribute': item['selectedAttribute'],
        'effectivePrice': item['effectivePrice'],
        'image': item['image'],
        'quantity': item['quantity'],
        // Do NOT include 'amountController' or 'nameController' directly
        // as they are not JSON-serializable.
      };
    }).toList();

    await prefs.setString('cart_items', json.encode(serializableItems));
    print('🛒 Cart items saved to SharedPreferences.');
  }

  Future<void> _loadCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cart_items');

    if (cartJson != null) {
      try {
        final List<dynamic> decodedList = json.decode(cartJson);
        setState(() {
          items = decodedList.map((item) {
            // Re-create TextEditingController when loading
            return {
              'id': item['id'],
              'title': item['title'],
              'type': item['type'],
              'basePrice': item['basePrice'],
              'selectedAttribute': item['selectedAttribute'],
              'effectivePrice': item['effectivePrice'],
              'image': item['image'],
              'quantity': item['quantity'],
              'amountController': TextEditingController(text: item['effectivePrice']?.toStringAsFixed(2) ?? ''),
              'nameController': TextEditingController(text: item['title'] ?? ''),
            };
          }).toList();
          print('🛒 Cart items loaded from SharedPreferences: ${items.length} items.');
        });
      } catch (e) {
        print('❌ Error decoding cart items from SharedPreferences: $e');
        // Optionally clear corrupted data
        await prefs.remove('cart_items');
      }
    } else {
      print('🛒 No cart items found in SharedPreferences.');
    }
  }

  // --- Function to add item to cart (re-used from previous conversation) ---
  void _addItemToCart({
    required String itemId,
    required String title,
    required String itemType,
    required double baseDiscountPrice,
    required String imageUrl,
    Map<String, dynamic>? selectedAttribute,
  }) {
    double effectivePrice = baseDiscountPrice;
    String itemDisplayTitle = title;

    if (selectedAttribute != null) {
      if (itemType == 'product') {
        // --- FIX START HERE for product dprice ---
        var dprice = selectedAttribute['dprice'];
        if (dprice is num) {
          effectivePrice = dprice.toDouble();
        } else if (dprice is String) {
          effectivePrice = double.tryParse(dprice) ?? baseDiscountPrice;
        } else {
          effectivePrice = baseDiscountPrice; // Fallback for unexpected types
        }
        // --- FIX END HERE ---

        itemDisplayTitle = '$title (${selectedAttribute['attribute_key']}: ${selectedAttribute['attribute_value']})';
      } else if (itemType == 'service') {
        // --- FIX START HERE for service price ---
        var price = selectedAttribute['price'];
        if (price is num) {
          effectivePrice = price.toDouble();
        } else if (price is String) {
          effectivePrice = double.tryParse(price) ?? baseDiscountPrice;
        } else {
          effectivePrice = baseDiscountPrice; // Fallback for unexpected types
        }
        // --- FIX END HERE ---

        itemDisplayTitle = '$title (${selectedAttribute['attribute_name']}: ${selectedAttribute['attribute_value']})';
      }
    }

    setState(() {
      items.add({
        'id': itemId,
        'title': itemDisplayTitle,
        'type': itemType,
        'basePrice': baseDiscountPrice,
        'selectedAttribute': selectedAttribute,
        'effectivePrice': effectivePrice, // This will now always be a valid double
        'image': imageUrl,
        'quantity': 1,
        'amountController': TextEditingController(text: effectivePrice.toStringAsFixed(2)),
        'nameController': TextEditingController(text: itemDisplayTitle),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$itemDisplayTitle added to cart!', style: const TextStyle(color: AppColors.yellowHead)),
          backgroundColor: Colors.black,
          duration: const Duration(seconds: 2),
        ),
      );
      print('🛒 Current Cart Items: ${items}');
    });
    _saveCartItems();
  }

  // --- Function to show attribute selection modal (re-used from previous conversation) ---
  Future<void> _showAttributeSelectionModal(Map<String, dynamic> item, String itemType) async {
    List<dynamic> attributes = item['attributes'] ?? [];
    String itemName = itemType == 'product' ? item['product'] : item['servicename'];
    String imageUrl = (itemType == 'product' ? item['image'] : (item['media'] is List && item['media'].isNotEmpty ? item['media'][0]['media_url'] : 'https://via.placeholder.com/200'));
    double baseDiscountPrice = itemType == 'product' ? (item['sprice'] as num).toDouble() : (item['d_price'] as num).toDouble();


    if (attributes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No attributes available for ${itemName}. Adding base item.', style: const TextStyle(color: AppColors.yellowHead)),
          backgroundColor: Colors.black,
          duration: const Duration(seconds: 2),
        ),
      );
      _addItemToCart(
        itemId: item['id'].toString(),
        title: itemName,
        itemType: itemType,
        baseDiscountPrice: baseDiscountPrice,
        imageUrl: imageUrl,
      );
      return;
    }

    final selectedAttribute = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: Colors.transparent, // Allows for custom shape
      isScrollControlled: true, // Allows content to take more height if needed
      builder: (BuildContext modalContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.greyDark, // Dark background for the modal
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.only(
            left: 16.0,
            right: 16.0,
            top: 16.0,
            bottom: MediaQuery.of(modalContext).viewInsets.bottom + 16.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select ${itemName} Attribute',
                    style: const TextStyle(
                      color: AppColors.yellowHead,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.yellowHead),
                    onPressed: () => Navigator.pop(modalContext),
                  ),
                ],
              ),
              const Divider(color: AppColors.yellowHead),
              const SizedBox(height: 10),
              Row(
                children: [
                  // ClipRRect(
                  //   borderRadius: BorderRadius.circular(8.0),
                  //   child: Image.network(
                  //     imageUrl,
                  //     height: 60,
                  //     width: 60,
                  //     fit: BoxFit.cover,
                  //     errorBuilder: (context, error, stackTrace) =>
                  //         Image.asset('assets/placeholder.png', height: 60, width: 60, fit: BoxFit.cover),
                  //   ),
                  // ),
                  // const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(itemName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text('Base Price: ₹${baseDiscountPrice.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LimitedBox(
                maxHeight: MediaQuery.of(modalContext).size.height * 0.4,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: attributes.length,
                  itemBuilder: (context, index) {
                    final attr = attributes[index];
                    String attrDisplayKey = itemType == 'product' ? attr['attribute_key'] : attr['attribute_name'];
                    String attrDisplayValue = attr['attribute_value'].toString();
                    // --- FIX START HERE ---
                    double attrEffectivePrice;

                    if (itemType == 'product') {
                      var dprice = attr['dprice'];
                      if (dprice is num) {
                        attrEffectivePrice = dprice.toDouble();
                      } else if (dprice is String) {
                        // Attempt to parse the string to a double, or fall back to baseDiscountPrice if parsing fails
                        attrEffectivePrice = double.tryParse(dprice) ?? baseDiscountPrice;
                      } else {
                        // Fallback for unexpected types (e.g., null, or non-numeric string)
                        attrEffectivePrice = baseDiscountPrice;
                      }
                    } else { // itemType == 'service'
                      var price = attr['price'];
                      if (price is num) {
                        attrEffectivePrice = price.toDouble();
                      } else if (price is String) {
                        // Attempt to parse the string to a double, or fall back to baseDiscountPrice if parsing fails
                        attrEffectivePrice = double.tryParse(price) ?? baseDiscountPrice;
                      } else {
                        // Fallback for unexpected types (e.g., null, or non-numeric string)
                        attrEffectivePrice = baseDiscountPrice;
                      }
                    }
                    // --- FIX END HERE ---
                    int? stock = (attr['stock'] as num?)?.toInt();
                    return Card(
                      color: Colors.black,
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: AppColors.yellowHead.withOpacity(0.5)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$attrDisplayKey: $attrDisplayValue',
                                    style: const TextStyle(
                                      color: AppColors.yellowHead,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Price: ₹${attrEffectivePrice.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                  if (stock != null && stock >= 0)
                                    Text('Stock: $stock', style: const TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.yellowHead,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              onPressed: () {
                                Navigator.pop(modalContext, attr);
                              },
                              child: const Text(
                                "Select",
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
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
        );
      },
    );

    if (selectedAttribute != null) {
      _addItemToCart(
        itemId: item['id'].toString(),
        title: itemName,
        itemType: itemType,
        baseDiscountPrice: baseDiscountPrice,
        imageUrl: imageUrl,
        selectedAttribute: selectedAttribute,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Attribute selection canceled. Item not added.', style: TextStyle(color: Colors.redAccent)),
          backgroundColor: Colors.black,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }


  @override
  void dispose() {

    _debounce?.cancel();
    searchController.dispose();

    for (var controller in quantityControllers) {
      controller.dispose();
    }
    for (var controller in itemControllers) {
      controller.dispose();
    }
    for (var controller in amountControllers) {
      controller.dispose();
    }
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> searchResults = [..._filteredProducts, ..._filteredServices];

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),

              Center(
                child: Text(
                  'Add Bill',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFEEB89),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              SearchFieldWidget(
                controller: searchController,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    fetchSearchResults(value);
                  }
                },
              ),

              const SizedBox(height: 15),
              Expanded(
                child: SingleChildScrollView( // Allows the content *below* the fixed-height grid to scroll if needed
                  child: Column(
                    children: [
                      // Fixed-height, independently scrollable Search Results Grid
                      SizedBox( // <--- Add SizedBox here
                        height: 300, // <--- Set your desired fixed height for the grid
                        child: _buildSearchResultsGrid(), // This GridView will now scroll independently within 300px
                      ),

                      // Add some spacing between the grid and the billing section
                      const SizedBox(height: 30),

                      // Conditionally show billing section if there are results
                      if (searchResults.isNotEmpty) // Assuming searchResults is accessible here
                        _buildBillingSection(),

                      // Small spacing below the billing section (optional)

                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Updated incrementQuantity function ---
  void incrementQuantity(int index) {
    setState(() {
      if (index < items.length) { // Ensure index is valid
        items[index]["quantity"]++;
        updateAmount(index);
        _saveCartItems(); // Save cart after incrementing quantity
      }
    });
  }

  // --- Updated decrementQuantity function ---
  void decrementQuantity(int index) {
    setState(() {
      if (index < items.length) { // Ensure index is valid
        if (items[index]["quantity"] > 1) { // Decrement only if quantity is greater than 1
          items[index]["quantity"]--;
          updateAmount(index);
        } else if (items[index]["quantity"] == 1) {
          // If quantity is 1, decrementing means removing the item
          items.removeAt(index);
          // No need to call updateAmount for this index as the item is gone.
          // The list length changes, so any subsequent loops or rebuilds will adjust.
        }
        _saveCartItems(); // Save cart after decrementing or removing
      }
    });
  }

  // --- Updated updateAmount function ---
  void updateAmount(int index) {
    setState(() {
      // Check if the item still exists and its quantity is valid after potential removal/decrement
      if (index < items.length && items[index]["quantity"] > 0) {
        double effectivePricePerUnit = items[index]["effectivePrice"] as double;
        int quantity = items[index]["quantity"] as int;

        double totalAmount = effectivePricePerUnit * quantity;

        // Update the amountController directly
        items[index]["amountController"].text = totalAmount.toStringAsFixed(2);
      } else if (index < items.length && items[index]["quantity"] <= 0) {
        // If quantity became 0 through some other means, remove the item
        items.removeAt(index);
        // This scenario is largely handled by decrementQuantity now, but good for robustness
      }
    });
    // Call _saveCartItems here if you want to save after every amount update,
    // even if it's just due to controller text change (e.g., from direct editing)
    // However, if updateAmount is ONLY called by increment/decrement,
    // then saving in increment/decrement is sufficient.
    // For safety and consistency, saving here is good.
    _saveCartItems(); // Save cart after updating amount
  }



  // --- The `_buildSearchResultsGrid` widget, updated to handle attributes ---
  Widget _buildSearchResultsGrid() {
    List<dynamic> searchResults = [..._filteredProducts, ..._filteredServices];

    print('🔍 Rendering grid with ${searchResults.length} items');
    return _isLoading
        ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellowHead)))
        : searchResults.isEmpty
        ? EmptyStateWidget(
      imagePath: 'assets/images/kahtaempty.png', // Ensure this path is correct
      message: 'No active product or service found.',
    )
        : GridView.builder(
      // --- START CHANGES HERE ---
      // shrinkWrap: true, // This makes the GridView take only the space it needs
      // physics: const NeverScrollableScrollPhysics(), // This disables the GridView's own scrolling
      // --- END CHANGES HERE ---
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75, // Adjust aspect ratio as needed
      ),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        var item = searchResults[index];
        bool isProduct = item.containsKey('product');
        String title = isProduct ? item['product'] : item['servicename'];
        String imageUrl = isProduct ? item['image']: item['image'];// Final fallback // Fallback for no media or empty media
        double regularPrice = isProduct ? (item['rprice'] as num).toDouble() : (item['r_price'] as num).toDouble();
        double discountPrice = isProduct ? (item['sprice'] as num).toDouble() : (item['d_price'] as num).toDouble();
        String itemId = item['id'].toString(); // Ensure ID is a String for cart comparison
        String itemType = isProduct ? 'product' : 'service';

        // Determine if item has attributes and if the attributes list is not empty
        bool hasAttributes = isProduct
            ? item['has_attributes'] == 1
            : item['hasattributes'] == 'yes';
        List<dynamic> attributes = item['attributes'] ?? [];

        print("fountAttributes:::$attributes");
        bool attributesAvailable = attributes.isNotEmpty;
        print("attributesAvailableVal::: $attributesAvailable");
        // Check if the item (or its specific attribute version) is already in the cart
        // This simple check might need refinement if you want to track specific attributes in the cart
        bool isInCart = items.any((element) =>
        element['id'] == itemId &&
            element['type'] == itemType &&
            (!attributesAvailable || (element['selectedAttribute'] != null && attributes.any((attr) => attr['id'] == element['selectedAttribute']['id']))));

        return GestureDetector(
          onTap: () {
            // Optional: Navigate to item detail screen
          },
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xFFFFFFFF), // Using secondaryBlack for consistency
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset('assets/placeholder.png', width: double.infinity, fit: BoxFit.cover), // Local asset for error
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '₹${discountPrice.toStringAsFixed(2)} ', // Format to 2 decimal places
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.greenAccent, // Good contrast
                              ),
                            ),
                            TextSpan(
                              text: '₹${regularPrice.toStringAsFixed(2)}', // Format to 2 decimal places
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // --- Add to Cart Button Logic ---
                      SizedBox(
                          width: double.infinity,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFB27B2B),
                                  Color(0xFFFFED8A),
                                  Color(0xFFB37C2C),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: () {
                                print("attributesAvailableValfinal::: $attributesAvailable");
                                print("attributesAvailableValfinal::: $attributesAvailable");
                                if (attributesAvailable) {
                                  // If attributes exist, show the selection modal
                                  _showAttributeSelectionModal(item, itemType);
                                } else {
                                  // If no attributes, add the base item directly
                                  _addItemToCart(
                                    itemId: itemId,
                                    title: title,
                                    itemType: itemType,
                                    baseDiscountPrice: discountPrice,
                                    imageUrl: imageUrl,
                                    selectedAttribute: null, // Explicitly no attribute selected
                                  );
                                }
                              },
                              child: Text(
                                attributesAvailable ? "Add" : "Add", // Still "Add" if attributes, but will open modal
                                style: const TextStyle(
                                  color: AppColors.blackSolid,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )

                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildBillingSection() {
    return Column(
      children: [
        _buildHeaderAndFooter(), // This now includes header, item rows, and buttons.
      ],
    );
  }

  Widget _buildHeaderAndFooter() {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 0.50,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 15),

          // 🧾 Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Expanded(
                    child: Text(
                      "Item Name",
                      style: TextStyle(
                        color: Color(0x5BD4AD55),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        "Quantity",
                        style: TextStyle(
                          color: Color(0x5BD4AD55),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "Amount",
                        style: TextStyle(
                          color: Color(0x5BD4AD55),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: Color(0x5BD4AD55), height: 1),

          // 🧱 Item Rows inside this container now
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
//TODO show list add in cart
             //children: List.generate(items.length, (index) => _buildItemRow(index)),
              children: List.generate(items.length, (index) => _buildItemRow(index)),
            ),
          ),

          // 🧩 Footer Buttons at the bottom
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildFooterButton("Cancel"),
                  const SizedBox(width: 10),
                  _buildFooterButton(_isCustomerAdded ? "BILL SUMMARY" : "ADD CUSTOMER"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }


  Widget _buildItemRow(int index) {
    // Ensure 'amountController' and 'nameController' are TextEditingController instances
    // This assumes they are already created and stored in _addItemToCart
    final TextEditingController nameController = items[index]["nameController"];
    final TextEditingController amountController = items[index]["amountController"];

    return Row(
      children: [
        _buildTextField(nameController, flex: 3, readOnly: true), // Name should likely be read-only
        const SizedBox(width: 6),
        _buildQuantityField(index),
        const SizedBox(width: 6),
        _buildTextField(amountController, flex: 2, readOnly: true), // Amount should be read-only as it's calculated
      ],
    );
  }

  // _buildTextField remains unchanged
  Widget _buildTextField(TextEditingController controller,
      {int flex = 1, bool readOnly = false, int? maxLines}) { // Add maxLines parameter
    return Expanded(
      flex: flex,
      child: Container(
        decoration: _inputDecorationGradient(), // Assuming this is defined elsewhere
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: TextField(
          controller: controller,
          readOnly: readOnly,
          style: const TextStyle(color: Colors.white),
          // --- CHANGES START HERE ---
          maxLines: maxLines, // Use the new maxLines parameter
          keyboardType: TextInputType.multiline, // Suggest multiline keyboard for better UX
          // --- CHANGES END HERE ---
          decoration: InputDecoration(
            labelStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          ),
        ),
      ),
    );
  }

  // _buildQuantityField remains largely unchanged, just ensuring correct access to quantity
  Widget _buildQuantityField(int index) {
    // Get the current quantity value from the item map
    final int currentQuantity = items[index]["quantity"] as int; // Cast for safety

    // Create a new TextEditingController for quantity or update existing one
    // If you need to manage this controller's lifecycle, consider passing it down or using a different state pattern
    final TextEditingController quantityController = TextEditingController(
      text: currentQuantity.toString(),
    );

    // Add a listener to update the internal quantity when the user types
    quantityController.addListener(() {
      final newQuantity = int.tryParse(quantityController.text) ?? 0;
      if (items[index]["quantity"] != newQuantity) { // Only update if value actually changed
        setState(() {
          items[index]["quantity"] = newQuantity;
          updateAmount(index);
        });
      }
    });


    return Expanded(
      flex: 2,
      child: Container(
        decoration: _inputDecorationGradient(), // Assuming this is defined elsewhere
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: TextField(
          controller: quantityController, // Use the new controller
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            border: InputBorder.none,
            suffixIcon: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    incrementQuantity(index);
                    // Manually update controller text after increment/decrement
                    quantityController.text = items[index]["quantity"].toString();
                  },
                  child: const Icon(Icons.arrow_drop_up, size: 25, color: Colors.white),
                ),
                GestureDetector(
                  onTap: () {
                    decrementQuantity(index);
                    // Manually update controller text after increment/decrement
                    quantityController.text = items[index]["quantity"].toString();
                  },
                  child: const Icon(Icons.arrow_drop_down, size: 25, color: Colors.white),
                ),
              ],
            ),
          ),
          // onChanged is handled by the listener on quantityController
          // onChanged: (value) { /* ... this will be handled by the listener */ },
        ),
      ),
    );
  }

  // Inside your _YourBillingSoftwarePageState class
  Widget _buildFooterButton(String label) {
    // Determine if it's the dynamic customer/summary button based on current state
    final String actualLabel = _isCustomerAdded && label == "ADD CUSTOMER"
        ? "BILL SUMMARY"
        : label;

    bool isCancel = actualLabel == "Cancel";
    // The gradient button should apply to "ADD CUSTOMER", "BILL SUMMARY", and "ADD SUPPLIER"
    bool isGradientButton = actualLabel == "ADD CUSTOMER" || actualLabel == "ADD SUPPLIER" || actualLabel == "BILL SUMMARY";

    return GestureDetector(
      onTap: () {
        setState(() => activeButton = actualLabel); // Use actualLabel for active state

        if (actualLabel == "ADD CUSTOMER") {
          if (items.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Please add items to generate a bill"),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.redAccent,
              ),
            );
            return; // Stop navigation if no items
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BillingCustomerScreen()),
          ).then((result) {
            // This .then() block executes when you pop back from BillingCustomerScreen
            if (result == true) { // Assuming BillingCustomerScreen sends 'true' if customer added/selected
              _setCustomerAddedStatus(true); // Update status to true
            }
          });
        } else if (actualLabel == "BILL SUMMARY") { // If button says "BILL SUMMARY"
          if (items.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("No items to summarize."),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.redAccent,
              ),
            );
            return;
          }
          // Navigate to the Bill Summary screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BillingScreen()), // Pass cart items if needed
          );
        } else if (actualLabel == "Cancel") {
          // Clear all relevant billing state
          _clearAllBillingState();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Bill cleared and customer removed."),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
          // You might want to pop the current screen or navigate to a fresh state if "Cancel" means starting over completely
          // Navigator.pop(context); // Example: Pop the current screen
        }
        // Add logic for "ADD SUPPLIER" here if needed
        // else if (actualLabel == "ADD SUPPLIER") {
        //   // Handle ADD SUPPLIER logic here
        // }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: isGradientButton
            ? BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          ),
          borderRadius: BorderRadius.circular(60),
        )
            : BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: Colors.red),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          actualLabel, // Display the actual determined label
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isCancel ? Colors.red : Colors.black,
          ),
        ),
      ),
    );
  }

  BoxDecoration _inputDecorationGradient() {
    return BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF424242), Color(0xFF303030)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Color(0xFFB27B2B), width: 0.5),
    );
  }


}