import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/Billing_screen.dart';
import 'package:savishclub_vendor/view/screens/billing_Customer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/SearchFieldWidget.dart';
import '../../widgets/coloors.dart';
import '../../widgets/empty_state_widget.dart';
import 'package:collection/collection.dart';

import 'helper/hasInternetConnection.dart'; // Make sure you have 'collection: ^1.18.0' in your pubspec.yaml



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
  int itemCount = 3;
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  List<Map<String, dynamic>> _filteredServices = [];
  bool _isLoading = false;
  bool _isCustomerAdded = false;
  bool _isButtonDisabled = false; // Add this in your state class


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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);  // Close NoInternetScreen
                fetchSearchResults(query); // Retry
              },
            ),
          ),
        );
      }
      return;
    }


    print('📡 fetchSearchResults called with query: "$query"');

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('🟡 Retrieved Vendor ID: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      if (mounted) {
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
        headers: {'Cache-Control': 'no-cache'},
      );

      print("🟢 API Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🟢 API Response Body: ${jsonEncode(data)}');

        if (mounted) {
          setState(() {
            // --- Product Mapping (with updated attributes) ---
            _filteredProducts = (data['data']['products'] as List?)
                ?.map((productItem) {
              Map<String, dynamic> productMap = {
                'product': productItem['product'],
                'rprice': productItem['rprice'],
                'id': productItem['id'],
                'sprice': productItem['sprice'],
                'image': productItem['product_image'] != null && productItem['product_image'].isNotEmpty
                    ? productItem['product_image']
                    : productItem['image'],
                'stock': productItem['stock'],
              };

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
                  'quantity': attr['quantity'], // ✅ added
                  'unit': attr['unit'],         // ✅ added
                  'sku': attr['sku'],
                  'image': attr['image'],
                  'is_default': attr['is_default'],
                })
                    .toList();
              } else {
                productMap['attributes'] = [];
              }

              return productMap;
            }).toList() ?? [];

            // --- Service Mapping (with updated attributes) ---
            _filteredServices = (data['data']['services'] as List?)
                ?.map((serviceItem) {
              Map<String, dynamic> serviceMap = {
                'servicename': serviceItem['servicename'],
                'r_price': serviceItem['r_price'],
                'd_price': serviceItem['d_price'],
                'id': serviceItem['id'],
                'image': serviceItem['service_image'],
                'media': serviceItem['media'] ?? [],
                'quantity': serviceItem['quantity'],
              };

              if (serviceItem['attributes'] != null && serviceItem['attributes'] is List) {
                serviceMap['attributes'] = (serviceItem['attributes'] as List)
                    .map((attr) => {
                  'id': attr['id'],
                  'service_id': attr['service_id'],
                  'attribute_name': attr['attribute_name'],
                  'attribute_value': attr['attribute_value'],
                  'price': attr['price'],
                  'unit': attr['unit'],
                  'quantity': attr['quantity'], // ✅ added
                  'stock': attr['stock'],       // ✅ added
                  'attribute_description': attr['attribute_description'],
                  'attribute_image': attr['attribute_image'],
                  'sort_order': attr['sort_order'],
                })
                    .toList();
              } else {
                serviceMap['attributes'] = [];
              }

              return serviceMap;
            }).toList() ?? [];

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

  Future<void> _setCustomerAddedStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isCustomerAdded', value);
    setState(() {
      _isCustomerAdded = value;
      print('Customer status set to: $_isCustomerAdded');
    });
  }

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
    print('saveItemtoCartTriggered');

    try {
      final List<Map<String, dynamic>> serializableItems = items.map((item) {
        final selectedAttr = item['selectedAttributes'] ?? <String, dynamic>{}; // ✅ Prevent null
        print("🔍 Saving item: ID=${item['id']}, Title=${item['title']}");
        print("   ➤ selectedAttributes: $selectedAttr");

        return {
          'id': item['id'],
          'title': item['title'],
          'type': item['type'],
          'basePrice': item['basePrice'],
          'selectedAttributes': selectedAttr, // ✅ Always present
          'effectivePrice': item['effectivePrice'],
          'image': item['image'],
          'quantity': item['quantity'],
        };
      }).toList();

      final String jsonString = json.encode(serializableItems);
      await prefs.setString('cart_items', jsonString);
      print('✅ 🛒 Cart items saved to SharedPreferences.\n$jsonString');
    } catch (e, stack) {
      print('❌ Failed to save cart items: $e');
      print('📄 Stack trace: $stack');
    }
  }

  Future<void> _loadCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cart_items');

    if (cartJson != null) {
      try {
        final List<dynamic> decodedList = json.decode(cartJson);
        setState(() {
          items = decodedList.map((item) {
            final selectedAttr = item['selectedAttributes']; // ✅ Corrected here
            print("📥 Loading item ID=${item['id']}, selectedAttributes=$selectedAttr");

            return {
              'id': item['id'],
              'title': item['title'],
              'type': item['type'],
              'basePrice': item['basePrice'],
              'selectedAttributes': selectedAttr, // ✅ Fixed here too
              'effectivePrice': item['effectivePrice'],
              'image': item['image'],
              'quantity': item['quantity'],
              'amountController': TextEditingController(
                text: (item['effectivePrice'] * item['quantity']).toStringAsFixed(2),
              ),
              'nameController': TextEditingController(text: item['title'] ?? ''),
              'quantityController': TextEditingController(text: item['quantity'].toString()),
            };
          }).toList();
          print('🛒 Cart items loaded from SharedPreferences: ${items.length} items.');
        });
      } catch (e) {
        print('❌ Error decoding cart items from SharedPreferences: $e');
        await prefs.remove('cart_items');
      }
    } else {
      print('🛒 No cart items found in SharedPreferences.');
    }
  }

  void _addItemToCart({
    required String itemId,
    required String title,
    required String itemType,
    required double baseDiscountPrice,
    required String imageUrl,
    Map<String, dynamic>? selectedAttributes,
  }) {
    double effectivePrice = baseDiscountPrice;
    String itemDisplayTitle = title;
    print('addItemtoCartTriggered');

    // Deep copy of selectedAttributes (optional but safer)
    Map<String, dynamic> attributesCopy = selectedAttributes != null
        ? json.decode(json.encode(selectedAttributes))
        : {};

    // Calculate effective price and build display title
    if (attributesCopy.isNotEmpty) {
      List<String> attributeDetails = [];

      attributesCopy.forEach((attrKey, attrData) {
        String attrValue = attrData['attribute_value']?.toString() ?? 'N/A';
        attributeDetails.add('$attrKey: $attrValue');

        double attrExtraPrice = 0.0;
        if (itemType == 'product') {
          var dprice = attrData['dprice'];
          attrExtraPrice = (dprice is num)
              ? dprice.toDouble()
              : double.tryParse(dprice.toString()) ?? 0.0;
        } else if (itemType == 'service') {
          var price = attrData['price'];
          attrExtraPrice = (price is num)
              ? price.toDouble()
              : double.tryParse(price.toString()) ?? 0.0;
        }

        effectivePrice += attrExtraPrice;
      });

      itemDisplayTitle = '$title (${attributeDetails.join(', ')})';
    }

    setState(() {
      int existingIndex = items.indexWhere((item) {
        bool idMatches = item['id'] == itemId;
        bool attributesMatch = const DeepCollectionEquality().equals(
          item['selectedAttributes'],
          attributesCopy,
        );
        return idMatches && attributesMatch;
      });

      if (existingIndex != -1) {
        // ✅ Item exists: increase quantity
        items[existingIndex]['quantity'] += 1;

        double newTotal = items[existingIndex]['quantity'] *
            items[existingIndex]['effectivePrice'];

        items[existingIndex]['amountController'].text =
            newTotal.toStringAsFixed(2);

        final controller = items[existingIndex]['quantityController'] as TextEditingController?;
        if (controller != null) {
          controller.text = items[existingIndex]['quantity'].toString();
        }
      } else {
        // ➕ Add new item
        final quantityController = TextEditingController(text: '1');
        final amountController = TextEditingController(text: effectivePrice.toStringAsFixed(2));
        final nameController = TextEditingController(text: itemDisplayTitle);

        if (attributesCopy.isEmpty) {
          print('🧪 Empty selectedAttributes for item → ID: $itemId, Title: $title');
        } else {
          print('📌 Adding item with attributes → $attributesCopy');
        }

        quantityController.addListener(() {
          final currentItemIndex = items.indexWhere((item) {
            bool idMatches = item['id'] == itemId;
            bool attributesMatch = DeepCollectionEquality().equals(
              item['selectedAttributes'],
              attributesCopy,
            );
            return idMatches && attributesMatch;
          });

          if (currentItemIndex != -1) {
            final newQty = int.tryParse(quantityController.text) ?? 1;
            if (newQty != items[currentItemIndex]['quantity']) {
              items[currentItemIndex]['quantity'] = newQty;
              final updatedTotal = newQty * items[currentItemIndex]['effectivePrice'];
              items[currentItemIndex]['amountController'].text = updatedTotal.toStringAsFixed(2);
            }
          }
        });

        items.add({
          'id': itemId,
          'title': itemDisplayTitle,
          'type': itemType,
          'basePrice': baseDiscountPrice,
          'selectedAttributes': attributesCopy, // ✅ Always added (deep copy)
          'effectivePrice': effectivePrice,
          'image': imageUrl,
          'quantity': 1,
          'amountController': amountController,
          'nameController': nameController,
          'quantityController': quantityController,
        });
      }

      print('🛒 Current Cart Items: $items');
    });

    _showDialog(
      context,
      title: 'Added to Cart!',
      content: '$itemDisplayTitle has been successfully added.',
      onOkay: () {
        // Optional
      },
    );

    _saveCartItems(); // Persist cart to storage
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

  int parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  Future<void> _showAttributeSelectionModal(Map<String, dynamic> item, String itemType) async {
    List<dynamic> attributes = item['attributes'] ?? [];
    String itemName = itemType == 'product' ? item['product'] : item['servicename'];
    String imageUrl = (itemType == 'product'
        ? item['image']
        : (item['media'] is List && item['media'].isNotEmpty
        ? item['media'][0]['media_url']
        : 'https://via.placeholder.com/200'));
    double baseDiscountPrice = itemType == 'product'
        ? (item['sprice'] as num).toDouble()
        : (item['d_price'] as num).toDouble();

    if (attributes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No attributes available for $itemName. Adding base item.',
              style: const TextStyle(color: AppColors.yellowHead)),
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

    final selectedAttributes = <String, Map<String, dynamic>>{};
    final attributeGroups = <String, List<Map<String, dynamic>>>{};

    for (var attr in attributes) {
      String key = itemType == 'product' ? attr['attribute_key'] : attr['attribute_name'];
      if (!attributeGroups.containsKey(key)) {
        attributeGroups[key] = [];
      }
      attributeGroups[key]!.add(attr);

      // Set default if is_default == 1
      if ((attr['is_default'] == 1 || attr['is_default'] == '1') &&
          !selectedAttributes.containsKey(key)) {
        selectedAttributes[key] = attr;
      }
    }

    // Ensure all attribute groups have a default selected if not already.
    // This is important for cases where 'is_default' isn't set for all groups.
    attributeGroups.forEach((groupKey, attrs) {
      if (!selectedAttributes.containsKey(groupKey) && attrs.isNotEmpty) {
        selectedAttributes[groupKey] = attrs.first; // Or implement logic to pick a sensible default
      }
    });


    String? errorText;

    // The showModalBottomSheet call returns a Future that completes when the modal is dismissed.
    // The 'result' will be the value passed to Navigator.pop().
    final result = await showModalBottomSheet( // Await the result of the modal
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext modalContext) { // Capture modalContext here
        return StatefulBuilder(
          builder: (context, setModalState) { // This 'context' is for the StatefulBuilder
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.greyDark,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Select $itemName Attribute',
                          style: const TextStyle(
                            color: AppColors.yellowHead,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.yellowHead),
                        onPressed: () => Navigator.pop(modalContext), // Use modalContext here
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.yellowHead),
                  const SizedBox(height: 10),
                  Text(itemName,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('Base Price: ₹${baseDiscountPrice.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 20),

                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(modalContext).size.height * 0.5,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: attributeGroups.entries.map((entry) {
                          String attrKey = entry.key;
                          List<Map<String, dynamic>> attrList = entry.value;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                child: Text(
                                  attrKey.toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Column(
                                children: attrList.map((attr) {
                                  String attrValue = attr['attribute_value'].toString();
                                  double attrEffectivePrice = itemType == 'product'
                                      ? (attr['dprice'] is num
                                      ? attr['dprice'].toDouble()
                                      : double.tryParse(attr['dprice']?.toString() ?? '') ??
                                      baseDiscountPrice)
                                      : (attr['price'] is num
                                      ? attr['price'].toDouble()
                                      : double.tryParse(attr['price']?.toString() ?? '') ??
                                      baseDiscountPrice);
                                  int stock = itemType == 'product'
                                      ? parseToInt(attr['stock'])
                                      : parseToInt(attr['unit']);
                                  bool isOutOfStock = stock <= 0;

                                  bool isSelected = selectedAttributes[attrKey] == attr;

                                  return GestureDetector(
                                    onTap: isOutOfStock
                                        ? null
                                        : () {
                                      setModalState(() {
                                        selectedAttributes[attrKey] = attr;
                                        errorText = null;
                                      });
                                    },
                                    child: Card(
                                      color: Colors.black,
                                      margin: const EdgeInsets.symmetric(vertical: 5.0),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        side: BorderSide(
                                          color: isSelected
                                              ? AppColors.yellowHead
                                              : AppColors.yellowHead.withOpacity(0.4),
                                        ),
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
                                                    '$attrValue',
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
                                                  Text(
                                                    itemType == 'product'
                                                        ? 'Stock: $stock'
                                                        : 'Units: $stock',
                                                    style: const TextStyle(color: Colors.white70),
                                                  ),
                                                  if (isOutOfStock)
                                                    const Text(
                                                      'Out of Stock',
                                                      style: TextStyle(
                                                          color: Colors.redAccent,
                                                          fontWeight: FontWeight.bold),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Icon(
                                              isSelected
                                                  ? Icons.radio_button_checked
                                                  : Icons.radio_button_off,
                                              color: isSelected
                                                  ? AppColors.yellowHead
                                                  : Colors.grey,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  if (errorText != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        errorText!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),

                  const SizedBox(height: 12),

                  Center(
                    child: GestureDetector(
                      onTap: () {
                        if (selectedAttributes.length != attributeGroups.length) {
                          setModalState(() {
                            errorText = "Please select all required attributes.";
                          });
                          return;
                        }

                        // 🔍 Log selected attributes before adding to cart
                        print("🧩 Selected Attributes before adding to cart → $selectedAttributes");

                        _addItemToCart(
                          itemId: item['id'].toString(),
                          title: itemName,
                          itemType: itemType,
                          baseDiscountPrice: baseDiscountPrice,
                          imageUrl: imageUrl,
                          selectedAttributes: selectedAttributes,
                        );

                        // ✅ Close both sheets
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFB27B2B),
                              Color(0xFFFFEC8A),
                              Color(0xFFB37C2C),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(60),
                        ),
                        child: const Text(
                          "Select",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ); // Await ends here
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
        int stock = isProduct ? parseToInt(item['stock']) : parseToInt(item['quantity']);

        print("Full item: ${item}");


        print("stock= $stock");
        print("RAW stock value: ${item['stock']} (${item['stock'].runtimeType})");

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
                    child: imageUrl.isEmpty
                        ? Container(
                      color: Colors.grey[400],
                      child: const Center(
                        child: Icon(
                          Icons.shopping_bag,
                          size: 80,
                          color: Color(0xFFB27B2B),
                        ),
                      ),
                    )
                        : Image.network(
                      imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return  Center(child: CircularProgressIndicator(color: AppColors.yellowHead,));
                      },
                      errorBuilder: (context, error, stackTrace) {
                        print('Image failed to load: $imageUrl');
                        return Container(
                          color: Colors.grey[400],
                          child: const Center(
                            child: Icon(
                              Icons.shopping_bag,
                              size: 80,
                              color: Color(0xFFB27B2B),
                            ),
                          ),
                        );
                      },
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
                              text: '₹${regularPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const TextSpan(text: ' '),
                            TextSpan(
                              text: '₹${discountPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                          height: 30,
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
                              borderRadius: BorderRadius.circular(9),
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

                                if (attributesAvailable) {
                                  // Don’t check stock here – handled per attribute inside modal
                                  _showAttributeSelectionModal(item, itemType);
                                  return;
                                }

                                // No attributes → check base item stock
                                int stock = parseToInt(item['stock']);
                                int quantity = parseToInt(item['quantity']);
                                String unit = item['unit']?.toString() ?? '0';

                                print("stock::: $stock");
                                print("quantity::: $quantity");
                                print("unit::: $unit");

                                bool isServiceOutOfStock = itemType == 'service' && (quantity == 0);
                                bool isProductOutOfStock = itemType == 'product' && stock == 0;

                                if (isProductOutOfStock || isServiceOutOfStock) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('This item is currently out of stock.'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  return;
                                }

                                // If no attributes and in stock → add directly
                                _addItemToCart(
                                  itemId: itemId,
                                  title: title,
                                  itemType: itemType,
                                  baseDiscountPrice: discountPrice,
                                  imageUrl: imageUrl,
                                  selectedAttributes: {}, // ✅ Send empty map instead of null
                                );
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

          SizedBox(height: 16,),

          const Divider(color: Color(0x5BD4AD55), height: 1),

          SizedBox(height: 16,),


          // 🧱 Item Rows inside this container now
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Column(
              //children: List.generate(items.length, (index) => _buildItemRow(index)),
              children: List.generate(items.length, (index) => _buildItemRow(index)),
            ),
          ),

          // 🧩 Footer Buttons at the bottom
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 55,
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
    final TextEditingController nameController = items[index]["nameController"];
    final TextEditingController amountController = items[index]["amountController"];

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        children: [
          _buildTextField(nameController, flex: 3, readOnly: true), // Item name field
          const SizedBox(width: 6),
          _buildQuantityField(index), // 👈 QUANTITY FIELD USED HERE
          const SizedBox(width: 6),
          _buildTextField(amountController, flex: 2, readOnly: true), // Amount field
        ],
      ),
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
    final int currentQuantity = items[index]["quantity"] as int;

    // 🛡️ Initialize controller if missing
    if (items[index]["quantityController"] == null) {
      final controller = TextEditingController(text: currentQuantity.toString());

      controller.addListener(() {
        final newQuantity = int.tryParse(controller.text) ?? 1;
        if (items[index]["quantity"] != newQuantity) {
          items[index]["quantity"] = newQuantity;
          updateAmount(index);
          setState(() {});
        }
      });

      items[index]["quantityController"] = controller;
    }

    final quantityController = items[index]["quantityController"] as TextEditingController;


    return Expanded(
      flex: 2,
      child: Container(
        decoration: _inputDecorationGradient(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: TextField(
          controller: quantityController,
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
                    quantityController.text =
                        items[index]["quantity"].toString();
                  },
                  child:
                  const Icon(Icons.arrow_drop_up, size: 25, color: Colors.white),
                ),
                GestureDetector(
                  onTap: () {
                    decrementQuantity(index);
                    quantityController.text =
                        items[index]["quantity"].toString();
                  },
                  child: const Icon(Icons.arrow_drop_down,
                      size: 25, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Inside your _YourBillingSoftwarePageState class
  Widget _buildFooterButton(String label) {
    final String actualLabel =
    _isCustomerAdded && label == "ADD CUSTOMER" ? "BILL SUMMARY" : label;

    bool isCancel = actualLabel == "Cancel";
    bool isGradientButton = actualLabel == "ADD CUSTOMER" ||
        actualLabel == "ADD SUPPLIER" ||
        actualLabel == "BILL SUMMARY";

    return GestureDetector(
      onTap: () async {
        if (_isButtonDisabled) return; // Prevent multiple taps
        setState(() => _isButtonDisabled = true);

        setState(() => activeButton = actualLabel);

        if (actualLabel == "ADD CUSTOMER") {
          if (items.isEmpty) {
            _isButtonDisabled = false;
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Please add items to generate a bill"),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.redAccent,
              ),
            );
            return;
          }

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const AlertDialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              content: Center(
                child: CircularProgressIndicator(color: Color(0xFFFEEB89)),
              ),
            ),
          );

          await Future.delayed(const Duration(seconds: 1));
          if (context.mounted) Navigator.of(context).pop();

          if (context.mounted) {
            _showDialog(
              context,
              title: "Customer Added",
              content: "Your item has been added successfully for billing.",
              onOkay: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BillingCustomerScreen()),
                );
                if (result == true) _setCustomerAddedStatus(true);
              },
            );
          }
        } else if (actualLabel == "BILL SUMMARY") {
          if (items.isEmpty) {
            _isButtonDisabled = false;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("No items to summarize."),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.redAccent,
              ),
            );
            return;
          }
          if (context.mounted) {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BillingScreen()),
            );
          }
        } else if (actualLabel == "Cancel") {
          if (items.isEmpty) {
            _isButtonDisabled = false;
            return; // No need to show dialog if nothing to cancel
          }

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: const Color(0xFF1E1E1E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFFEEB89)),
                ),
                title: Text(
                  "Confirm Cancellation",
                  style: TextStyle(
                      color: AppColors.yellowHead,
                      fontWeight: FontWeight.bold),
                ),
                content: const Text(
                  "Are you sure you want to cancel your product and service list?",
                  style: TextStyle(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    child: const Text("No", style: TextStyle(color: Colors.white70)),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: const Text("Yes", style: TextStyle(color: Color(0xFFFEEB89))),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _clearAllBillingState();
                      _showDialog(
                        context,
                        title: "Bill Cancelled",
                        content: "Your product and service list has been successfully cleared.",
                      );
                    },
                  ),
                ],
              );
            },
          );
        }

        // Re-enable button after short delay
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _isButtonDisabled = false);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
          actualLabel,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isCancel ? Colors.red : Colors.grey[700],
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