import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/addproducts_screen.dart';
import 'dart:convert';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/listtab.dart';
import '../../widgets/sechbutton.dart'; // Assuming this path is correct for AppColors// <<< ADD THIS IMPORT for AddProductsScreen

class Product {
  final int id;
  final String product;
  final String subheading;
  final String image;
  int stock; // Can be updated
  String approvalStatus; // Can be updated
  String? approvalRemarks; // New: Nullable field for rejection reason
  int productOrder; // Can be updated
  final int merchantId;
  final int groupId;
  final int sprice; // Selling price
  final int rprice; // Regular price

  Product({
    required this.id,
    required this.product,
    required this.subheading,
    required this.image,
    required this.stock,
    required this.approvalStatus,
    this.approvalRemarks, // Made nullable
    required this.productOrder,
    required this.merchantId,
    required this.groupId,
    required this.sprice,
    required this.rprice,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Safely parse 'stock' from String to int, defaulting to 0 if null or invalid
    final int parsedStock = int.tryParse(json['stock']?.toString() ?? '0') ?? 0;

    return Product(
      id: json['id'] as int,
      product: json['product'] as String,
      subheading: json['subheading'] as String,
      image: json['image'] as String,
      stock: parsedStock,
      approvalStatus: json['approval_status'] as String,
      approvalRemarks: json['approval_remarks'] as String?, // Parse nullable remarks
      productOrder: json['product_order'] as int,
      merchantId: json['merchant_id'] as int,
      groupId: json['groupId'] as int,
      sprice: json['sprice'] as int,
      rprice: json['rprice'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product,
      'subheading': subheading,
      'image': image,
      'stock': stock,
      'approval_status': approvalStatus,
      'approval_remarks': approvalRemarks, // Include in toJson
      'product_order': productOrder,
      'merchant_id': merchantId,
      'groupId': groupId,
      'sprice': sprice,
      'rprice': rprice,
    };
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isStockEditable;
  final TextEditingController? stockController;
  final Function(int productId, String newValue)? onStockChanged;
  final bool showApprovalStatus;

  const ProductCard({
    Key? key,
    required this.product,
    this.isStockEditable = false,
    this.stockController,
    this.onStockChanged,
    this.showApprovalStatus = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1, // Make the entire card square
      child: Container(
        width: double.infinity,
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 0.5, color: const Color(0x5BD4AD55)),
            borderRadius: BorderRadius.circular(15),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x3F000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with 1:1 ratio
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                child: Image.network(
                  product.image,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      print('Image loaded successfully: ${product.image}');
                      return child;
                    }
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                            (loadingProgress.expectedTotalBytes ?? 1)
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print('Failed to load image: ${product.image}');
                    print('Error: $error');
                    return Image.network(
                      'https://placehold.co/200x150/2C2C2C/FFFFFF?text=No+Image',
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.product,
                    style: const TextStyle(
                      color: Color(0xFF303030),
                      fontSize: 16,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹${product.sprice}',
                        style: const TextStyle(
                          color: Color(0xFF545454),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      isStockEditable && stockController != null
                          ? SizedBox(
                        width: 60,
                        height: 25,
                         child: TextFormField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.grey, // 👈 Set text color to grey
                          fontSize: 12,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 4.0),
                          hintText: 'Add Stock',
                          border: OutlineInputBorder(),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.orange),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.orange, width: 2.0),
                          ),
                        ),
                        onChanged: (value) {
                          onStockChanged?.call(product.id, value);
                        },
                      ),

            )
                          : Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF03B60C),
                          borderRadius: BorderRadius.circular(6.83),
                        ),
                        child: Text(
                          '${product.stock} in stock',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontFamily: 'Urbanist',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (showApprovalStatus) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${product.approvalStatus}',
                      style: TextStyle(
                        color: product.approvalStatus == 'approved'
                            ? Colors.green
                            : product.approvalStatus == 'rejected'
                            ? Colors.red
                            : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (product.approvalStatus == 'rejected' &&
                        product.approvalRemarks != null &&
                        product.approvalRemarks!.isNotEmpty)
                      Text(
                        'Reason: ${product.approvalRemarks}',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddProductsScreen(productId: product.id),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 30,
                      decoration: ShapeDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFB27B2B),
                            Color(0xFFFFEC8A),
                            Color(0xFFB37C2C)
                          ],
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Edit Product',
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

          ],
        ),
      ),
    );
  }
}



// --- Main Product Management Page ---
class ProductManagementPage extends StatefulWidget {
  final String vendorId;
  final int groupId;

  const ProductManagementPage({Key? key, required this.vendorId, required this.groupId}) : super(key: key);

  @override
  State<ProductManagementPage> createState() => _ProductManagementPageState();
}

class _ProductManagementPageState extends State<ProductManagementPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _errorMessage;

  List<Product> _allProducts = [];
  List<Product> _activeProducts = [];
  List<Product> _outOfStockProducts = [];
  List<Product> _draftProducts = [];

  // Map to hold TextEditingControllers for editable stock fields
  final Map<int, TextEditingController> _stockControllers = {};
  // Map to hold pending stock updates (productId -> newStockValue)
  final Map<int, int> _pendingStockUpdates = {};

  // API Endpoints
  static const String _baseUrl = 'https://www.savieshclub.com/restapi/vendor/';
  String get _getProductsUrl => '${_baseUrl}getProductsByVendorAndGroup.php?vendorid=${widget.vendorId}&groupid=${widget.groupId}';
  String get _updateOrderUrl => '${_baseUrl}updateProductOrder.php';
  String get _bulkUpdateStockUrl => '${_baseUrl}bulkUpdateProductStock.php';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchProducts();
  }

  @override
  void dispose() {
    // Dispose all TextEditingControllers
    _stockControllers.forEach((key, controller) => controller.dispose());
    _tabController.dispose();
    super.dispose();
  }

  // --- API Calls ---
  Future<void> _fetchProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(_getProductsUrl),
        headers: {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );


      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success' && responseData['data'] is List) {
          _allProducts = (responseData['data'] as List)
              .map((json) => Product.fromJson(json))
              .toList();
          _filterProducts();
          _initializeStockControllers(); // Initialize controllers after fetching and filtering
        } else {
          _errorMessage = responseData['message'] ?? 'Failed to load products.';
        }
      } else {
        _errorMessage = 'Error: ${response.statusCode} - ${response.reasonPhrase}';
      }
    } catch (e) {
      _errorMessage = 'Network Error: $e';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _initializeStockControllers() {
    // Clear existing controllers and pending updates
    _stockControllers.forEach((key, controller) => controller.dispose());
    _stockControllers.clear();
    _pendingStockUpdates.clear();

    // Initialize controllers for out-of-stock products
    for (var product in _outOfStockProducts) {
      _stockControllers[product.id] = TextEditingController(text: product.stock.toString());
      // Also add initial stock to pending updates, in case user just taps save without editing
      _pendingStockUpdates[product.id] = product.stock;
    }
  }

  void _filterProducts({String? searchQuery}) {
    _activeProducts = [];
    _outOfStockProducts = [];
    _draftProducts = [];

    final query = searchQuery?.toLowerCase().trim() ?? '';

    for (var product in _allProducts) {
      final productName = product.product?.toLowerCase() ?? '';

      // If there's a search query, skip products that don't match
      if (query.isNotEmpty && !productName.contains(query)) continue;

      if (product.stock == 0) {
        _outOfStockProducts.add(product);
      } else if (product.approvalStatus == 'pending' || product.approvalStatus == 'rejected') {
        _draftProducts.add(product);
      } else {
        _activeProducts.add(product);
      }
    }

    // Sort active products by product_order for initial display
    _activeProducts.sort((a, b) => a.productOrder.compareTo(b.productOrder));
    _outOfStockProducts.sort((a, b) => a.id.compareTo(b.id));
    _draftProducts.sort((a, b) => a.id.compareTo(b.id));
  }

  Future<void> _updateProductOrder(List<Product> productsToUpdate) async {
    // Assign new product_order values based on their current index in the list
    final List<Map<String, dynamic>> productsPayload = productsToUpdate.asMap().entries.map((entry) {
      return {
        "product_id": entry.value.id,
        "product_order": entry.key + 1, // 1-based order
      };
    }).toList();

    try {
      final response = await http.post(
        Uri.parse(_updateOrderUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "vendorid": widget.vendorId,
          "groupid": widget.groupId, // Assuming groupid is relevant for product order update
          "products": productsPayload,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          _showMessage('Product order updated successfully!');
          // Re-fetch products to ensure state consistency with backend
          _fetchProducts();
        } else {
          _showMessage(responseData['message'] ?? 'Failed to update product order.');
        }
      } else {
        _showMessage('Error updating order: ${response.statusCode}');
      }
    } catch (e) {
      _showMessage('Network error updating order: $e');
    }
  }

  Future<void> _bulkUpdateProductStock() async {
    // Only send updates for products that have pending changes
    final List<Map<String, dynamic>> productsPayload = _pendingStockUpdates.entries.map((entry) {
      return {
        "product_id": entry.key,
        "stock": entry.value, // Use the updated stock value from _pendingStockUpdates
      };
    }).toList();

    if (productsPayload.isEmpty) {
      _showMessage('No stock changes to update.');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_bulkUpdateStockUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "vendorid": widget.vendorId,
          "products": productsPayload,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          _showMessage('Product stock updated successfully!');
          // Clear pending updates and re-fetch to reflect changes
          _pendingStockUpdates.clear();
          _fetchProducts();
        } else {
          _showMessage(responseData['message'] ?? 'Failed to bulk update stock.');
        }
      } else {
        _showMessage('Error bulk updating stock: ${response.statusCode}');
      }
    } catch (e) {
      _showMessage('Network error bulk updating stock: $e');
    }
  }

  // Callback from ProductCard when stock is changed
  void _handleStockChange(int productId, String newValue) {
    final int? parsedValue = int.tryParse(newValue);
    if (parsedValue != null) {
      _pendingStockUpdates[productId] = parsedValue;
    } else {
      // Handle invalid input (e.g., show error, revert to last valid value)
      _pendingStockUpdates.remove(productId); // Remove if input is invalid
    }
  }

  // --- UI Helpers ---
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // --- Reorder Logic for Grid ---
  void _onReorder(int oldIndex, int newIndex, List<Product> currentList) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final Product item = currentList.removeAt(oldIndex);
      currentList.insert(newIndex, item);
      // Update productOrder locally before sending to API
      for (int i = 0; i < currentList.length; i++) {
        currentList[i].productOrder = i + 1;
      }
    });
    // Call API to update order after local change
    _updateProductOrder(currentList);
  }


  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 60,),
            Padding(
              padding: const EdgeInsets.only(left: 18.0, right: 18),
              child: Row(
                children: [
                  BackButtonWidget(),
                   Spacer(),
                  SearchButtonWidget(
                    onSearch: (query) {
                      setState(() {
                        _filterProducts(searchQuery: query);
                      });
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 30,),


            ListTab(
              tabController: _tabController,
              tabs: const ['Active', 'Out of Stock', 'Draft'],
            ),


            const SizedBox(height: 16),

            // Tab content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.yellowHead))
                  : _errorMessage != null
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error: $_errorMessage\nTap to retry',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
              )
                  : TabBarView(
                controller: _tabController,
                children: [
                  _buildProductGrid(_activeProducts, 'Active'),
                  _buildProductGrid(_outOfStockProducts, 'Out of Stock'),
                  _buildProductGrid(_draftProducts, 'Draft'),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _bulkUpdateProductStock,
          backgroundColor: AppColors.yellowHead,
          child: const Icon(Icons.save, color: Colors.black),
          tooltip: 'Save Stock Changes',
        ),
      ),
    );
  }

  Widget _buildProductGrid(List<Product> products, String tabName) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          'No products in this category.',
          style: TextStyle(color: AppColors.greyLight, fontSize: 16),
        ),
      );
    }
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate:  SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250, // width of each card
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.50, // you can tweak this
      ),
      padding: const EdgeInsets.all(10.0),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final product = products[index];
        final bool isStockEditable = tabName == 'Out of Stock';
        final bool showApprovalInfo = tabName == 'Draft'; // Show approval info only for Draft tab

        // Provide TextEditingController only if editable
        TextEditingController? controller;
        if (isStockEditable) {
          controller = _stockControllers.putIfAbsent(
            product.id,
                () => TextEditingController(text: product.stock.toString()),
          );
        }

        return ProductCard(
          key: ValueKey(product.id), // Unique key for widget identification
          product: product,
          // Removed cardWidth and cardHeight here
          isStockEditable: isStockEditable,
          stockController: controller,
          onStockChanged: _handleStockChange,
          showApprovalStatus: showApprovalInfo, // Pass the new parameter
        );
      },
    );
  }
}

