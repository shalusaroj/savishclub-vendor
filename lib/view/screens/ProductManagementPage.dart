import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/addproducts_screen.dart';
import 'dart:convert';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/listtab.dart';
import '../../widgets/sechbutton.dart';
import 'helper/hasInternetConnection.dart'; // Assuming this path is correct for AppColors// <<< ADD THIS IMPORT for AddProductsScreen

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
  final int sprice;
  final int rprice;
  String? feature;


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
    required this.feature,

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
      feature: json['feature'] as String?,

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
      'feature': feature,

    };
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isStockEditable;
  final TextEditingController? stockController;
  final Function(int productId, String newValue)? onStockChanged;
  final bool showApprovalStatus;
  final bool showDeleteIcon;
  final VoidCallback onDelete;



  const ProductCard({
    Key? key,
    required this.product,
    this.isStockEditable = false,
    this.stockController,
    this.onStockChanged,
    this.showApprovalStatus = false,
    this.showDeleteIcon = false,        // <-- add this
    required this.onDelete,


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
                child: (product.image.isEmpty)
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
                  product.image,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      print('Image loaded successfully: ${product.image}');
                      return child;
                    }
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print('Failed to load image: ${product.image}');
                    print('Error: $error');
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
                        '₹${product.rprice}',
                        style: const TextStyle(
                          color: Color(0xFF545454),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.lineThrough, // 🔴 Strikethrough
                        ),
                      ),
                      SizedBox(width: 8,),
                      Text(
                        '₹${product.sprice}',
                        style: const TextStyle(
                          color: Colors.green, // ✅ Green color for sale price
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                    ],
                  ),

                  SizedBox(height: 6,),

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
  bool _isDeleteMode = false;


  List<Product> _allProducts = [];
  List<Product> _activeProducts = [];
  List<Product> _outOfStockProducts = [];
  List<Product> _draftProducts = [];
  bool _isSubmitting = false; // Declare at state level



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
    print('🔍 initState called — Fetching products...');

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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                _fetchProducts();       // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    print('📤 Fetching products...');
    print('🔗 GET URL: $_getProductsUrl');
    print('🧾 Headers: $headers');
    print('📦 Request Body: (none - GET request)');

    try {
      final response = await http.get(
        Uri.parse(_getProductsUrl),
        headers: headers,
      );

      print('✅ Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success' && responseData['data'] is List) {
          _allProducts = (responseData['data'] as List)
              .map((json) => Product.fromJson(json))
              .toList();
          _filterProducts();
          _initializeStockControllers();
        } else {
          _errorMessage = responseData['message'] ?? 'Failed to load products.';
        }
      } else {
        _errorMessage = 'Error: ${response.statusCode} - ${response.reasonPhrase}';
      }
    } catch (e) {
      _errorMessage = 'Network Error: $e';
      print('❌ Exception: $e');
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
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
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
    final List<Map<String, dynamic>> productsPayload = _pendingStockUpdates.entries.map((entry) {
      return {
        "product_id": entry.key,
        "stock": entry.value,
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
          _pendingStockUpdates.clear();
          _fetchProducts();

          _showDialog(
            context,
            title: 'Success',
            content: 'Product stock updated successfully!',
            onOkay: () {},
          );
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

  Future<void> _deleteProduct(int productId) async { // **FIXED**: Changed parameter type to int
    final url = Uri.parse('https://savieshclub.com/restapi/vendor/deleteProduct.php?id=$productId');

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        print("Product deleted successfully"); // Changed log message


        // Show your custom dialog for success AFTER the UI update is triggered
        _showDialog(
          context,
          title: 'Success!',
          content: 'Product deleted successfully.', // Changed content message
          onOkay: () {
            _fetchProducts();
            // If _filterProducts already handles the UI update and re-fetching,
            // you might not need _fetchProducts() here, or only if you need a
            // full refresh from the server again.
            // _fetchProducts(); // Consider if this is truly needed after local update
          },
        );

      } else {
        print("Failed to delete product. Status: ${response.statusCode}, Body: ${response.body}"); // Changed log message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete product: ${response.statusCode}')), // Changed message
        );
      }
    } catch (e) {
      print("Error deleting product: $e"); // Changed log message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting product: $e')), // Changed message
      );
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
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.only(left: 18.0, right: 18),
              child: Row(
                children: [
                  const BackButtonWidget(),
                  const Spacer(),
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
            const SizedBox(height: 30),

            ListTab(
              tabController: _tabController,
              tabs: const ['Active', 'Out of Stock', 'Draft'],
            ),

            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 60,
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: IgnorePointer(
                ignoring: !_isDeleteMode, // disables interaction when not dragging
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _isDeleteMode ? 1.0 : 0.0,
                  child: Center(
                    child: DragTarget<Product>( // **FIXED**: Changed 'product' to 'Product'
                      onWillAccept: (data) => true,
                      onAccept: (product) async { // **FIXED**: Changed 'service' to 'product' parameter
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => Theme(
                            data: Theme.of(context).copyWith(
                              dialogBackgroundColor: Colors.black,
                              textTheme: Theme.of(context).textTheme.copyWith(
                                titleMedium: const TextStyle(color: AppColors.yellowHead),
                                bodyMedium: const TextStyle(color: AppColors.yellowHead),
                              ),
                            ),
                            child: AlertDialog(
                              title: const Text('Confirm Deletion', style: TextStyle(fontSize: 16, color: Colors.white)),
                              content: Text(
                                  'Are you sure you want to delete "${product.product}"?'), // **FIXED**: Used product.product
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('No', style: TextStyle(color: Colors.white)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Yes',
                                      style: TextStyle(color: AppColors.yellowHead)),
                                ),
                              ],
                            ),
                          ),
                        );

                        if (confirm == true) {
                          await _deleteProduct(product.id); // **FIXED**: Passed int product.id
                        }
                      },
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration( // Removed const due to dynamic colors
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: candidateData.isNotEmpty
                                  ? [
                                Colors.red.shade700,
                                Colors.red.shade900,
                              ]
                                  : [
                                const Color(0xFFB27B2B),
                                const Color(0xFFFFEC8A),
                                const Color(0xFFB37C2C),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: candidateData.isNotEmpty ? Colors.white : Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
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
                  child: GestureDetector(
                    onTap: _fetchProducts, // Tap to retry on error
                    child: Text(
                      'Error: $_errorMessage\nTap to retry',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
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
        floatingActionButton: GestureDetector(
          onTap: _isSubmitting ? null : () async {
            setState(() => _isSubmitting = true);
            await _bulkUpdateProductStock();
            setState(() => _isSubmitting = false);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _isSubmitting
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
              ),
            )
                : const Icon(Icons.save, color: Colors.black),
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid(List<Product> products, String tabName) {
    if (products.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset("assets/images/noproduct.png"),
          const SizedBox(height: 4),
          const Text(
            'No Product in this group.',
            style: TextStyle(color: AppColors.yellowHead, fontSize: 16),
          ),
        ],
      );
    }

    // Define a consistent size for the ProductCard.
    // IMPORTANT: ADJUST THIS VALUE to your ProductCard's actual height
    // when its width is determined by maxCrossAxisExtent.
    // childAspectRatio: 0.53 suggests height is (width / 0.53).
    // If maxCrossAxisExtent is 250, then height is approximately 250 / 0.53 = 471.69
    const double productCardWidth = 250.0; // This is maxCrossAxisExtent
    const double productCardCalculatedHeight = productCardWidth / 0.53;


    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 40),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent( // Added const
        maxCrossAxisExtent: 250,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.53,
      ),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final product = products[index];
        final bool isStockEditable = tabName == 'Out of Stock';
        final bool showApprovalInfo = tabName == 'Draft';

        TextEditingController? controller;
        if (isStockEditable) {
          controller = _stockControllers.putIfAbsent(
            product.id, // Pass product.id directly (it's an int)
                () => TextEditingController(text: product.stock.toString()),
          );
        }

        return LongPressDraggable<Product>( // **FIXED**: Use Product type
          data: product,
          onDragStarted: () {
            setState(() {
              _isDeleteMode = true;
            });
          },
          onDragEnd: (_) {
            setState(() {
              _isDeleteMode = false;
            });
          },
          feedback: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: productCardWidth,
              height: productCardCalculatedHeight-15, // Use calculated height
              child: Opacity(
                opacity: 0.8,
                child: ProductCard(
                  product: product,
                  // Pass minimal required properties for feedback
                  // Other properties might be omitted for a simpler feedback visual
                  isStockEditable: false, // Feedback shouldn't be editable
                  showDeleteIcon: false, // Feedback shouldn't show delete
                  onDelete: () {}, // No action on feedback delete
                ),
              ),
            ),
          ),
          childWhenDragging: SizedBox(
            width: productCardWidth,
            height: productCardCalculatedHeight-15, // Use calculated height
            child: Opacity(
              opacity: 0.3,
              child: ProductCard(
                product: product,
                isStockEditable: isStockEditable,
                stockController: controller,
                showApprovalStatus: showApprovalInfo,
                showDeleteIcon: false, // Hide delete icon when dragging this specific item
                onDelete: () {}, // No action on childWhenDragging delete
              ),
            ),
          ),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.only(top: _isDeleteMode ? 4 : 0),
            child: ProductCard(
              key: ValueKey(product.id), // Ensure unique key for each product
              product: product,
              isStockEditable: isStockEditable,
              stockController: controller,
              onStockChanged: _handleStockChange, // Pass _handleStockChange directly
              showApprovalStatus: showApprovalInfo,
              // You might need a way to track which products have been dragged over the delete target
              // to show a delete icon. For a simple drag-to-delete, you might not need `_deleteModeProductIds`.
              // If you want to visually mark items ready for delete (e.g., in a multi-select mode), you'd manage `_deleteModeProductIds`
              // For a single drag-and-drop delete, `showDeleteIcon` might not be necessary here.
              showDeleteIcon: false, // Default to false unless you have specific logic to show it
              onDelete: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Delete Product"),
                    content: Text(
                        "Are you sure you want to delete \"${product.product}\"?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Delete",
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await _deleteProduct(product.id); // Pass int product.id
                }
              },
            ),
          ),
        );
      },
    );
  }
}