import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:savishclub_vendor/view/screens/Home_screen.dart';
import 'package:savishclub_vendor/view/screens/add_services.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:typed_data';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:ui' as ui;



import 'addproducts_screen.dart';

class ProductServiceListScreen extends StatefulWidget {
  const ProductServiceListScreen({Key? key}) : super(key: key);

  @override
  State<ProductServiceListScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<ProductServiceListScreen> with TickerProviderStateMixin {

  final GlobalKey _globalKey = GlobalKey();

  List<dynamic> _products = [];
  List<dynamic> _services = [];
  List<Map<String, dynamic>> _filteredProducts = [];

  List<Map<String, dynamic>> _filteredServices = [];
  bool _isLoading = true;
  bool _isDeleting = false;
  late TabController _tabController;
  Set<int> _deletingProducts = {}; // Track IDs of deleting products
  Set<int> _deletingServices = {}; // Track IDs of deleting services




  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchProducts();
    getVendorServices();

    _tabController.addListener(() {
      setState(() {});
    });
  }



  Future<void> deleteProduct(int productId) async {
    if (_deletingProducts.contains(productId)) return; // Prevent multiple taps

    print("Deleting product with ID: $productId");

    setState(() {
      _deletingProducts.add(productId);
    });

    final url = 'https://www.savieshclub.com/restapi/vendor/deleteProduct.php?id=$productId';

    try {
      var response = await http.delete(Uri.parse(url));

      if (response.statusCode == 200) {
        print("Product deleted successfully!");

        setState(() {
          _products.removeWhere((product) => product['id'] == productId);
          _filteredProducts.removeWhere((product) => product['id'] == productId);
        });

        await fetchProducts(); // Ensure the latest data is displayed
      } else {
        print("Failed to delete product: ${response.statusCode}");
      }
    } catch (e) {
      print("Error deleting product: $e");
    } finally {
      setState(() {
        _deletingProducts.remove(productId);
      });
    }
  }


  Future<void> deleteServices(int serviceId) async {
    if (_deletingServices.contains(serviceId)) return; // Prevent multiple taps

    print("Deleting service with ID: $serviceId");

    setState(() {
      _deletingServices.add(serviceId);
    });

    final url = 'https://www.savieshclub.com/restapi/vendor/deleteService.php?id=$serviceId';

    try {
      var response = await http.delete(Uri.parse(url));

      if (response.statusCode == 200) {
        print("Service deleted successfully!");

        setState(() {
          _services.removeWhere((service) => service['id'] == serviceId);
        });

        await getVendorServices(); // Ensure the latest data is displayed
      } else {
        print("Failed to delete service: ${response.statusCode}");
      }
    } catch (e) {
      print("Error deleting service: $e");
    } finally {
      setState(() {
        _deletingServices.remove(serviceId);
      });
    }
  }

  Future<void> showDeleteConfirmationDialog(BuildContext context, int productId) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Are you sure?'),
          content: const Text('Do you really want to delete this product?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                deleteProduct(productId);




              },
              child: const Text('Yes, Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> serviceDeleteConfirmationDialog(BuildContext context, int serviceId) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Are you sure?'),
          content: const Text('Do you really want to delete this product?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                deleteServices(serviceId);




              },
              child: const Text('Yes, Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> fetchProducts() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    String apiUrl =
        "https://www.savieshclub.com/restapi/vendor/getAllProducts.php?vendorid=$vendorId";

    print('API Request URL: $apiUrl');

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse(apiUrl));

      print('API Response Status Code: ${response.statusCode}'); // ✅ Log for API status

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Response Body Product: ${jsonEncode(data)}'); // ✅ Log full response

        final productsData = data['products'] ?? [];

        setState(() {
          _products = productsData.map((productItem) {
            return {
              'product': productItem['product']['product'],
              'rprice': productItem['product']['rprice'],
              'packof': productItem['product']['packof'],
              'stock': productItem['product']['stock'],

              'id': productItem['product']['id'],
              'sprice': productItem['product']['sprice'],
              'image': productItem['media'] != null && productItem['media'].isNotEmpty
                  ? productItem['media'][0]['media_url']
                  : 'https://via.placeholder.com/200',
            };
          }).toList();
          _filteredProducts = List<Map<String, dynamic>>.from(_products);
          _isLoading = false;
        });

        print("✅ Successfully Fetched ${_products.length} Products.");
      } else {
        print("❌ Failed to load products: ${response.statusCode}");
        setState(() {
          _isLoading = false;
        });
      }
    } catch (error) {
      print("❌ Error fetching data: $error");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> getVendorServices() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final String url = "https://www.savieshclub.com/restapi/vendor/getVendorServices.php?vendorid=$vendorId";
    final Map<String, String> headers = {
      "Content-Type": "application/json"
    };

    try {
      final response = await http.get(Uri.parse(url), headers: headers);

      print("Response Body Service data: ${response.body}"); // Added print statement

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _services = data['services'] ?? [];
          _filteredServices = List<Map<String, dynamic>>.from(_services);
        });
        print("Fetched ${_services.length} services.");
      } else {
        print("Failed to fetch services. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }


  Future<void> shareCatalog() async {
    String catalogText = "Check out our product catalog:\n\n";
    for (var product in _products) {
      catalogText += "${product['product']} - ${product['sprice']}\n";
    }
    catalogText += "\nView more here: https://www.savieshclub.com/catalog";

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/qr.png');

    final qrPainter = QrPainter(
      data: "https://www.savieshclub.com/catalog",
      version: QrVersions.auto,
      gapless: false,
    );

    final picData = await qrPainter.toImageData(200, format: ImageByteFormat.png);
    if (picData != null) {
      final buffer = picData.buffer.asUint8List();
      await file.writeAsBytes(buffer);

      // Use Share.shareXFiles for better compatibility
      Share.shareXFiles([XFile(file.path)], text: catalogText);
    } else {
      print("Failed to generate QR code image.");
    }
  }

  Future<void> exportToPDF(List<Map<String, dynamic>> products) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Center(
                child: pw.Text(
                  "Product Catalog",
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Wrap(
                spacing: 10,
                runSpacing: 10,
                children: products.map((product) {
                  return pw.Container(
                    width: 150,
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey, width: 1),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          height: 100,
                          width: 140,
                          child: pw.Image(
                            pw.MemoryImage(product['imageBytes']),
                            fit: pw.BoxFit.cover,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          product['product'],
                          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          "₹${product['rprice']}  ₹${product['sprice']}",
                          style: pw.TextStyle(fontSize: 10, color: PdfColors.green),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ];
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final file = File("${directory.path}/Product_Catalog.pdf");
      await file.writeAsBytes(await pdf.save());

      OpenFile.open(file.path);
    } catch (e) {
      print("Error exporting PDF: $e");
    }
  }


  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return WillPopScope(
        onWillPop: () async {
      // Show a confirmation dialog or handle logic
          _redirectToHomeScreen(); // Redirect to home screen
          return false;
    },
    child:
    Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
      backgroundColor: Colors.black,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(36),
        child: Padding(
          padding: EdgeInsets.only(
            top: screenHeight * 0.02,
            left: screenWidth * 0.04,
            right: screenWidth * 0.02,
            bottom: screenHeight * 0.02,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (query) {
                    setState(() {
                      if (query.isEmpty) {
                        _filteredServices = List<Map<String, dynamic>>.from(_services);
                        _filteredProducts = List<Map<String, dynamic>>.from(_products);
                      } else {
                        _filteredServices = _services
                            .where((service) => service['servicename']
                            .toString()
                            .toLowerCase()
                            .contains(query.toLowerCase()))
                            .toList()
                            .cast<Map<String, dynamic>>();
                        _filteredProducts = _products
                            .where((product) => product['product']
                            .toString()
                            .toLowerCase()
                            .contains(query.toLowerCase()))
                            .toList()
                            .cast<Map<String, dynamic>>();
                      }
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search or ask a question',
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search, color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white, size: 33),
                onSelected: (value) {
                  if (value == 'share_qr') {
                    shareCatalog();
                  } else if (value == 'export') {
                    if (_filteredProducts.isNotEmpty || _filteredServices.isNotEmpty) {
                      generateCatalog(context, _filteredProducts, _filteredServices);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("No products or services to export!")),
                      );
                    }
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem(
                    value: 'share_qr',
                    child: Text('Share QR & Catalog'),
                  ),
                  const PopupMenuItem(
                    value: 'export',
                    child: Text('Export to PDF'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),


    body:  RepaintBoundary(
        key: _globalKey,
        child: Stack(
            children: [
              SizedBox(height: 22),
              Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: screenHeight * 0.02,
                        left: screenWidth * 0.04,
                        right: screenWidth * 0.02,
                        bottom: screenHeight * 0.02,
                      ),
                      child: TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: "Products"),
                          Tab(text: "Services"),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator(color: Colors.black))
                          : TabBarView(
                        controller: _tabController,
                        children: [
                          // Product Tab
                          _products.isEmpty
                              ? const Center(child: Text("No products found"))
                              : GridView.builder(
                            padding: const EdgeInsets.all(8.0),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8.0,
                              mainAxisSpacing: 8.0,
                              childAspectRatio: 0.75,
                            ),
                            itemCount: _filteredProducts.length, // Use _filteredProducts
                            itemBuilder: (context, index) {
                              var product = _filteredProducts[index]; // Use filtered list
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
                                                  image: NetworkImage(product['image']),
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
                                                  product['product'],
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                                                ),
                                                const SizedBox(height: 3),
                                                RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: '₹${product['rprice']} ',
                                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.green),
                                                      ),
                                                      TextSpan(
                                                        text: ' ₹${product['sprice']} ',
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
                                                const SizedBox(height: 3),


                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Add padding
                                                  decoration: BoxDecoration(
                                                    color: (product['stock'] == null || product['stock'].toString() == "0")
                                                        ? Colors.red[200]  // Light red background for out of stock
                                                        : const Color(0xFCFBE5D7), // Default background color
                                                    borderRadius: BorderRadius.circular(6), // Rounded corners
                                                  ),
                                                  child: Text(
                                                    (product['stock'] == null || product['stock'].toString() == "0")
                                                        ? "Out of Stock"
                                                        : "${product['stock']} ${product['packof']}", // Display stock and packof
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w400,
                                                      color: (product['stock'] == null || product['stock'].toString() == "0")
                                                          ? Colors.red[900] // Dark red text for out of stock
                                                          : Colors.black, // Default text color
                                                    ),
                                                  ),
                                                ),


                                                const SizedBox(height: 5),
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: TextButton(
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) => AddProductsScreen(productId: product["id"]),
                                                        ),
                                                      );
                                                    },
                                                    style: TextButton.styleFrom(
                                                      backgroundColor: Colors.black,
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'Edit',
                                                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () {
                                          if (!_deletingProducts.contains(product['id'])) {
                                            showDeleteConfirmationDialog(context, product['id']);
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(3.0),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: _deletingProducts.contains(product['id']) ? Colors.grey : Colors.red.withOpacity(0.7),
                                          ),
                                          child: _deletingProducts.contains(product['id'])
                                              ? SizedBox(
                                            height: 15,
                                            width: 15,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                              : const Icon(Icons.delete, color: Colors.white, size: 15),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                                GridView.builder(
                            padding: const EdgeInsets.all(8.0),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8.0,
                              mainAxisSpacing: 8.0,
                              childAspectRatio: 0.75,
                            ),
                            itemCount: _filteredServices.length, // ✅ Use _filteredServices instead of _services
                            itemBuilder: (context, index) {
                              var service = _filteredServices[index]; // ✅ Use _filteredServices instead of _services
                              String imageUrl = service['media'] != null && service['media'].isNotEmpty
                                  ? service['media'][0]['media_url']
                                  : 'https://via.placeholder.com/150';

                              final String quantityStr = service['quantity']?.toString() ?? "";
                              final bool isOutOfStock = quantityStr.isEmpty || quantityStr == "0";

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
                                              child: Image.network(
                                                imageUrl,
                                                fit: BoxFit.cover,
                                                loadingBuilder: (context, child, loadingProgress) {
                                                  if (loadingProgress == null) {
                                                    return child;
                                                  } else {
                                                    return Center(
                                                      child: CircularProgressIndicator(
                                                        value: loadingProgress.expectedTotalBytes != null
                                                            ? loadingProgress.cumulativeBytesLoaded /
                                                            (loadingProgress.expectedTotalBytes ?? 1)
                                                            : null,
                                                      ),
                                                    );
                                                  }
                                                },
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Image.network('https://via.placeholder.com/150', fit: BoxFit.cover);
                                                },
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  service['servicename'],
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                                                ),
                                                const SizedBox(height: 3),
                                                RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: '₹${service['r_price']}',
                                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.green),
                                                      ),
                                                      TextSpan(
                                                        text: '₹${service['d_price']}',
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

                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Add padding
                                                  decoration: BoxDecoration(
                                                    color: isOutOfStock ? Colors.red[200] : const Color(0xFCFBE5D7),
                                                    borderRadius: BorderRadius.circular(6), // Rounded corners
                                                  ),
                                                  child: Text(
                                                    isOutOfStock ? "Out of Stock" : "Availability : $quantityStr",
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w400,
                                                      color: isOutOfStock ? Colors.red[900] : Colors.black,
                                                    ),
                                                  ),
                                                ),

                                                const SizedBox(height: 5),
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: TextButton(
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) => AddServicesScreen(serviceId: service['id']),
                                                        ),
                                                      );
                                                    },
                                                    style: TextButton.styleFrom(
                                                      backgroundColor: Colors.black,
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'Edit',
                                                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () {
                                          if (!_deletingServices.contains(service['id'])) {
                                            serviceDeleteConfirmationDialog(context, service['id']);
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(3.0),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: _deletingServices.contains(service['id']) ? Colors.grey : Colors.red.withOpacity(0.7),
                                          ),
                                          child: _deletingServices.contains(service['id'])
                                              ? SizedBox(
                                            height: 15,
                                            width: 15,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                              : const Icon(Icons.delete, color: Colors.white, size: 15),
                                        ),
                                      ),
                                    ),

                                  ],
                                ),
                              );
                            },
                          ),







                        ],
                      ),
                    )
                  ]),
            ]),
      ),

           bottomNavigationBar: Container(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(
            height: screenHeight * 0.08,
            child: TextButton(
              onPressed: () {
                // Navigate to Add Product or Add Service screen based on the selected tab
                if (_tabController.index == 0) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddProductsScreen()), // Navigate to Add Product screen
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddServicesScreen()), // Navigate to Add Service screen
                  );
                }
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _tabController.index == 0 ? 'Add Product' : 'Add Service', // Conditional text
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),

    ));
  }

  void _redirectToHomeScreen() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => DashBoardScreen()), // Replace with your HomeScreen widget
    ); // Replace with your home route
  }

  }

Future<void> generateCatalog(BuildContext context, List<Map<String, dynamic>> filteredProducts, List<Map<String, dynamic>> filteredServices) async {
  if (filteredProducts.isEmpty && filteredServices.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("No products or services to export!")),
    );
    return;
  }

  // Show progress dialog
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text("Generating Catalog PDF, please wait..."),
          ],
        ),
      );
    },
  );

  List<Map<String, dynamic>> itemList = [];

  // Load product images
  for (var product in filteredProducts) {
    try {
      final ByteData data = await NetworkAssetBundle(Uri.parse(product['image'])).load("");
      final Uint8List bytes = data.buffer.asUint8List();

      itemList.add({
        'type': 'product',
        'name': product['product'],
        'r_price': product['rprice'],
        's_price': product['sprice'],
        'imageBytes': bytes,
      });
    } catch (e) {
      print("Error loading product image: $e");
    }
  }

  // Load service images
  for (var service in filteredServices) {
    try {
      final ByteData data = await NetworkAssetBundle(Uri.parse(service['media'] != null && service['media'].isNotEmpty
          ? service['media'][0]['media_url']
          : 'https://via.placeholder.com/150'))
          .load("");
      final Uint8List bytes = data.buffer.asUint8List();

      itemList.add({
        'type': 'service',
        'name': service['servicename'],
        'r_price': service['r_price'],
        's_price': service['d_price'],
        'imageBytes': bytes,
      });
    } catch (e) {
      print("Error loading service image: $e");
    }
  }

  // Generate the PDF
  try {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Text(
                "Product & Service Catalog",
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 10),

            // **Products Section**
            if (filteredProducts.isNotEmpty) ...[
              pw.Text("Products", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Wrap(
                spacing: 10,
                runSpacing: 10,
                children: itemList
                    .where((item) => item['type'] == 'product')
                    .map((product) {
                  return _buildCatalogItem(product);
                }).toList(),
              ),
              pw.SizedBox(height: 15),
            ],

            // **Services Section**
            if (filteredServices.isNotEmpty) ...[
              pw.Text("Services", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Wrap(
                spacing: 10,
                runSpacing: 10,
                children: itemList
                    .where((item) => item['type'] == 'service')
                    .map((service) {
                  return _buildCatalogItem(service);
                }).toList(),
              ),
            ],
          ];
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File("${directory.path}/Catalog.pdf");
    await file.writeAsBytes(await pdf.save());

    // Close progress dialog
    Navigator.pop(context);

    // Open the generated PDF
    OpenFile.open(file.path);
  } catch (e) {
    Navigator.pop(context);
    print("Error exporting PDF: $e");
  }
}

// **Helper Function to Build Each Catalog Item**
pw.Widget _buildCatalogItem(Map<String, dynamic> item) {
  return pw.Container(
    width: 150,
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey, width: 1),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          height: 100,
          width: 140,
          child: pw.Image(
            pw.MemoryImage(item['imageBytes']),
            fit: pw.BoxFit.cover,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          item['name'],
          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          "₹${item['r_price']}  ₹${item['s_price']}",
          style: pw.TextStyle(fontSize: 10, color: item['type'] == 'product' ? PdfColors.green : PdfColors.red),
        ),
      ],
    ),
  );
}



