import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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

  @override
  void initState() {
    super.initState();

    print('🚀 initState has been triggered');

    print('🔁 initState: Calling fetchSearchResults with empty query');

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

  Future<void> fetchSearchResults(String query) async {
    print('📡 fetchSearchResults called with query: "$query"');

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('🟡 Retrieved Vendor ID: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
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
        headers: {'Content-Type': 'application/json'},
      );

      print("🟢 API Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🟢 API Response Body: ${jsonEncode(data)}');

        setState(() {
          _filteredProducts = (data['data']['products'] as List?)?.map((productItem) {
            return {
              'product': productItem['product'],
              'rprice': productItem['rprice'],
              'id': productItem['id'],
              'sprice': productItem['sprice'],
              'image': productItem['product_image'].isNotEmpty
                  ? productItem['product_image']
                  : 'https://via.placeholder.com/200',
            };
          }).toList() ?? [];

          _filteredServices = (data['data']['services'] as List?)?.map((serviceItem) {
            return {
              'servicename': serviceItem['servicename'],
              'r_price': serviceItem['r_price'],
              'd_price': serviceItem['d_price'],
              'id': serviceItem['id'],
              'media': serviceItem['media'] ?? [],
            };
          }).toList() ?? [];

          _isLoading = false;

          print("✅ Filtered Products: ${jsonEncode(_filteredProducts)}");
          print("✅ Filtered Services: ${jsonEncode(_filteredServices)}");
        });
      } else {
        print('🔴 API Error: ${response.statusCode} - ${response.reasonPhrase}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('🔴 API Exception: $e');
      setState(() {
        _isLoading = false;
      });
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

              // Results grid or empty message
              Expanded(
                child: _buildSearchResultsGrid(),
              ),

              const SizedBox(height: 30),

              // Conditionally show billing section
              if (searchResults.isNotEmpty)
                _buildBillingSection(),
              SizedBox(height: 6,),

            ],
          ),
        ),
      ),
    );
  }


  void incrementQuantity(int index) {
    setState(() {
      items[index]["quantity"]++;
      updateAmount(index);
    });
  }

  void decrementQuantity(int index) {
    setState(() {
      if (items[index]["quantity"] > 0) {
        items[index]["quantity"]--;
        updateAmount(index);
      }
    });
  }

  void updateAmount(int index) {
    setState(() {
      if (items[index]["quantity"] <= 0) {
        items.removeAt(index);
      } else {
        int price = items[index]["price"];
        int quantity = items[index]["quantity"];
        int totalAmount = price * quantity;
        items[index]["amount"].text = totalAmount.toString();
      }
    });
  }

  Widget _buildSearchResultsGrid() {
    List<dynamic> searchResults = [..._filteredProducts, ..._filteredServices];

    print('🔍 Rendering grid with ${searchResults.length} items');
    return _isLoading
        ?  Center(child: CircularProgressIndicator())
        : searchResults.isEmpty
        ? EmptyStateWidget(
      imagePath: 'assets/images/kahtaempty.png',
      message: 'No Active Product yet'

    )
        : GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        var item = searchResults[index];
        bool isProduct = item.containsKey('product');
        String title = isProduct ? item['product'] : item['servicename'];
        String imageUrl = isProduct
            ? item['image']
            : (item['media'] != null && item['media'].isNotEmpty
            ? item['media'][0]['media_url']
            : 'https://via.placeholder.com/150');
        int regularPrice = isProduct ? item['rprice'] : item['r_price'];
        int discountPrice = isProduct ? item['sprice'] : item['d_price'];
        int itemId = item['id'];
        String itemType = isProduct ? 'product' : 'service';

        bool isInCart = items.any((element) =>
        element['id'] == itemId && element['type'] == itemType);

        return GestureDetector(
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF303030),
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
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '₹$discountPrice ',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.greenAccent,
                              ),
                            ),
                            TextSpan(
                              text: '₹$regularPrice',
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
                      if (!isInCart)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AD55),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                items.add({
                                  'id': itemId,
                                  'title': title,
                                  'type': itemType,
                                  'price': discountPrice,
                                  'image': imageUrl,
                                  'quantity': 1,
                                  'amount': TextEditingController(text: discountPrice.toString()),
                                  'nameController': TextEditingController(text: title),
                                });
                              });
                            },
                            child: const Text(
                              "Add",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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
              height: 48,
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
                  _buildFooterButton("ADD CUSTOMER"),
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
    return Row(
      children: [
        _buildTextField(items[index]["nameController"], "Item Name", flex: 3),
        const SizedBox(width: 6),
        _buildQuantityField(index),
        const SizedBox(width: 6),
        _buildTextField(items[index]["amount"], "Amount", flex: 2),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {int flex = 1, bool readOnly = false}) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: _inputDecorationGradient(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: TextField(
          controller: controller,
          readOnly: readOnly,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityField(int index) {
    return Expanded(
      flex: 2,
      child: Container(
        decoration: _inputDecorationGradient(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: TextField(
          controller: TextEditingController(
            text: items[index]["quantity"].toString(),
          ),
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            border: InputBorder.none,
            suffixIcon: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => incrementQuantity(index),
                  child: const Icon(Icons.arrow_drop_up, size: 25, color: Colors.white),
                ),
                GestureDetector(
                  onTap: () => decrementQuantity(index),
                  child: const Icon(Icons.arrow_drop_down, size: 25, color: Colors.white),
                ),
              ],
            ),
          ),
          onChanged: (value) {
            setState(() {
              items[index]["quantity"] = int.tryParse(value) ?? 1;
              updateAmount(index);
            });
          },
        ),
      ),
    );
  }

  Widget _buildFooterButton(String label) {
    bool isCancel = label == "Cancel";
    bool isGradientButton = label == "ADD CUSTOMER" || label == "ADD SUPPLIER";

    return GestureDetector(
      onTap: () {
        setState(() => activeButton = label);

        if (label == "ADD CUSTOMER") {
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
          );
        }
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
          label,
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