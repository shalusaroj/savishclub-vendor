import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:savishclub_vendor/widgets/coloors.dart';
import 'package:savishclub_vendor/view/screens/add_services.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/listtab.dart';
import '../../widgets/sechbutton.dart';
import 'helper/hasInternetConnection.dart';


class Service {
  final int id;
  final String serviceName;
  final String subheading;
  final String image;
  int stock;
  String approvalStatus;
  String? approvalRemarks;
  int serviceOrder;
  final int merchantId;
  final int groupId;
  final double rprice;
  final double sprice;
  String? feature;

  Service({
    required this.id,
    required this.serviceName,
    required this.subheading,
    required this.image,
    required this.stock,
    required this.approvalStatus,
    this.approvalRemarks,
    required this.serviceOrder,
    required this.merchantId,
    required this.groupId,
    required this.rprice,
    required this.sprice,
    required this.feature,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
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
      rprice: (json['r_price'] as num?)?.toDouble() ?? 0.0,
      sprice: (json['d_price'] as num?)?.toDouble() ?? 0.0, // backend might send it as d_price
      feature: json['feature'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'servicename': serviceName,
      'content1': subheading,
      'image': image,
      'quantity': stock,
      'approval_status': approvalStatus,
      'approval_remarks': approvalRemarks,
      'service_order': serviceOrder,
      'vendorid': merchantId,
      'groupId': groupId,
      'd_price': sprice,
      'rprice': rprice,
      'feature': feature,
    };
  }
}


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

class ServiceCard extends StatelessWidget {
  final Service service;
  final double cardWidth;
  final bool isStockEditable;
  final TextEditingController? stockController;
  final Function(int serviceId, String newValue)? onStockChanged;
  final bool showApprovalStatus;
  final VoidCallback onDelete;
  final bool showDeleteIcon;
  final VoidCallback? onLongPress;


  const ServiceCard({
    Key? key,
    required this.service,
    required this.onDelete,
    this.cardWidth = 180,
    this.isStockEditable = false,
    this.stockController,
    this.onStockChanged,
    this.showApprovalStatus = false,
    this.showDeleteIcon = false,        // <-- add this
    this.onLongPress,                   // <-- and this
  }) : super(key: key);






  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,

      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 0.5, color: Color(0x5BD4AD55)),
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
                  AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                      ),
                      child: (service.image.isEmpty)
                          ? Container(
                        color: Colors.grey[400],
                        child: const Icon(Icons.shopping_bag, size: 80, color: Color(0xFFB27B2B)),
                      )
                          : Image.network(
                        service.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[400],
                          child: const Icon(Icons.shopping_bag, size: 50, color: Color(0xFFB27B2B)),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.serviceName,
                          style: const TextStyle(
                            color: Color(0xFF303030),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          service.subheading,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '₹${service.rprice}',
                              style: const TextStyle(
                                color: Color(0xFF545454),
                                fontSize: 16,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '₹${service.sprice}',
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        isStockEditable && stockController != null
                            ? SizedBox(
                          width: 60,
                          height: 25,
                          child: TextFormField(
                            controller: stockController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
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
                            onChanged: (value) => onStockChanged?.call(service.id, value),
                          ),
                        )
                            : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF03B60C),
                            borderRadius: BorderRadius.circular(6.83),
                          ),
                          child: Text(
                            '${service.stock} in stock',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                        if (showApprovalStatus) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Status: ${service.approvalStatus}',
                            style: TextStyle(
                              color: service.approvalStatus == 'approved'
                                  ? Colors.green
                                  : service.approvalStatus == 'rejected'
                                  ? Colors.red
                                  : Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (service.approvalStatus == 'rejected' && service.approvalRemarks?.isNotEmpty == true)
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
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddServicesScreen(serviceId: service.id),
                            ),
                          ),
                          child: Container(
                            width: double.infinity,
                            height: 30,
                            decoration: ShapeDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFB27B2B),
                                  Color(0xFFFFEC8A),
                                  Color(0xFFB37C2C),
                                ],
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Edit Service',
                                style: TextStyle(
                                  color: Color(0xFF545454),
                                  fontSize: 14,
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

          ],
        ),
      ),
    );
  }

}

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
  Set<int> _deleteModeServiceIds = {};
  bool _isDeleteMode = false;


  // Map to hold TextEditingControllers for editable stock fields
  final Map<int, TextEditingController> _stockControllers = {};
  // Map to hold pending stock updates (serviceId -> newStockValue)
  final Map<int, int> _pendingStockUpdates = {};
  bool _isSubmitting = false; // Declare at state level

  Future<void> _deleteService(String serviceId) async { // Keeping String serviceId as discussed earlier
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/deleteService.php?id=$serviceId');

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        print("Service deleted successfully");



        // ---
        // Replaced SnackBar with your custom dialog for success
        _showDialog(
          context,
          title: 'Success!',
          content: 'Service deleted successfully.',
          onOkay: () {
            _fetchServices();
            // You can add additional actions here after the user dismisses the success dialog
            // For example, navigate to another screen or refresh data in a specific way.
          },
        );
        // ---

      } else {
        print("Failed to delete service. Status: ${response.statusCode}, Body: ${response.body}");
        // Continue to show a SnackBar for errors
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete service: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print("Error deleting service: $e");
      // Continue to show a SnackBar for network/other errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting service: $e')),
      );
    }
  }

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

  Future<void> _fetchServices() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _fetchServices(); // Retry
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

    try {

      print('Sending GET request to: $_getServicesUrl');
      print('Request Headers: $headers');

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
        "stock": entry.value,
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
          _pendingStockUpdates.clear();

          // ✅ Show success dialog
          _showDialog(
            context,
            title: 'Success',
            content: 'Service stock updated successfully!',
            onOkay: () {
              _fetchServices(); // Re-fetch data
            },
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
  // void _onReorder(int oldIndex, int newIndex, List<Service> currentList) {
  //   setState(() {
  //     if (newIndex > oldIndex) {
  //       newIndex -= 1;
  //     }
  //     final Service item = currentList.removeAt(oldIndex);
  //     currentList.insert(newIndex, item);
  //     // Update serviceOrder locally before sending to API
  //     for (int i = 0; i < currentList.length; i++) {
  //       currentList[i].serviceOrder = i + 1;
  //     }
  //   });
  //   // Call API to update order after local change
  //   _updateServiceOrder(currentList);
  // }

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
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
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
                  child: DragTarget<Service>(
                    onWillAccept: (data) => true,
                    onAccept: (service) async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => Theme( // Wrap with Theme widget
                          data: Theme.of(context).copyWith(
                            dialogBackgroundColor: Colors.black, // Black background
                            // You might need to set text themes explicitly for title/content
                            textTheme: Theme.of(context).textTheme.copyWith(
                              titleMedium:  TextStyle(color: AppColors.yellowHead), // For AlertDialog title
                              bodyMedium: const TextStyle(color: AppColors.yellowHead), // For AlertDialog content
                            ),
                          ),
                          child: AlertDialog(
                            title:  Text('Confirm Deletion',style: TextStyle(fontSize: 16,color: Colors.white),),
                            content: Text(
                                'Are you sure you want to delete "${service.serviceName}"?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('No', style: TextStyle(color: Colors.white)), // Explicitly set text color
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Yes',
                                    style: TextStyle(color:AppColors.yellowHead)),
                              ),
                            ],
                          ),
                        ),
                      );

                      if (confirm == true) {
                        await _deleteService(service.id.toString());                      }
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFB27B2B),
                              Color(0xFFFFEC8A),
                              Color(0xFFB37C2C),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: candidateData.isNotEmpty ? Colors.red : Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                child: CircularProgressIndicator(color: AppColors.yellowHead))
                : _errorMessage != null
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: GestureDetector(
                  onTap: _fetchServices, // Tap to retry
                  child: Text(
                    'Error: $_errorMessage\nTap to retry',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.red, fontSize: 16),
                  ),
                ),
              ),
            )
                : TabBarView(
              controller: _tabController,
              children: [
                _buildServiceGrid(
                  _activeServices,
                  'Active',
                ),
                _buildServiceGrid(
                  _outOfStockServices,
                  'Out of Stock',
                ),
                _buildServiceGrid(
                  _draftServices,
                  'Draft',
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: GestureDetector(
        onTap: _isSubmitting
            ? null
            : () async {
          setState(() => _isSubmitting = true);
          await _bulkUpdateServiceStock();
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
    );
  }

  Widget _buildServiceGrid(List<Service> services, String tabName) {
    if (services.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset("assets/images/noproduct.png"),
          const SizedBox(height: 4),
          const Text(
            'No services in this group.',
            style: TextStyle(color: AppColors.yellowHead, fontSize: 16),
          ),
        ],
      );
    }

    // Define a consistent size for the ServiceCard.
    // Based on `childAspectRatio: 0.50` and `maxCrossAxisExtent: 250`,
    // if width is 180 (cardWidth), the ideal height for the grid item cell would be 360 (180 / 0.5).
    // The actual ServiceCard might not fill the entire cell, but for feedback/childWhenDragging,
    // we need a concrete size. Adjust this `serviceCardHeight` based on your `ServiceCard`'s actual rendering
    // when its width is 180. You might need to run your app and inspect the ServiceCard's height.
    const double serviceCardWidth = 180.0;
    const double serviceCardHeight = 360.0; // <--- IMPORTANT: ADJUST THIS VALUE to your ServiceCard's actual height

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 40),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.50, // This implies height is twice the width
      ),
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

        return LongPressDraggable<Service>(
          data: service,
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
            child: SizedBox( // FIXED: Wrap with SizedBox to give it a definite size
              width: serviceCardWidth,
              height: serviceCardHeight-15,
              child: Opacity(
                opacity: 0.8,
                child: ServiceCard(
                  service: service,
                  cardWidth: serviceCardWidth,
                  isStockEditable: false,
                  showDeleteIcon: false,
                  onDelete: () {},
                ),
              ),
            ),
          ),
          childWhenDragging: SizedBox( // FIXED: Wrap with SizedBox to give it a definite size
            width: serviceCardWidth,
            height: serviceCardHeight-15,
            child: Opacity(
              opacity: 0.3,
              child: ServiceCard(
                service: service,
                cardWidth: serviceCardWidth,
                isStockEditable: isStockEditable,
                stockController: controller,
                showApprovalStatus: showApprovalInfo,
                showDeleteIcon: false,
                onDelete: () {},
              ),
            ),
          ),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.only(top: _isDeleteMode ? 4 : 0),
            child: ServiceCard(
              key: ValueKey(service.id),
              service: service,
              cardWidth: serviceCardWidth,
              isStockEditable: isStockEditable,
              stockController: controller,
              onStockChanged: _handleStockChange,
              showApprovalStatus: showApprovalInfo,
              showDeleteIcon: _deleteModeServiceIds.contains(service.id),
              onDelete: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Delete Service"),
                    content: const Text(
                        "Are you sure you want to delete this service?"),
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
                  await _deleteService(service.id.toString());                  // No need to manually remove from these lists, _deleteService calls _filterProducts
                  // setState() will be handled by _deleteService -> _filterProducts -> setState
                }
              },
            ),
          ),
        );
      },
    );
  }

}