import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/ProductManagementPage.dart';
import 'package:savishclub_vendor/view/screens/ServiceManagementPage.dart';
import 'package:savishclub_vendor/view/screens/add_services.dart';
import 'package:savishclub_vendor/view/screens/addproducts_screen.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/listtab.dart';
import '../../widgets/morebutton.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';

import 'helper/hasInternetConnection.dart';

class NotchedCardShape extends RoundedRectangleBorder {

  final double notchRadius; // Half of the notch width

  final double notchDepth; // How deep the notch goes down
  const NotchedCardShape({

    super.borderRadius = BorderRadius.zero,

    super.side = BorderSide.none,

    this.notchRadius = 20.0, // Half of notch width (total width will be 40)

    this.notchDepth = 10.0, // Depth of the notch

  });
  @override

  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {

    final Path path = Path();

    final RRect outer = borderRadius.resolve(textDirection).toRRect(rect);



    final double centerX = rect.width / 2;

    final double notchWidth = notchRadius * 2;

    final double notchStartX = centerX - notchRadius;

    final double notchEndX = centerX + notchRadius;



// Start at top-left corner

    path.moveTo(outer.left + outer.tlRadius.x, outer.top);



// Top-left arc

    path.arcToPoint(

      Offset(outer.left, outer.top + outer.tlRadius.y),

      radius: outer.tlRadius,

      clockwise: false,

    );



// Left side

    path.lineTo(outer.left, outer.bottom - outer.blRadius.y);



// Bottom-left arc

    path.arcToPoint(

      Offset(outer.left + outer.blRadius.x, outer.bottom),

      radius: outer.blRadius,

      clockwise: false,

    );



// Bottom side

    path.lineTo(outer.right - outer.brRadius.x, outer.bottom);



// Bottom-right arc

    path.arcToPoint(

      Offset(outer.right, outer.bottom - outer.brRadius.y),

      radius: outer.brRadius,

      clockwise: false,

    );



// Right side

    path.lineTo(outer.right, outer.top + outer.trRadius.y);



// Top-right arc

    path.arcToPoint(

      Offset(outer.right - outer.trRadius.x, outer.top),

      radius: outer.trRadius,

      clockwise: false,

    );



// Top edge up to notch start

    path.lineTo(notchEndX, outer.top);



// Right vertical notch edge

    path.lineTo(notchEndX, outer.top + notchDepth);



// Curved bottom of notch

    path.quadraticBezierTo(

      centerX,

      outer.top + notchDepth , // middle control point for curve

      notchStartX,

      outer.top + notchDepth,

    );



// Left vertical notch edge

    path.lineTo(notchStartX, outer.top);



// Finish top edge to the starting point

    path.lineTo(outer.left + outer.tlRadius.x, outer.top);



    path.close();

    return path;

  }

  @override

  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {

    return getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  }

  @override

  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {

    if (side.style == BorderStyle.none) return;

    final Path path = getOuterPath(rect, textDirection: textDirection);

    canvas.drawPath(path, side.toPaint());

  }

  ShapeBorder scale(double t) {

    return NotchedCardShape(

      borderRadius: borderRadius * t,

      side: side.scale(t),

      notchRadius: notchRadius * t,

      notchDepth: notchDepth * t,

    );

  }

}

class Group {
  final int id;
  final String groupName;
  final String image;
  final int groupOrder;
  final String? description;
  final int? productCount;
  final int? serviceCount;
  final List<Item> products; // 👈 Add this

  Group({
    required this.id,
    required this.groupName,
    required this.image,
    required this.groupOrder,
    this.description,
    this.productCount,
    this.serviceCount,
    this.products = const [], // 👈 default empty list
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as int,
      groupName: json['groupName'] ?? 'Unnamed Group',
      image: json['image'] ?? 'https://placehold.co/600x400?text=No+Image',
      groupOrder: json['group_order'] ?? 0,
      description: json['description'],
      productCount: json['product_count'],
      serviceCount: json['service_count'],
      products: (json['products'] as List<dynamic>? ?? [])
          .map((itemJson) => Item.fromJson(itemJson))
          .toList(), // 👈 mapping product list
    );
  }
}

class ServiceGroup {
  final int id;
  final String groupName;
  final String image;
  final int groupOrder;
  final String? description;
  final int? serviceCount;
  final List<ServiceItemModel> services;

  ServiceGroup({
    required this.id,
    required this.groupName,
    required this.image,
    required this.groupOrder,
    this.description,
    this.serviceCount,
    this.services = const [],
  });

  factory ServiceGroup.fromJson(Map<String, dynamic> json) {
    return ServiceGroup(
      id: json['id'] as int,
      groupName: json['groupName'] ?? 'Unnamed Group',
      image: json['image'] ?? 'https://placehold.co/600x400?text=No+Image',
      groupOrder: json['group_order'] ?? 0,
      description: json['description'],
      serviceCount: json['service_count'],
      services: (json['services'] as List<dynamic>? ?? [])
          .map((itemJson) => ServiceItemModel.fromJson(itemJson))
          .toList(),
    );
  }
}

class ProductGroup {
  final int id;
  final String groupName;
  final String image;
  final String? icon; // Your JSON shows "" (empty string), which is fine for String?, or you can default to ''
  final String? description;
  final List<ProductItemModel> products; // This list holds the individual products within this group

  ProductGroup({
    required this.id,
    required this.groupName,
    required this.image,
    this.icon,
    this.description,
    required this.products,
  });

  // Factory constructor to create a Group instance from a JSON Map
  factory ProductGroup.fromJson(Map<String, dynamic> json) {
    // This part parses the 'products' array nested INSIDE each product group object
    final List<dynamic> productsJson = json['products'] as List? ?? []; // Get the 'products' array
    final List<ProductItemModel> products = productsJson
        .map((productJson) => ProductItemModel.fromJson(productJson as Map<String, dynamic>))
        .toList(); // Map each product JSON to a ProductItemModel

    return ProductGroup(
      id: json['id'] as int? ?? 0, // Maps to "id": 90
      groupName: json['groupName'] as String? ?? 'Unnamed Group', // Maps to "groupName": " Aromatherapy"
      image: json['image'] as String? ?? '', // Maps to "image": "https://..."
      icon: json['icon'] as String?, // Maps to "icon": "" (or null if it were null)
      description: json['description'] as String?, // Maps to "description": "Other aromatherapy products..."
      products: products, // Assign the parsed list of ProductItemModel
    );
  }
}



class Item {
  final int productId;
  final String name;
  final String image;
  final double rprice;
  final double sprice;

  Item({
    required this.productId,
    required this.name,
    required this.image,
    required this.rprice,
    required this.sprice,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      productId: json['product_id'],
      name: json['product'] ?? 'Unnamed',
      rprice: (json['rprice'] as num).toDouble(),
      sprice: (json['sprice'] as num).toDouble(),
      image: json['image'] ?? 'https://placehold.co/600x400?text=No+Image',
    );
  }
}


// --- And here are the adjusted ProductItemModel and ServiceItemModel for robustness ---
class ProductItemModel {
  final int productId;
  final String product;
  final String subheading;
  final double rprice;
  final double sprice;
  final String image;

  ProductItemModel({
    required this.productId,
    required this.product,
    required this.subheading,
    required this.rprice,
    required this.sprice,
    required this.image,
  });

  factory ProductItemModel.fromJson(Map<String, dynamic> json) {
    return ProductItemModel(
      productId: json['product_id'] as int? ?? 0, // Explicit cast and null check
      product: json['product'] as String? ?? 'No Name', // Explicit cast and null check
      subheading: json['subheading'] as String? ?? '',
      rprice: (json['rprice'] as num?)?.toDouble() ?? 0.0, // Handle potential null num
      sprice: (json['sprice'] as num?)?.toDouble() ?? 0.0, // Handle potential null num
      image: json['image'] as String? ?? '', // Explicit cast and null check
    );
  }
}

class ServiceItemModel {
  final int serviceId;
  final String servicename;
  final double rPrice;
  final double dPrice;
  final String image;

  ServiceItemModel({
    required this.serviceId,
    required this.servicename,
    required this.rPrice,
    required this.dPrice,
    required this.image,
  });

  factory ServiceItemModel.fromJson(Map<String, dynamic> json) {
    return ServiceItemModel(
      serviceId: json['service_id'] as int? ?? 0, // Explicit cast and null check
      servicename: json['servicename'] as String? ?? 'No Service Name', // Explicit cast and null check
      rPrice: (json['r_price'] as num?)?.toDouble() ?? 0.0, // Handle potential null num
      dPrice: (json['d_price'] as num?)?.toDouble() ?? 0.0, // Handle potential null num
      image: json['image'] as String? ?? '', // Explicit cast and null check
    );
  }
}


class CombinedGroup {
  final String groupName;
  final String? description;
  final String? image;
  final List<ProductItemModel> products;
  final List<ServiceItemModel> services;

  CombinedGroup({
    required this.groupName,
    this.description,
    this.image,
    this.products = const [],
    this.services = const [],
  });
}


class VendorDetails {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String businessphone;
  final String businessname;
  final String tagline;
  final String address;
  final String location;
  final String city;
  final String state;
  final String country;
  final String latitude;
  final String longitude;
  final String logo;
  final String image; // This is the main vendor image, not the logo
  final String rating;
  final int providesDelivery;
  final String deliveryCharge;
  final String minimumPurchaseValue;
  final String opentime;
  final String closetime;
  final String holiday;
  final String closedDays;
  final String category;
  final String subcategory;
  final String url;
  final String content1; // Vendor description or "About Us" content

  VendorDetails({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.businessphone,
    required this.businessname,
    required this.tagline,
    required this.address,
    required this.location,
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.logo,
    required this.image,
    required this.rating,
    required this.providesDelivery,
    required this.deliveryCharge,
    required this.minimumPurchaseValue,
    required this.opentime,
    required this.closetime,
    required this.holiday,
    required this.closedDays,
    required this.category,
    required this.subcategory,
    required this.url,
    required this.content1,
  });

  factory VendorDetails.fromJson(Map<String, dynamic> json) {
    return VendorDetails(
      id: json['id'] as int? ?? 0, // Provide default value for int
      name: json['name'] as String? ?? 'N/A',
      email: json['email'] as String? ?? 'N/A',
      phone: json['phone'] as String? ?? 'N/A',
      businessphone: json['businessphone'] as String? ?? 'N/A',
      businessname: json['businessname'] as String? ?? 'N/A',
      tagline: json['tagline'] as String? ?? 'N/A',
      address: json['address'] as String? ?? 'N/A',
      location: json['location'] as String? ?? 'N/A',
      city: json['city'] as String? ?? 'N/A',
      state: json['state'] as String? ?? 'N/A',
      country: json['country'] as String? ?? 'N/A',
      latitude: json['latitude'] as String? ?? '0.0',
      longitude: json['longitude'] as String? ?? '0.0',
      logo: json['logo'] as String? ?? 'https://placehold.co/150x150?text=No+Logo', // Default placeholder
      image: json['image'] as String? ?? 'https://placehold.co/400x200?text=No+Image', // Default placeholder
      rating: json['rating'] as String? ?? '0.0',
      providesDelivery: json['providesDelivery'] as int? ?? 0,
      deliveryCharge: json['deliveryCharge'] as String? ?? '0.00',
      minimumPurchaseValue: json['minimumPurchaseValue'] as String? ?? '0.00',
      opentime: json['opentime'] as String? ?? 'N/A',
      closetime: json['closetime'] as String? ?? 'N/A',
      holiday: json['holiday'] as String? ?? 'N/A',
      closedDays: json['closedDays'] as String? ?? 'N/A',
      category: json['category'] as String? ?? 'N/A',
      subcategory: json['subcategory'] as String? ?? 'N/A',
      url: json['url'] as String? ?? 'N/A',
      content1: json['content1'] as String? ?? 'No description available.',
    );
  }
}


class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> with SingleTickerProviderStateMixin { // Added SingleTickerProviderStateMixin
  late TabController _tabController; // Declare TabController
  List<Group> productGroups = []; // Changed to List<Group>
  List<Group> serviceGroups = []; // Changed to List<Group>
  String selectedTab = 'Products';
  bool isLoading = false;
  List<Group> get _filteredProducts => productGroups;
  List<Group> get _filteredServices => serviceGroups;


  VendorDetails? _vendorDetails;
  List<ProductGroup> _productGroups = []; // Declare as a List of ProductGroup
  List<ServiceGroup> _serviceGroups = [];


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // Initialize TabController for 2 tabs
    _tabController.addListener(() {
      setState(() {
        selectedTab = _tabController.index == 0 ? 'Products' : 'Services';
      });
    });
    _fetchGroups();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchGroups() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _fetchGroups();
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    setState(() => isLoading = true);
    final productUrl = Uri.parse('https://www.savieshclub.com/restapi/vendor/getProductGroupsByVendor.php?vendorid=${vendorId}');
    final serviceUrl = Uri.parse('https://www.savieshclub.com/restapi/vendor/getServiceGroupsByVendor.php?vendorid=${vendorId}');
    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    try {
      final productResponse = await http.get(productUrl,headers: headers);
      final serviceResponse = await http.get(serviceUrl,headers: headers);

      if (productResponse.statusCode == 200) {
        final productData = json.decode(productResponse.body)['data'] ?? [];
        productGroups = (productData as List).map((json) => Group.fromJson(json)).toList(); // Cast to List
      }
      if (serviceResponse.statusCode == 200) {
        final serviceData = json.decode(serviceResponse.body)['data'] ?? [];
        serviceGroups = (serviceData as List).map((json) => Group.fromJson(json)).toList(); // Cast to List
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
    }
    setState(() => isLoading = false);
  }

  Future<void> _updateGroupOrder(List<Group> groups, String type) async { // Changed to List<Group>

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _updateGroupOrder(groups, type);
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = type == 'Products'
        ? 'https://www.savieshclub.com/restapi/vendor/updateProductGroupOrder.php'
        : 'https://www.savieshclub.com/restapi/vendor/updateServiceGroupOrder.php';

    final body = jsonEncode({
      'vendorid': vendorId,
      'groups': List.generate(groups.length, (index) => {
        'groupId': groups[index].id, // Access id from Group object
        'group_order': index + 1,
      })
    });

    try {
      final response = await http.post(Uri.parse(url), body: body, headers: {
        'Content-Type': 'application/json',
      });
      if (response.statusCode == 200) {
        debugPrint('Order update successful for $type: ${response.body}');
      } else {
        debugPrint('Order update failed for $type: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Order update error for $type: $e');
    }
  }

  Future<void> shareCatalog() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                shareCatalog();
              },
            ),
          ),
        );
      }
      return;
    }

    String catalogText = "Check out our ${selectedTab.toLowerCase()} catalog:\n\n";

    final groups = selectedTab == 'Products' ? _filteredProducts : _filteredServices;

    for (var group in groups) {
      catalogText += "${group.groupName}\n"; // Assuming Group has a 'name' field
    }

    catalogText += "\nView more here: https://www.savieshclub.com/catalog";

    final qrData = "https://www.savieshclub.com/catalog";
    final directory = await getTemporaryDirectory();
    final qrFileName = 'qr_code_${DateTime.now().millisecondsSinceEpoch}.png'; // Unique filename
    final qrFilePath = '${directory.path}/$qrFileName';
    final file = File(qrFilePath);

    debugPrint("Attempting to generate QR code for: $qrData");
    debugPrint("Saving QR code to: $qrFilePath");

    try {
      final qrPainter = QrPainter(
        data: qrData,
        version: QrVersions.auto,
        gapless: false,
        color: Colors.black, // Explicitly set QR foreground color
        emptyColor: Colors.white, // Explicitly set QR background color to white
      );

      final picData = await qrPainter.toImageData(800, format: ImageByteFormat.png); // Increased resolution further

      if (picData != null) {
        final buffer = picData.buffer.asUint8List();
        await file.writeAsBytes(buffer);
        debugPrint("QR code image generated successfully at: ${file.path}");

        // --- File Verification after writing ---
        if (await file.exists()) {
          debugPrint("File exists after writing.");
          final fileSize = await file.length();
          debugPrint("File size: $fileSize bytes.");
          if (fileSize == 0) {
            debugPrint("WARNING: QR code file size is 0 bytes! Image data might be empty or corrupted.");
            if (mounted) { // Check if the widget is still mounted before showing SnackBar
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Generated QR code file is empty.")),
              );
            }
            return; // Stop here if file is empty
          }
        } else {
          debugPrint("ERROR: File does NOT exist after writing to ${file.path}");
          if (mounted) { // Check if the widget is still mounted before showing SnackBar
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Failed to write QR code file to disk.")),
            );
          }
          return; // Stop here if file doesn't exist
        }
        // --- End of File Verification ---

        // Attempt to share
        await Share.shareXFiles([XFile(file.path, mimeType: 'image/png')], text: catalogText);
        debugPrint("Share dialog initiated with QR code and text.");

        // Optional: Delete the temporary file after sharing to clean up
        // Consider if you want to delete immediately or after some time.
        // If the user selects WhatsApp and then goes back without sending,
        // the file might be deleted before they can try again.
        // await file.delete();
        // debugPrint("Temporary QR code file deleted.");

      } else {
        debugPrint("Failed to generate QR code image: picData is null.");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to generate QR code image.")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error during QR code generation or sharing: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error sharing catalog: $e")),
        );
      }
    }
  }

  Future<void> generateCatalog(
      BuildContext context,
      List<ProductGroup> productGroups, // Changed from List<Group> to List<ProductGroup>
      List<ServiceGroup> serviceGroups,
      ) async {


    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                generateCatalog(context, productGroups, serviceGroups);
              },
            ),
          ),
        );
      }
      return;
    }

    try {
      if (_vendorDetails == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Vendor details are missing.")),
          );
        }
        return;
      }

      final pdf = pw.Document();

      // --- Load Fonts and Placeholder Image ---
      final fontData = await rootBundle.load("assets/fonts/Inter-Regular.ttf");
      final ttf = pw.Font.ttf(fontData);

      final boldFontData = await rootBundle.load("assets/fonts/Inter-Bold.ttf");
      final ttfBold = pw.Font.ttf(boldFontData);

      final ByteData placeholderByteData = await rootBundle.load('assets/images/noproduct.png');
      final pw.MemoryImage defaultPlaceholderImage = pw.MemoryImage(placeholderByteData.buffer.asUint8List());

      // --- Define PDF Colors ---
      final PdfColor primaryColor = PdfColor.fromHex('B27B2B');
      final PdfColor accentColor = PdfColor.fromHex('FFEC8A');
      final PdfColor textColor = PdfColor.fromHex('101010');
      final PdfColor lightGrey = PdfColor.fromHex('F6F6F6');
      final PdfColor mediumGrey = PdfColor.fromHex('666666');

      // --- Fetch and Cache Vendor Logo ---
      pw.MemoryImage? vendorLogo;
      if (_vendorDetails!.logo.isNotEmpty) {
        try {
          final logoBytes = await _fetchImageBytes(_vendorDetails!.logo);
          vendorLogo = pw.MemoryImage(logoBytes);
        } catch (e) {
          debugPrint('Failed to load vendor logo: $e');
          vendorLogo = defaultPlaceholderImage;
        }
      } else {
        vendorLogo = defaultPlaceholderImage;
      }

      final Map<String, CombinedGroup> groupMap = {};
      final Map<String, pw.MemoryImage> imageCache = {};

      Future<pw.MemoryImage> fetchAndCacheImage(String url) async {
        if (imageCache.containsKey(url)) {
          return imageCache[url]!;
        }
        try {
          final bytes = await _fetchImageBytes(url);
          final img = pw.MemoryImage(bytes);
          imageCache[url] = img;
          return img;
        } catch (_) {
          return defaultPlaceholderImage;
        }
      }

      // --- Process Product Groups ---
      for (var group in productGroups) { // Iterating over List<ProductGroup>
        groupMap[group.groupName.trim()] = CombinedGroup(
          groupName: group.groupName.trim(),
          description: group.description,
          image: group.image,
          products: group.products.map((item) => ProductItemModel(
            productId: item.productId,
            product: item.product, // FIX: Changed 'item.name' to 'item.product'
            subheading: item.subheading, // Ensure subheading is correctly mapped
            rprice: item.rprice,
            sprice: item.sprice,
            image: item.image,
          )).toList(),
          services: [], // Products group don't have services initially
        );
        for (var item in group.products) {
          if (item.image.isNotEmpty) { // Simplified check since image is String (non-nullable)
            await fetchAndCacheImage(item.image);
          }
        }
      }

      // --- Process Service Groups ---
      for (var serviceGroup in serviceGroups) { // Iterating over List<ServiceGroup>
        final key = serviceGroup.groupName.trim();
        if (groupMap.containsKey(key)) {
          // If a product group with the same name exists, combine them
          groupMap[key] = CombinedGroup(
            groupName: key,
            description: serviceGroup.description ?? groupMap[key]!.description,
            image: serviceGroup.image ?? groupMap[key]!.image,
            products: groupMap[key]!.products, // Keep existing products
            services: serviceGroup.services, // Add services from this service group
          );
        } else {
          // If no product group with this name, create a new combined group for services
          groupMap[key] = CombinedGroup(
            groupName: key,
            description: serviceGroup.description,
            image: serviceGroup.image,
            products: [], // No products for this group initially
            services: serviceGroup.services,
          );
        }

        for (var item in serviceGroup.services) {
          if (item.image.isNotEmpty) { // Simplified check since image is String (non-nullable)
            await fetchAndCacheImage(item.image);
          }
        }
      }

      // --- Build PDF (rest of your code remains largely the same) ---
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(36),
          build: (pw.Context context) {
            final List<pw.Widget> pageContent = [];

            // Header
            pageContent.add(
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 20, horizontal: 25),
                decoration: pw.BoxDecoration(
                  color: lightGrey,
                  borderRadius: pw.BorderRadius.circular(12),
                  border: pw.Border.all(color: primaryColor, width: 1.5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    if (vendorLogo != null)
                      pw.Container(
                        height: 80,
                        width: 80,
                        decoration: pw.BoxDecoration(
                          image: pw.DecorationImage(image: vendorLogo!, fit: pw.BoxFit.contain),
                          shape: pw.BoxShape.circle,
                          border: pw.Border.all(color: primaryColor, width: 2),
                        ),
                      ),
                    pw.SizedBox(height: 15),
                    pw.Text(
                      _vendorDetails?.name.toUpperCase() ?? '', // .name is non-nullable after fromJson
                      style: pw.TextStyle(font: ttfBold, fontSize: 32, color: textColor),
                      textAlign: pw.TextAlign.center,
                    ),
                    if (_vendorDetails?.tagline.isNotEmpty ?? false) // .tagline is non-nullable after fromJson
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 5),
                        child: pw.Text(
                          _vendorDetails!.tagline, // Use direct access now that it's checked
                          style: pw.TextStyle(font: ttf, fontSize: 16, color: primaryColor),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                    pw.SizedBox(height: 20),
                    pw.Divider(color: primaryColor.shade(0.2), thickness: 0.5),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                      children: [
                        // Ensure _buildContactInfo handles non-nullable strings
                        _buildContactInfo('Address', _vendorDetails!.address, ttf, ttfBold, textColor, mediumGrey),
                        _buildContactInfo('Phone', _vendorDetails!.phone, ttf, ttfBold, textColor, mediumGrey),
                        _buildContactInfo('Email', _vendorDetails!.email, ttf, ttfBold, textColor, mediumGrey),
                      ],
                    ),
                  ],
                ),
              ),
            );

            pageContent.add(pw.SizedBox(height: 30));

            // Groups
            for (var group in groupMap.values) {
              pageContent.add(
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Divider(color: primaryColor, thickness: 1.5),
                    pw.SizedBox(height: 15),
                    pw.Text(
                      group.groupName,
                      style: pw.TextStyle(font: ttfBold, fontSize: 24, color: textColor),
                    ),
                    if (group.description?.isNotEmpty ?? false)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 5),
                        child: pw.Text(
                          group.description!.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''),
                          style: pw.TextStyle(font: ttf, fontSize: 11, color: mediumGrey),
                        ),
                      ),
                    pw.SizedBox(height: 20),

                    if (group.products.isNotEmpty) ...[
                      pw.Text('Products', style: pw.TextStyle(font: ttfBold, fontSize: 16, color: primaryColor)),
                      pw.SizedBox(height: 10),
                      pw.GridView(
                        crossAxisCount: 3,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        children: group.products.map((item) {
                          return _buildProductItemBox(
                            item.product,
                            item.subheading,
                            item.sprice,
                            item.rprice,
                            imageCache[item.image] ?? defaultPlaceholderImage, // Simplified image access
                            ttf, ttfBold, textColor, primaryColor, mediumGrey,
                          );
                        }).toList(),
                      ),
                      if (group.services.isNotEmpty) pw.SizedBox(height: 25),
                    ],

                    if (group.services.isNotEmpty) ...[
                      pw.Text('Services', style: pw.TextStyle(font: ttfBold, fontSize: 16, color: primaryColor)),
                      pw.SizedBox(height: 10),
                      pw.GridView(
                        crossAxisCount: 3,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        children: group.services.map((item) {
                          return _buildServiceItemBox(
                            item.servicename,
                            item.dPrice,
                            item.rPrice,
                            imageCache[item.image] ?? defaultPlaceholderImage, // Simplified image access
                            ttf, ttfBold, textColor, primaryColor, mediumGrey,
                          );
                        }).toList(),
                      ),
                    ],

                    pw.SizedBox(height: 30),
                  ],
                ),
              );
            }

            // Footer
            pageContent.add(
              pw.Container(
                alignment: pw.Alignment.centerRight,
                margin: const pw.EdgeInsets.only(top: 20),
                child: pw.Column(
                  children: [
                    pw.Divider(color: primaryColor, thickness: 1),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      '© ${DateTime.now().year} ${_vendorDetails?.name ?? 'Vendor'}. All rights reserved.',
                      style: pw.TextStyle(font: ttf, fontSize: 9, color: mediumGrey),
                    ),
                  ],
                ),
              ),
            );

            return pageContent;
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final fileName = "Catalog_${_vendorDetails?.name.replaceAll(' ', '_') ?? 'UnknownVendor'}.pdf";
      final file = File("${directory.path}/$fileName");
      await file.writeAsBytes(await pdf.save());

      debugPrint("✅ PDF saved to: ${file.path}");
      if (context.mounted) {
        OpenFile.open(file.path);
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error exporting PDF: $e");
      debugPrint("Stacktrace:\n$stackTrace");

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error exporting catalog: $e")),
        );
      }
    }
  }

// --- Placeholder for your helper functions (ensure they are defined) ---
// You need to define these functions in your _GroupsPageState or a helper file
  pw.Widget _buildContactInfo(String label, String value, pw.Font ttf, pw.Font ttfBold, PdfColor textColor, PdfColor mediumGrey) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: ttfBold, fontSize: 12, color: mediumGrey),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          value,
          style: pw.TextStyle(font: ttf, fontSize: 11, color: textColor),
        ),
      ],
    );
  }

  pw.Widget _buildProductItemBox(
      String productName, String subheading, double sprice, double rprice,
      pw.MemoryImage image, pw.Font ttf, pw.Font ttfBold,
      PdfColor textColor, PdfColor primaryColor, PdfColor mediumGrey) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: primaryColor.shade(0.3), width: 0.5),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColor.fromHex('FFFFFF'),
        boxShadow: [
          pw.BoxShadow(
            color: PdfColor.fromHex('000000BF'),
            offset: const PdfPoint(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      padding: const pw.EdgeInsets.all(10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
            child: pw.Container(
              height: 70,
              width: 70,
              child: pw.Image(image, fit: pw.BoxFit.contain),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            productName,
            style: pw.TextStyle(font: ttfBold, fontSize: 12, color: textColor),
            maxLines: 2,
            overflow: pw.TextOverflow.clip,
          ),
          if (subheading.isNotEmpty)
            pw.Text(
              subheading,
              style: pw.TextStyle(font: ttf, fontSize: 9, color: mediumGrey),
            ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '\$${sprice.toStringAsFixed(2)}',
                style: pw.TextStyle(font: ttfBold, fontSize: 11, color: primaryColor),
              ),
              if (rprice > sprice)
                pw.Text(
                  '\$${rprice.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 9,
                    color: mediumGrey,
                    decoration: pw.TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildServiceItemBox(
      String serviceName, double dPrice, double rPrice,
      pw.MemoryImage image, pw.Font ttf, pw.Font ttfBold,
      PdfColor textColor, PdfColor primaryColor, PdfColor mediumGrey) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: primaryColor.shade(0.3), width: 0.5),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColor.fromHex('FFFFFF'),
        boxShadow: [
          pw.BoxShadow(
            color: PdfColor.fromHex('000000BF'),
            offset: const PdfPoint(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      padding: const pw.EdgeInsets.all(10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
            child: pw.Container(
              height: 70,
              width: 70,
              child: pw.Image(image, fit: pw.BoxFit.contain),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            serviceName,
            style: pw.TextStyle(font: ttfBold, fontSize: 12, color: textColor),
            maxLines: 2,
            overflow: pw.TextOverflow.clip,
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '\$${dPrice.toStringAsFixed(2)}',
                style: pw.TextStyle(font: ttfBold, fontSize: 11, color: primaryColor),
              ),
              if (rPrice > dPrice)
                pw.Text(
                  '\$${rPrice.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 9,
                    color: mediumGrey,
                    decoration: pw.TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

// --- Helper Widgets for PDF Items ---

  // pw.Widget _buildContactInfo(String label, String value, pw.Font font, pw.Font boldFont, PdfColor textColor, PdfColor detailColor) {
  //   return pw.Column(
  //     crossAxisAlignment: pw.CrossAxisAlignment.start,
  //     children: [
  //       pw.Text('$label:', style: pw.TextStyle(font: boldFont, fontSize: 12, color: textColor)),
  //       pw.Text(value, style: pw.TextStyle(font: font, fontSize: 10, color: detailColor)),
  //     ],
  //   );
  // }
  //
  // pw.Widget _buildProductItemBox(
  //     String title,
  //     String subheading,
  //     double sellingPrice,
  //     double regularPrice,
  //     pw.MemoryImage image,
  //     pw.Font font, pw.Font boldFont, PdfColor textColor, PdfColor primaryColor, PdfColor mediumGrey) {
  //   return pw.Container(
  //     width: 160, // Adjusted width for better spacing in 3 columns
  //     padding: const pw.EdgeInsets.all(8),
  //     decoration: pw.BoxDecoration(
  //       color: PdfColors.white,
  //       border: pw.Border.all(color: PdfColors.grey200, width: 0.5),
  //       borderRadius: pw.BorderRadius.circular(8),
  //       boxShadow: [
  //         pw.BoxShadow(
  //           color: PdfColors.grey300,
  //           offset: const PdfPoint(0, 2),
  //           blurRadius: 4,
  //         ),
  //       ],
  //     ),
  //     child: pw.Column(
  //       crossAxisAlignment: pw.CrossAxisAlignment.start,
  //       children: [
  //         pw.ClipRRect(
  //           horizontalRadius: 6,
  //           verticalRadius: 6,
  //           child: pw.Container(
  //             height: 90, // Fixed height for images
  //             width: double.infinity,
  //             color: PdfColors.grey100, // Background for images
  //             child: pw.Image(image, fit: pw.BoxFit.cover),
  //           ),
  //         ),
  //         pw.SizedBox(height: 8),
  //         pw.Text(
  //           title,
  //           style: pw.TextStyle(font: boldFont, fontSize: 12, color: textColor),
  //         ),
  //         if (subheading.isNotEmpty)
  //           pw.Text(
  //             subheading,
  //             style: pw.TextStyle(font: font, fontSize: 9, color: mediumGrey),
  //           ),
  //         pw.SizedBox(height: 5),
  //         pw.Row(
  //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //           children: [
  //             pw.Text(
  //               '₹${sellingPrice.toStringAsFixed(2)}',
  //               style: pw.TextStyle(font: boldFont, fontSize: 13, color: primaryColor),
  //             ),
  //             if (regularPrice > sellingPrice)
  //               pw.Text(
  //                 '₹${regularPrice.toStringAsFixed(2)}',
  //                 style: pw.TextStyle(
  //                   font: font,
  //                   fontSize: 10,
  //                   color: PdfColors.grey600,
  //                   decoration: pw.TextDecoration.lineThrough,
  //                 ),
  //               ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }
  //
  // pw.Widget _buildServiceItemBox(
  //     String title,
  //     double discountedPrice,
  //     double regularPrice,
  //     pw.MemoryImage image,
  //     pw.Font font, pw.Font boldFont, PdfColor textColor, PdfColor primaryColor, PdfColor mediumGrey) {
  //   return pw.Container(
  //     width: 160,
  //     padding: const pw.EdgeInsets.all(8),
  //     decoration: pw.BoxDecoration(
  //       color: PdfColors.white,
  //       border: pw.Border.all(color: PdfColors.grey200, width: 0.5),
  //       borderRadius: pw.BorderRadius.circular(8),
  //       boxShadow: [
  //         pw.BoxShadow(
  //           color: PdfColors.grey300,
  //           offset: const PdfPoint(0, 2),
  //           blurRadius: 4,
  //         ),
  //       ],
  //     ),
  //     child: pw.Column(
  //       crossAxisAlignment: pw.CrossAxisAlignment.start,
  //       children: [
  //         pw.ClipRRect(
  //           horizontalRadius: 6,
  //           verticalRadius: 6,
  //           child: pw.Container(
  //             height: 90,
  //             width: double.infinity,
  //             color: PdfColors.grey100,
  //             child: pw.Image(image, fit: pw.BoxFit.cover),
  //           ),
  //         ),
  //         pw.SizedBox(height: 8),
  //         pw.Text(
  //           title,
  //           style: pw.TextStyle(font: boldFont, fontSize: 12, color: textColor),
  //
  //         ),
  //         pw.SizedBox(height: 5),
  //         pw.Row(
  //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //           children: [
  //             pw.Text(
  //               '₹${discountedPrice.toStringAsFixed(2)}',
  //               style: pw.TextStyle(font: boldFont, fontSize: 13, color: primaryColor),
  //             ),
  //             if (regularPrice > discountedPrice)
  //               pw.Text(
  //                 '₹${regularPrice.toStringAsFixed(2)}',
  //                 style: pw.TextStyle(
  //                   font: font,
  //                   fontSize: 10,
  //                   color: PdfColors.grey600,
  //                   decoration: pw.TextDecoration.lineThrough,
  //                 ),
  //               ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Future<void> fetchVendorDetails() async {


    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchVendorDetails();
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = Uri.parse('https://www.savieshclub.com/restapi/home/vendorDetails.php?vendor_id=$vendorId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        debugPrint("✅ Raw Response Body:");
        debugPrint(response.body); // Keep logging for raw response

        final data = json.decode(response.body);

        if (data == null || !data.containsKey('data')) {
          debugPrint("❌ JSON response does not contain 'data' key.");
          // Consider setting _vendorDetails, _productGroups, _serviceGroups to empty/null here
          return;
        }

        final topLevelData = data['data'] as Map<String, dynamic>; // Explicit cast

        // Parse Vendor Details
        if (topLevelData.containsKey('vendor_details')) {
          final vendorJson = topLevelData['vendor_details'] as Map<String, dynamic>;
          _vendorDetails = VendorDetails.fromJson(vendorJson);
          debugPrint("✅ Vendor details populated successfully.");
        } else {
          debugPrint("❌ 'data' does not contain 'vendor_details' key.");
          _vendorDetails = null; // Clear if not found
        }

        // Parse Product Groups
        if (topLevelData.containsKey('product_groups')) {
          final List<dynamic> productGroupsJson = topLevelData['product_groups'] as List;
          // Use setState if these are state variables
          // setState(() {
          _productGroups = productGroupsJson
              .map((groupJson) => ProductGroup.fromJson(groupJson as Map<String, dynamic>))
              .toList();
          // });
          debugPrint("✅ Product groups populated: ${_productGroups.length} groups found.");
        } else {
          debugPrint("❌ 'data' does not contain 'product_groups' key.");
          // setState(() { _productGroups = []; }); // Clear if not found
          _productGroups = [];
        }

        // Parse Service Groups
        if (topLevelData.containsKey('service_groups')) {
          final List<dynamic> serviceGroupsJson = topLevelData['service_groups'] as List;
          // Use setState if these are state variables
          // setState(() {
          _serviceGroups = serviceGroupsJson
              .map((groupJson) => ServiceGroup.fromJson(groupJson as Map<String, dynamic>))
              .toList();
          // });
          debugPrint("✅ Service groups populated: ${_serviceGroups.length} groups found.");
        } else {
          debugPrint("❌ 'data' does not contain 'service_groups' key.");
          // setState(() { _serviceGroups = []; }); // Clear if not found
          _serviceGroups = [];
        }

        // Note: If this fetchVendorDetails is called from a StatefulWidget,
        // you MUST wrap the assignments to _vendorDetails, _productGroups, and _serviceGroups
        // inside a setState() call for the UI to rebuild and reflect the new data.
        // E.g.,
        // setState(() {
        //   _vendorDetails = VendorDetails.fromJson(vendorJson);
        //   _productGroups = productGroupsJson.map(...).toList();
        //   _serviceGroups = serviceGroupsJson.map(...).toList();
        // });


      } else {
        debugPrint("❌ Failed to load vendor details. Status code: ${response.statusCode}");
        // Clear data on failure
        // setState(() {
        _vendorDetails = null;
        _productGroups = [];
        _serviceGroups = [];
        // });
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error fetching vendor details: $e");
      debugPrint("Stacktrace:\n$stackTrace");
      // Clear data on error
      // setState(() {
      _vendorDetails = null;
      _productGroups = [];
      _serviceGroups = [];
      // });
    }
  }

  Future<Uint8List> _fetchImageBytes(String imageUrl) async {

    if (!await hasInternetConnection()) {
      throw Exception("No internet connection");
    }

    final response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception("Failed to load image from $imageUrl");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.charcoal,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 60,),
          Padding(
            padding: const EdgeInsets.only(left: 18.0, right: 18),
            child: Row(
              children: [
                BackButtonWidget(),
                const Spacer(),
                MorebuttonWidget(
                  onSelected: (value) async {
                    if (value == 'share_qr') {
                      shareCatalog();
                    } else if (value == 'export') {
                      if (_filteredProducts.isNotEmpty || _filteredServices.isNotEmpty) {
                        await fetchVendorDetails();

                        // 🔁 Convert List<Group> to List<ServiceGroup>
                        List<ServiceGroup> convertedServiceGroups = _filteredServices.map((group) {
                          return ServiceGroup(
                            id: group.id,
                            groupName: group.groupName,
                            image: group.image,
                            groupOrder: group.groupOrder,
                            description: group.description,
                            serviceCount: group.products.length,
                            services: group.products.map((product) => ServiceItemModel(
                              serviceId: product.productId,
                              servicename: product.name,
                              rPrice: product.rprice.toDouble(),
                              dPrice: product.sprice.toDouble(),
                              image: product.image,
                            )).toList(),
                          );
                        }).toList();

                        // ✅ Use converted services
                        generateCatalog(context, _productGroups, _serviceGroups );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("No products or services to export!")),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: 10,),

          ListTab(
            tabController: _tabController,
            tabs: const ['Products', 'Services'],
          ),


          Expanded(
            child: isLoading
                ?  Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
                : TabBarView(
              controller: _tabController,
              children: [
                // Products Tab Content
                productGroups.isEmpty
                    ?  EmptyStateWidget(
                  imagePath: 'assets/images/noproduct.png',
                  message: 'No products added yet.',
                )
                    : ReorderableListView(
                  padding: const EdgeInsets.all(12),
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex--;
                    final moved = productGroups.removeAt(oldIndex);
                    productGroups.insert(newIndex, moved);
                    setState(() {});
                    _updateGroupOrder(productGroups, 'Products');
                  },
                  children: [
                    for (final group in productGroups)
                      _buildGroupCard(context, group, 'Products'),
                  ],
                ),

                // Services Tab Content
                serviceGroups.isEmpty
                    ?  EmptyStateWidget(
                  imagePath: 'assets/images/noproduct.png',
                  message: 'No services added yet.',
                )
                    : ReorderableListView(
                  padding: const EdgeInsets.all(12),
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex--;
                    final moved = serviceGroups.removeAt(oldIndex);
                    serviceGroups.insert(newIndex, moved);
                    setState(() {});
                    _updateGroupOrder(serviceGroups, 'Services');
                  },
                  children: [
                    for (final group in serviceGroups)
                      _buildGroupCard(context, group, 'Services'),
                  ],
                ),
              ],
            ),

          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [
              Colors.white.withAlpha(153),
              const Color(0x19676767),
            ],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3F000000),
              blurRadius: 4,
              offset: Offset(0, -2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: GestureDetector(
            onTap: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              String? vendorId = prefs.getString('vendor_id');

              if (vendorId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vendor ID not found. Please log in.')),
                );
                return;
              }

              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => selectedTab == 'Products'
                      ? AddProductsScreen()
                      : AddServicesScreen(),
                ),
              );

              if (result == true) {
                _fetchGroups();
              }
            },
            child: Container(
              height: 49,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFB27B2B),
                    Color(0xFFFFEC8A),
                    Color(0xFFB37C2C),
                  ],
                ),
              ),
              child: FittedBox(
                child: Text(
                  selectedTab == 'Products' ? 'Add Product' : 'Add Service',
                  style: const TextStyle(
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
      ),
    );
  }

  Widget _buildGroupCard(BuildContext context, Group group, String type) {
    return InkWell(
      key: ValueKey('${group.id}_$type'), // Use group.id directly
      onTap: () async {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String? vendorId = prefs.getString('vendor_id');

        if (vendorId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vendor ID not found. Cannot navigate.')),
          );
          return;
        }

        if (type == 'Products') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductManagementPage(vendorId: vendorId, groupId: group.id),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ServiceManagementPage(vendorId: vendorId, groupId: group.id),
            ),
          );
        }
      },
      child: Card(
        color: AppColors.charcoalDark,
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        shape: NotchedCardShape(
          borderRadius: BorderRadius.circular(15.0),

          side: BorderSide(color: AppColors.yellowHead, width: 2.0),

          notchRadius: 20.0,
          notchDepth: 10.0, // Use notchInnerCornerRadius
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.groupName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                group.description ?? 'No description available.',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    type == 'Products'
                        ? '${group.productCount ?? 0}+ products'
                        : '${group.serviceCount ?? 0}+ services',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black54,
                          border: Border.all(color: AppColors.charcoalDark, width: 2),
                        ),
                        child: const Center(
                          child: Icon(Icons.fitness_center, size: 18, color: Colors.white),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-10, 0),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey,
                            border: Border.all(color: AppColors.charcoalDark, width: 2),
                          ),
                          child: const Center(
                            child: Icon(Icons.person, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-20, 0),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey,
                            border: Border.all(color: AppColors.charcoalDark, width: 2),
                          ),
                          child: const Center(
                            child: Icon(Icons.group, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-30, 0),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Center(
                            child: Icon(Icons.add, size: 18, color: AppColors.charcoalDark),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

}
