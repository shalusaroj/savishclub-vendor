import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/billing_Customer.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';
import 'package:savishclub_vendor/view/screens/order_details.dart';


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
    searchController.addListener(() {
      fetchSearchResults(searchController.text);
    });

  }

  Future<void> fetchSearchResults(String query) async {
    if (query.isEmpty) {
      setState(() {
        _filteredProducts = [];
        _filteredServices = [];
      });
      print('Search query is empty, clearing lists.');
      return;
    }

    final url = Uri.parse('https://www.savieshclub.com/restapi/home/search.php?query=$query');
    try {
      setState(() {
        _isLoading = true;
      });

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print("API Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Response Body: ${jsonEncode(data)}');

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

          // ✅ Debugging: Print the lists
          print("Filtered Products: ${jsonEncode(_filteredProducts)}");
          print("Filtered Services: ${jsonEncode(_filteredServices)}");
        });
      } else {
        print('API Error: ${response.statusCode} - ${response.reasonPhrase}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('API Exception: $e');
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
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          "Add Bill",
          style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            _buildSearchField(),
            const SizedBox(height: 15),
            // Wrap with Flexible instead of Expanded
            Flexible(
              child: _buildSearchResultsGrid(),
            ),
            const SizedBox(height: 25),
            _buildBillingSection(),
          ],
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
      if (items[index]["quantity"] > 1) {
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

    return _isLoading
        ? Center(child: CircularProgressIndicator())
        : searchResults.isEmpty
        ? Center(child: Text("No results found"))
        : GridView.builder(
      padding: const EdgeInsets.all(8.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8.0,
        mainAxisSpacing: 8.0,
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

        // Check if item is already in the cart
        bool isInCart = items.any((element) =>
        element['id'] == itemId && element['type'] == itemType);

        return GestureDetector(
          onTap: () {},
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 1.0),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8.0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.cover,
                          ),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8.0)),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                          ),
                          const SizedBox(height: 3),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '₹$regularPrice ',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.green),
                                ),
                                TextSpan(
                                  text: ' ₹$discountPrice ',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          if (!isInCart) // Hide button if item is in the cart
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    items.add({
                                      'id': itemId,
                                      'title': title,
                                      'type': itemType, // Store if it's a product or service
                                      'price': discountPrice,
                                      'image': imageUrl,
                                      'quantity': 1,
                                      'amount': TextEditingController(text: discountPrice.toString()),
                                      'nameController': TextEditingController(text: title),
                                    });
                                  });
                                },
                                child: Text("Add"),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            spreadRadius: 2,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          if (value.isNotEmpty) {
            fetchSearchResults(value);
          }
        },
        decoration: InputDecoration(
          labelText: "Search Item",
          labelStyle: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500),
          prefixIcon: const Icon(Icons.search, color: Colors.black),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildBillingSection() {
    return Column(
      children: [
        _buildHeaderRow(),
        Column(children: List.generate(items.length, (index) => _buildItemRow(index))),
        _buildFooterButtons(),
      ],
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      width: double.infinity,
      height: 30,
      color: Colors.orange,
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          Text("Item Name", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
          Text("Quantity", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
          Text("Amount", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildItemRow(int index) {
    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildTextField(items[index]["nameController"], "Item Name", flex: 3, readOnly: true),
          const SizedBox(width: 10),
          _buildQuantityField(index),
          const SizedBox(width: 10),
          _buildTextField(items[index]["amount"], "Amount", flex: 2, readOnly: true),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {int flex = 1, bool readOnly = false}) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
    );
  }

  Widget _buildQuantityField(int index) {
    return Expanded(
      flex: 2,
      child: TextField(
        controller: TextEditingController(text: items[index]["quantity"].toString()),
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          suffixIcon: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(onTap: () => incrementQuantity(index), child: const Icon(Icons.arrow_drop_up, size: 25)),
              GestureDetector(onTap: () => decrementQuantity(index), child: const Icon(Icons.arrow_drop_down, size: 25)),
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
    );
  }

  Widget _buildFooterButtons() {
    return Container(
      width: double.infinity,
      height: 50,
      color: Colors.orange,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildFooterButton("Cancel"),
          const SizedBox(width: 10),
          _buildFooterButton("ADD CUSTOMER"),
        ],
      ),
    );
  }

  Widget _buildFooterButton(String label) {
    return GestureDetector(
      onTap: () {
        setState(() => activeButton = label);

        if (label == "ADD CUSTOMER") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BillingCustomerScreen()), // Replace with your actual screen
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: BoxDecoration(
          color: activeButton == label ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: activeButton == label ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }

}