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
  final String? description; // Added description field
  final int? productCount; // Added productCount
  final int? serviceCount; // Added serviceCount

  Group({
    required this.id,
    required this.groupName,
    required this.image,
    required this.groupOrder,
    this.description,
    this.productCount,
    this.serviceCount,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as int,
      groupName: json['groupName'] as String,
      image: json['image'] as String? ?? 'https://placehold.co/600x400/2C2C2C/FFFFFF?text=No+Image', // Default image
      groupOrder: json['group_order'] as int? ?? 0, // Handle null
      description: json['description'] as String?, // Nullable
      productCount: json['product_count'] as int?, // Nullable
      serviceCount: json['service_count'] as int?, // Nullable
    );
  }

  Map<String, dynamic> toOrderMap(int order) {
    return {
      "groupId": id,
      "group_order": order,
    };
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
    String catalogText = "Check out our ${selectedTab.toLowerCase()} catalog:\n\n";

    final groups = selectedTab == 'Products' ? _filteredProducts : _filteredServices;

    for (var group in groups) {
      catalogText += "${group.groupName}\n"; // Assuming Group has a 'name' field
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
      Share.shareXFiles([XFile(file.path)], text: catalogText);
    } else {
      debugPrint("Failed to generate QR code image.");
    }
  }

  Future<void> generateCatalog(BuildContext context, List<Group> products, List<Group> services) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Center(
                child: pw.Text(
                  "${selectedTab} Catalog",
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Wrap(
                spacing: 10,
                runSpacing: 10,
                children: (selectedTab == 'Products' ? products : services).map((group) {
                  return pw.Container(
                    width: 200,
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey, width: 1),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          group.groupName ?? 'Unnamed',
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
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
      final file = File("${directory.path}/Catalog_${selectedTab}.pdf");
      await file.writeAsBytes(await pdf.save());

      OpenFile.open(file.path);
    } catch (e) {
      debugPrint("Error exporting PDF: $e");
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
                  onSelected: (value) {
                    if (value == 'share_qr') {
                      shareCatalog();
                    } else if (value == 'export') {
                      if (_filteredProducts.isNotEmpty || _filteredServices.isNotEmpty) {
                        generateCatalog(context, _filteredProducts, _filteredServices);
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
                ? const Center(child: CircularProgressIndicator())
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
