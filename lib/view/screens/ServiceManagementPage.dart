import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:savishclub_vendor/widgets/coloors.dart';
import 'package:savishclub_vendor/view/screens/add_services.dart';

import '../../widgets/backbutton.dart';
import '../../widgets/listtab.dart';
import '../../widgets/sechbutton.dart';

// --- Service Model ---
// This model helps parse the JSON response from the API for services
class Service {
  final int id;
  final String serviceName;
  final String subheading;
  final String image;
  int stock; // Can be updated
  String approvalStatus; // Can be updated
  String? approvalRemarks; // New: Nullable field for rejection reason
  int serviceOrder; // Can be updated
  final int merchantId;
  final int groupId;
  final double price; // Selling price (d_price in API)
  final double rprice; // Regular price (r_price in API)

  Service({
    required this.id,
    required this.serviceName,
    required this.subheading,
    required this.image,
    required this.stock,
    required this.approvalStatus,
    this.approvalRemarks, // Made nullable
    required this.serviceOrder,
    required this.merchantId,
    required this.groupId,
    required this.price,
    required this.rprice,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    // Safely parse 'quantity' from String to int, defaulting to 0 if null or invalid
    final int parsedStock = int.tryParse(json['quantity']?.toString() ?? '0') ?? 0;

    return Service(
      id: json['id'] as int,
      serviceName: json['servicename'] as String,
      subheading: json['content1'] as String? ?? '',
      image: json['image'] as String,
      stock: parsedStock,
      approvalStatus: json['approval_status'] as String,
      approvalRemarks: json['approval_remarks'] as String?,
      serviceOrder: json['service_order'] as int? ?? 0,
      merchantId: json['vendorid'] as int,
      groupId: json['groupId'] as int,
      price: (json['d_price'] as num?)?.toDouble() ?? 0.0,
      rprice: (json['r_price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': serviceName,
      'subheading': subheading,
      'image': image,
      'stock': stock,
      'approval_status': approvalStatus,
      'approval_remarks': approvalRemarks, // Include in toJson
      'product_order': serviceOrder,
      'merchant_id': merchantId,
      'groupId': groupId,
      'sprice': price,
      'rprice': rprice,
    };
  }
}

// --- NotchedCardShape (Reused from Product Management Page) ---
/// A custom ShapeBorder that creates a card with rounded corners and a top-center notch.
class NotchedCardShape extends RoundedRectangleBorder {
  final double notchWidth;  // Total width of the notch
  final double notchHeight; // Total height (depth) of the notch
  final double notchInnerCornerRadius; // Radius for the inner corners of the notch

  const NotchedCardShape({
    super.borderRadius = BorderRadius.zero,
    super.side = BorderSide.none,
    this.notchWidth = 40.0, // Default notch width
    this.notchHeight = 16.0, // Default notch height (depth)
    this.notchInnerCornerRadius = 8.0, // Default inner corner radius for the notch
  });

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final Path path = Path();
    final RRect outer = borderRadius.resolve(textDirection).toRRect(rect);

    // Clamp notch dimensions to ensure they fit within the card and don't look odd
    final double clampedNotchWidth = notchWidth.clamp(0.0, rect.width - (outer.tlRadius.x + outer.trRadius.x));
    final double clampedNotchHeight = notchHeight.clamp(0.0, outer.height / 2);
    final double clampedNotchInnerCornerRadius = notchInnerCornerRadius.clamp(0.0, clampedNotchWidth / 2);

    // Calculate notch start and end points on the top edge
    final double centerX = rect.width / 2;
    final double notchStartX = centerX - (clampedNotchWidth / 2);
    final double notchEndX = centerX + (clampedNotchWidth / 2);

    // Define the Y-coordinates for the top and bottom of the notch
    final double notchTopY = outer.top;
    final double notchBottomY = outer.top + clampedNotchHeight;

    // 1. Move to the start of the top-left outer rounded corner
    path.moveTo(outer.left + outer.tlRadius.x, outer.top);

    // 2. Draw line to the start of the notch on the top edge
    path.lineTo(notchStartX, notchTopY);

    // 3. Draw the top-left inner corner of the notch (down-right arc)
    path.arcToPoint(
      Offset(notchStartX + clampedNotchInnerCornerRadius, notchBottomY),
      radius: Radius.circular(clampedNotchInnerCornerRadius),
      clockwise: true, // This creates an inward curve
      largeArc: false,
    );

    // 4. Draw the bottom horizontal line of the notch
    path.lineTo(notchEndX - clampedNotchInnerCornerRadius, notchBottomY);

    // 5. Draw the bottom-right inner corner of the notch (up-right arc)
    path.arcToPoint(
      Offset(notchEndX, notchTopY),
      radius: Radius.circular(clampedNotchInnerCornerRadius),
      clockwise: true, // This creates an inward curve
      largeArc: false,
    );

    // 6. Draw line from the end of the notch to the start of the top-right outer rounded corner
    path.lineTo(outer.right - outer.trRadius.x, outer.top);

    // 7. Draw the top-right outer arc
    path.arcToPoint(
      Offset(outer.right, outer.top + outer.trRadius.y),
      radius: outer.trRadius,
      clockwise: false,
    );

    // 8. Draw the right line
    path.lineTo(outer.right, outer.bottom - outer.brRadius.y);

    // 9. Draw the bottom-right outer arc
    path.arcToPoint(
      Offset(outer.right - outer.brRadius.x, outer.bottom),
      radius: outer.brRadius,
      clockwise: false,
    );

    // 10. Draw the bottom line
    path.lineTo(outer.left + outer.blRadius.x, outer.bottom);

    // 11. Draw the bottom-left outer arc
    path.arcToPoint(
      Offset(outer.left, outer.bottom - outer.blRadius.y),
      radius: outer.blRadius,
      clockwise: false,
    );

    // 12. Draw the left line
    path.lineTo(outer.left, outer.top + outer.tlRadius.y);

    // Close the path
    path.close();

    return path;
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect.deflate(side.width), textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) {
      return;
    }
    final Path path = getOuterPath(rect, textDirection: textDirection);
    canvas.drawPath(path, side.toPaint());
  }

  @override
  ShapeBorder scale(double t) {
    return NotchedCardShape(
      borderRadius: borderRadius * t,
      side: side.scale(t),
      notchWidth: notchWidth * t,
      notchHeight: notchHeight * t,
      notchInnerCornerRadius: notchInnerCornerRadius * t,
    );
  }
}

// --- Service Card Widget ---
class ServiceCard extends StatelessWidget {
  final Service service;
  final double cardWidth;
  final bool isStockEditable; // Parameter to control stock editability
  final TextEditingController? stockController; // Controller for stock input
  final Function(int serviceId, String newValue)? onStockChanged; // Callback for stock changes
  final bool showApprovalStatus; // New: Parameter to show approval status

  const ServiceCard({
    Key? key,
    required this.service,
    this.cardWidth = 180,
    this.isStockEditable = false,
    this.stockController,
    this.onStockChanged,
    this.showApprovalStatus = false, // Default to false
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: cardWidth, // Width constraint only
      margin: const EdgeInsets.all(4.0),
      child: Stack(
        children: [
          // Outer gradient border
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(15.0),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.yellowHead,
                    AppColors.yellowLight,
                  ],
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: _NotchBorderPainter(
                  notchWidth: 50.0,
                  notchHeight: 18.0,
                  notchInnerCornerRadius: 10.0,
                  borderRadius: BorderRadius.circular(15.0),
                  strokeWidth: 2.0,
                ),
              ),
            ),
          ),

          // Card content
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.charcoalDark,
                  borderRadius: BorderRadius.circular(15.0),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // <-- Important to allow height to adjust
                  children: [
                    // Image section
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(13.0)),
                        child: Image.network(
                          service.image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.network(
                              'https://placehold.co/200x150/2C2C2C/FFFFFF?text=No+Image',
                              fit: BoxFit.cover,
                              width: double.infinity,
                            );
                          },
                        ),
                      ),
                    ),

                    // Details section
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.serviceName,
                            style: const TextStyle(
                              color: AppColors.yellowHead,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            service.subheading,
                            style: const TextStyle(
                              color: AppColors.greyLight,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '₹${service.price}',
                                style: const TextStyle(
                                  color: AppColors.yellowHead,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              isStockEditable && stockController != null
                                  ? SizedBox(
                                width: 60,
                                child: TextFormField(
                                  controller: stockController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: service.stock > 0 ? AppColors.yellowHead : Colors.red,
                                    fontSize: 12,
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 0),
                                    border: InputBorder.none,
                                    hintText: 'Stock',
                                    hintStyle: TextStyle(color: AppColors.greyLight),
                                  ),
                                  onChanged: (value) {
                                    onStockChanged?.call(service.id, value);
                                  },
                                ),
                              )
                                  : Text(
                                'Stock: ${service.stock}',
                                style: TextStyle(
                                  color: service.stock > 0 ? AppColors.yellowHead : Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          if (showApprovalStatus) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Status: ${service.approvalStatus}',
                              style: TextStyle(
                                color: service.approvalStatus == 'approved'
                                    ? AppColors.greenSolid
                                    : service.approvalStatus == 'rejected'
                                    ? Colors.red
                                    : AppColors.greyLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (service.approvalStatus == 'rejected' &&
                                service.approvalRemarks?.isNotEmpty == true)
                              Text(
                                'Reason: ${service.approvalRemarks}',
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddServicesScreen(serviceId: service.id),
                                ),
                              );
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
                              child: const FittedBox(
                                child: Text(
                                  'Edit Service',
                                  style: TextStyle(
                                    color: Color(0xFF545454),
                                    fontSize: 16,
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
            ),
          ),
        ],
      ),
    );
  }


}

// --- Helper CustomPainter for clipping the gradient (Reused) ---
class _NotchBorderPainter extends CustomPainter {
  final double notchWidth;
  final double notchHeight;
  final double notchInnerCornerRadius;
  final BorderRadius borderRadius;
  final double strokeWidth;

  _NotchBorderPainter({
    required this.notchWidth,
    required this.notchHeight,
    required this.notchInnerCornerRadius,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final path = NotchedCardShape(
      borderRadius: borderRadius,
      notchWidth: notchWidth,
      notchHeight: notchHeight,
      notchInnerCornerRadius: notchInnerCornerRadius,
      side: BorderSide(width: strokeWidth),
    ).getOuterPath(rect);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// --- Main Service Management Page ---
class ServiceManagementPage extends StatefulWidget {
  final String vendorId;
  final int groupId;

  const ServiceManagementPage({Key? key, required this.vendorId, required this.groupId}) : super(key: key);

  @override
  State<ServiceManagementPage> createState() => _ServiceManagementPageState();
}

class _ServiceManagementPageState extends State<ServiceManagementPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _errorMessage;

  List<Service> _allServices = [];
  List<Service> _activeServices = [];
  List<Service> _outOfStockServices = [];
  List<Service> _draftServices = [];

  // Map to hold TextEditingControllers for editable stock fields
  final Map<int, TextEditingController> _stockControllers = {};
  // Map to hold pending stock updates (serviceId -> newStockValue)
  final Map<int, int> _pendingStockUpdates = {};

  // API Endpoints for Services
  static const String _baseUrl = 'https://www.savieshclub.com/restapi/vendor/';
  String get _getServicesUrl => '${_baseUrl}getServicesByVendorAndGroup.php?vendorid=${widget.vendorId}&groupid=${widget.groupId}';
  String get _updateServiceOrderUrl => '${_baseUrl}updateServiceOrder.php';
  String get _bulkUpdateServiceStockUrl => '${_baseUrl}bulkUpdateServiceStock.php';

  final headers = {
    'Content-Type': 'application/json',
    'Cache-Control': 'no-cache',
    'Pragma': 'no-cache',
    'Expires': '0',
  };
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchServices();
  }

  @override
  void dispose() {
    // Dispose all TextEditingControllers
    _stockControllers.forEach((key, controller) => controller.dispose());
    _tabController.dispose();
    super.dispose();
  }

  // --- API Calls ---
  Future<void> _fetchServices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(_getServicesUrl),headers: headers);
      print('Raw API Response Body: ${response.body}'); // Log raw response

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print('Parsed API Response Data: $responseData'); // Log parsed data

        if (responseData['status'] == 'success' && responseData['data'] is List) {
          print('servicesResponse: ${responseData['data']}');
          _allServices = (responseData['data'] as List)
              .map((json) => Service.fromJson(json))
              .toList();
          _filterServices();
          _initializeStockControllers(); // Initialize controllers after fetching and filtering
        } else {
          _errorMessage = responseData['message'] ?? 'Failed to load services.';
        }
      } else {
        _errorMessage = 'Error: ${response.statusCode} - ${response.reasonPhrase}';
      }
    } catch (e) {
      _errorMessage = 'Network Error: $e';
      print('Caught exception: $e'); // Log the actual exception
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

    // Initialize controllers for out-of-stock services
    for (var service in _outOfStockServices) {
      _stockControllers[service.id] = TextEditingController(text: service.stock.toString());
      // Also add initial stock to pending updates, in case user just taps save without editing
      _pendingStockUpdates[service.id] = service.stock;
    }
  }

  void _filterServices() {
    _activeServices = [];
    _outOfStockServices = [];
    _draftServices = [];



    for (var service in _allServices) {
      print("servicesactive${service.approvalStatus}");
      if (service.stock == 0) {
        _outOfStockServices.add(service);
      } else if (service.approvalStatus == 'pending' || service.approvalStatus == 'rejected') { // Include 'rejected' in draft
        _draftServices.add(service);
      } else {
        // Assuming 'approved' or any other non-pending/rejected status is 'active'
        _activeServices.add(service);
      }
    }

    // Sort active services by serviceOrder for initial display
    _activeServices.sort((a, b) => a.serviceOrder.compareTo(b.serviceOrder));
    // Sort other lists by ID or service name for consistent display
    _outOfStockServices.sort((a, b) => a.id.compareTo(b.id));
    _draftServices.sort((a, b) => a.id.compareTo(b.id));

  }

  Future<void> _updateServiceOrder(List<Service> servicesToUpdate) async {
    // Assign new service_order values based on their current index in the list
    final List<Map<String, dynamic>> servicesPayload = servicesToUpdate.asMap().entries.map((entry) {
      return {
        "service_id": entry.value.id,
        "service_order": entry.key + 1, // 1-based order
      };
    }).toList();

    try {
      final response = await http.post(
        Uri.parse(_updateServiceOrderUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "vendorid": widget.vendorId,
          "groupid": widget.groupId, // Assuming groupid is relevant for service order update
          "services": servicesPayload,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          _showMessage('Service order updated successfully!');
          // Re-fetch services to ensure state consistency with backend
          _fetchServices();
        } else {
          _showMessage(responseData['message'] ?? 'Failed to update service order.');
        }
      } else {
        _showMessage('Error updating order: ${response.statusCode}');
      }
    } catch (e) {
      _showMessage('Network error updating order: $e');
    }
  }

  Future<void> _bulkUpdateServiceStock() async {
    // Only send updates for services that have pending changes
    final List<Map<String, dynamic>> servicesPayload = _pendingStockUpdates.entries.map((entry) {
      return {
        "service_id": entry.key,
        "stock": entry.value, // Use the updated stock value from _pendingStockUpdates
      };
    }).toList();

    if (servicesPayload.isEmpty) {
      _showMessage('No stock changes to update.');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_bulkUpdateServiceStockUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "vendorid": widget.vendorId,
          "services": servicesPayload,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          _showMessage('Service stock updated successfully!');
          // Clear pending updates and re-fetch to reflect changes
          _pendingStockUpdates.clear();
          _fetchServices();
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

  // Callback from ServiceCard when stock is changed
  void _handleStockChange(int serviceId, String newValue) {
    final int? parsedValue = int.tryParse(newValue);
    if (parsedValue != null) {
      _pendingStockUpdates[serviceId] = parsedValue;
    } else {
      // Handle invalid input (e.g., show error, revert to last valid value)
      _pendingStockUpdates.remove(serviceId); // Remove if input is invalid
    }
  }

  // --- UI Helpers ---
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // --- Reorder Logic for Grid (Conceptual for GridView.builder) ---
  void _onReorder(int oldIndex, int newIndex, List<Service> currentList) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final Service item = currentList.removeAt(oldIndex);
      currentList.insert(newIndex, item);
      // Update serviceOrder locally before sending to API
      for (int i = 0; i < currentList.length; i++) {
        currentList[i].serviceOrder = i + 1;
      }
    });
    // Call API to update order after local change
    _updateServiceOrder(currentList);
  }

  void _filterProducts({String? searchQuery}) {
    _activeServices = [];
    _outOfStockServices = [];
    _draftServices = [];

    final query = searchQuery?.toLowerCase().trim() ?? '';

    for (var service in _allServices) {
      final serviceName = service.serviceName?.toLowerCase() ?? '';

      // If there's a search query, skip products that don't match
      if (query.isNotEmpty && !serviceName.contains(query)) continue;

      if (service.stock == 0) {
        _outOfStockServices.add(service);
      } else if (service.approvalStatus == 'pending' || service.approvalStatus == 'rejected') {
        _draftServices.add(service);
      } else {
        _activeServices.add(service);
      }
    }

    // Sort active products by product_order for initial display
    _activeServices.sort((a, b) => a.serviceOrder.compareTo(b.serviceOrder));
    _outOfStockServices.sort((a, b) => a.id.compareTo(b.id));
    _draftServices.sort((a, b) => a.id.compareTo(b.id));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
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
                _buildServiceGrid(_activeServices, 'Active'),
                _buildServiceGrid(_outOfStockServices, 'Out of Stock'),
                _buildServiceGrid(_draftServices, 'Draft'), // Pass tab name
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bulkUpdateServiceStock, // Call the bulk update function
        backgroundColor: AppColors.yellowHead,
        child: const Icon(Icons.save, color: Colors.black), // Changed icon to save
        tooltip: 'Save Stock Changes',
      ),
    );
  }

  Widget _buildServiceGrid(List<Service> services, String tabName) {
    if (services.isEmpty) {
      return Center(
        child: Text(
          'No services in this category.',
          style: TextStyle(color: AppColors.greyLight, fontSize: 16),
        ),
      );
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250, // width of each card
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.56, // you can tweak this
      ),
      padding: const EdgeInsets.all(10.0),
      itemCount: services.length,
      itemBuilder: (BuildContext context, int index) {
        final service = services[index];
        final bool isStockEditable = tabName == 'Out of Stock';
        final bool showApprovalInfo = tabName == 'Draft';
        TextEditingController? controller;
        if (isStockEditable) {
          controller = _stockControllers.putIfAbsent(
            service.id,
                () => TextEditingController(text: service.stock.toString()),
          );
        }
        return ServiceCard(
          key: ValueKey(service.id),
          service: service,
          cardWidth: 180,
          isStockEditable: isStockEditable, // Corrected from isEditable
          stockController: controller,
          onStockChanged: _handleStockChange,
          showApprovalStatus: showApprovalInfo, // Pass the new parameter
        );
      },
    );
  }
}