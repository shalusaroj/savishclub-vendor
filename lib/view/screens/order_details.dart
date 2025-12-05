import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../../widgets/DottedLinedivider.dart';
import '../../widgets/ImagePreview.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String? orderId;

  const OrderDetailsScreen({Key? key, this.orderId}) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  List<dynamic>? orderDetails = [];
  bool isLoading = false;
  String? selectedStatus;
  double subTotal = 0.0;
  List<dynamic>? couponList;

  @override
  void initState() {
    super.initState();
    if (widget.orderId != null) {
      fetchOrderDetails(widget.orderId!);
    }
  }

  Future<void> fetchOrderDetails(String orderId) async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchOrderDetails(orderId);
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      isLoading = true;
    });

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/getOrderDetails.php?orderid=$orderId');

    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        final List<dynamic> orders = data['orders'] ?? [];
        final List<dynamic> coupons = data['coupons_applied'] ?? [];

        double grandTotal = 0.0;
        double tip = 0.0;
        double totalDiscount = 0.0;

        if (coupons.isNotEmpty) {
          for (var c in coupons) {
            totalDiscount += double.tryParse(c['effective_discount'] ?? '0') ?? 0.0;
          }
        }

        if (orders.isNotEmpty) {
          grandTotal = double.tryParse(orders[0]['grandTotal'] ?? '0') ?? 0.0;
          tip = double.tryParse(orders[0]['tip'] ?? '0') ?? 0.0;
        }

        double subTotalCalc = grandTotal - tip + totalDiscount;

        if (mounted) {
          setState(() {
            orderDetails = orders;
            couponList = coupons;
            subTotal = subTotalCalc;
            selectedStatus = orders.isNotEmpty ? orders[0]['status'] : null;
          });
        }
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> updateOrderStatus(
      String orderId, String status, BuildContext context) async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                updateOrderStatus(orderId, status, context);
              },
            ),
          ),
        );
      }
      return;
    }

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/updateOrderStatus.php');

    try {
      if (mounted) setState(() => isLoading = true);

      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'orderid': orderId, 'status': status},
      );

      if (mounted) setState(() => isLoading = false);

      if (response.statusCode == 200) {
        await fetchOrderDetails(orderId);
        _showDialog(
          context,
          title: 'Success',
          content: 'Order updated successfully',
          onOkay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => DashBoardScreen(initialIndex: 1)),
            );
          },
        );
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showDialog(BuildContext context,
      {required String title, required String content, VoidCallback? onOkay}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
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
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle,
                      size: 60, color: Color(0xFFFEEB89)),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style:
                    const TextStyle(color: Colors.white70, fontSize: 14),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> generatePDF(BuildContext context, List orderDetails) async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                generatePDF(context, orderDetails);
              },
            ),
          ),
        );
      }
      return;
    }

    try {
      final pdf = pw.Document();

      final image = pw.MemoryImage(
        (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
      );

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(58 * PdfPageFormat.mm, double.infinity,
              marginAll: 5 * PdfPageFormat.mm),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(child: pw.Image(image, width: 80)),
                pw.SizedBox(height: 12),
                pw.Text("Saviesh Club",
                    style:
                    pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 5),
                pw.Text("GST No : XYZ12345678", style: pw.TextStyle(fontSize: 8)),
                pw.Text("Website : www.savieshclub.com",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Divider(),
                pw.Text("Order Date : ${orderDetails[0]['datetime'] ?? 'N/A'}",
                    style: pw.TextStyle(fontSize: 8)),
                pw.SizedBox(height: 5),
                pw.Table.fromTextArray(
                  headers: ["#", "Item", "Qty", "Amt"],
                  cellStyle: pw.TextStyle(fontSize: 7),
                  data: List.generate(orderDetails.length, (i) {
                    var p = orderDetails[i];
                    return [
                      i + 1,
                      p['product_name'],
                      p['quantity'],
                      p['amount']
                    ];
                  }),
                ),
                pw.Divider(),
              ],
            );
          },
        ),
      );

      final output = await getTemporaryDirectory();
      final file = File("${output.path}/order_12345.pdf");
      await file.writeAsBytes(await pdf.save());
      OpenFile.open(file.path);
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    final deliveryInfo =
    orderDetails != null && orderDetails!.isNotEmpty ? orderDetails![0] : null;

    final dDate = deliveryInfo?['d_date'] ?? '';
    final dTime =
    deliveryInfo?['d_time'] != null ? "  ${deliveryInfo!['d_time']}" : '';

    final isDisabled = orderDetails != null &&
        orderDetails!.isNotEmpty &&
        (orderDetails![0]['status'] == 'Delivered' ||
            orderDetails![0]['status'] == 'Cancelled');

    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: AppColors.yellowHead),
      )
          : orderDetails == null || orderDetails!.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 172,
              width: 172,
              child: Image.asset("assets/images/cross.png",
                  fit: BoxFit.fill),
            ),
            SizedBox(height: 10),
            Text(
              "No orders placed yet",
              style: TextStyle(
                  color: AppColors.yellowHead,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            )
          ],
        ),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 60),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackButtonWidget(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                DashBoardScreen(initialIndex: 1)),
                            (route) => false,
                      );
                    },
                  ),
                  const Text(
                    'Order Details',
                    style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: Icon(Icons.print,
                        color: Color(0xFFFEEB89)),
                    onPressed: () {
                      generatePDF(context, orderDetails!);
                    },
                  )
                ],
              ),
            ),
            SizedBox(height: 40),
            buildOrderDetailsUI(dDate, dTime, isDisabled),
          ],
        ),
      ),
      bottomNavigationBar: (orderDetails == null || orderDetails!.isEmpty)
          ? SizedBox.shrink()
          : buildBottomButton(isDisabled),
    );
  }

  Widget buildOrderDetailsUI(String dDate, String dTime, bool isDisabled) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        width: double.infinity,
        decoration: ShapeDecoration(
          color: Color(0xFF303030),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Color(0x5BD4AD55))),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 21, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text("Status: ",
                      style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                  SizedBox(width: 10),
                  Container(
                    height: 34,
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    decoration: ShapeDecoration(
                      color: Color(0xFF303030),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side:
                        BorderSide(color: Color(0xFFB27B2B), width: 1),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: Color(0xFF424242),
                        value: selectedStatus,
                        iconEnabledColor:
                        isDisabled ? Colors.grey : Color(0xFFB27B2B),
                        style: TextStyle(
                            color: isDisabled
                                ? Colors.grey
                                : Color(0xFFB27B2B)),
                        onChanged: isDisabled
                            ? null
                            : (value) {
                          setState(() {
                            selectedStatus = value!;
                          });
                        },
                        items: [
                          'Cancelled',
                          'Shipped',
                          'Pending',
                          'Delivered',
                          'Confirmed'
                        ].map((e) {
                          return DropdownMenuItem(
                            value: e,
                            child: Text(e,
                                style: TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Text("Order ID: ",
                      style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                  Text(
                    orderDetails![0]['orderid'] ?? 'N/A',
                    style: TextStyle(
                        color: Color(0xFFE6E6E6),
                        fontSize: 15,
                        fontWeight: FontWeight.w500),
                  )
                ],
              ),
              SizedBox(height: 12),
              Text("Order Date: ${orderDetails![0]['datetime'] ?? 'N/A'}",
                  style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontWeight: FontWeight.w600,
                      fontSize: 15)),
              SizedBox(height: 8),
              Text("Customer Name: ${orderDetails![0]['name'] ?? 'N/A'}",
                  style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                      fontSize: 15)),
              Divider(color: Color(0xFFFEEB89)),
              SizedBox(height: 20),
              Column(
                children: List.generate(orderDetails!.length, (index) {
                  var product = orderDetails![index];
                  final pName = product['product_name']?.isNotEmpty == true
                      ? product['product_name']
                      : 'Product name not found';

                  return Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(12),
                    decoration: ShapeDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.white.withOpacity(0.1),
                        Color(0x19676767)
                      ]),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: Color(0x5BD4AD55))),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: GestureDetector(
                            onTap: () {
                              final url = product['product_image'];
                              if (url != null && url.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          ImagePreviewScreen(imageUrl: url)),
                                );
                              }
                            },
                            child: (product['product_image'] == null ||
                                product['product_image'].isEmpty)
                                ? Container(
                              height: 64,
                              width: 70,
                              color: Colors.grey[400],
                              child: Center(
                                child: Icon(Icons.shopping_bag,
                                    color: Color(0xFFB27B2B), size: 40),
                              ),
                            )
                                : Image.network(
                              product['product_image'],
                              height: 64,
                              width: 70,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, progress) {
                                return progress == null
                                    ? child
                                    : Center(
                                    child:
                                    CircularProgressIndicator());
                              },
                              errorBuilder: (_, __, ___) => Container(
                                width: 70,
                                height: 64,
                                color: Colors.grey[400],
                                child: Center(
                                  child: Icon(Icons.shopping_bag,
                                      color: Color(0xFFB27B2B),
                                      size: 40),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        backgroundColor: Colors.black87,
                                        title: Text('Product Name',
                                            style: TextStyle(
                                                color: Color(0xFFFEEB89))),
                                        content: Text(pName,
                                            style: TextStyle(
                                                color: Colors.white70)),
                                        actions: [
                                          TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text("Close",
                                                  style: TextStyle(
                                                      color:
                                                      Color(0xFFFEEB89))))
                                        ],
                                      ),
                                    );
                                  },
                                  child: Text("${index + 1}. $pName",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500)),
                                ),
                                Text("Quantity: ${product['quantity']}",
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.white70)),
                                Text("Amount: ₹${product['amount']}",
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.white70)),
                              ]),
                        )
                      ],
                    ),
                  );
                }),
              ),
              Divider(color: Color(0xFFFEEB89)),
              Text("Delivery date: $dDate$dTime",
                  style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              Divider(color: Color(0xFFFEEB89)),
              SizedBox(height: 10),
              Text("Delivery address",
                  style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Text("Address: ${orderDetails![0]['address']}",
                  style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              Text("City: ${orderDetails![0]['city']}",
                  style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              Text("State: ${orderDetails![0]['state']}",
                  style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              Text("Country: ${orderDetails![0]['country']}",
                  style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              SizedBox(height: 20),
              buildBillSummary(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBillSummary() {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        gradient: LinearGradient(colors: [AppColors.charcoal, Color(0x19676767)]),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Color(0x5BD4AD55))),
      ),
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bill Summary',
              style: TextStyle(
                  color: Color(0xFFFEEB89),
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          summaryRow('Item total', orderDetails![0]['item_total']),
          summaryRow('GST', orderDetails![0]['gst']),
          summaryRow('Delivery Charges', orderDetails![0]['delivery_charges']),
          summaryRow('Handling Charges', orderDetails![0]['handling_charges']),
          summaryRow('VAT', orderDetails![0]['vat']),
          summaryRow('Platform fee', orderDetails![0]['platform_fee']),
          SizedBox(height: 6),
          DottedLine(),
          SizedBox(height: 6),
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sub total',
                    style: TextStyle(color: Color(0xFFB27B2B), fontSize: 16)),
                Text('₹${subTotal.toStringAsFixed(2)}',
                    style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 16,
                        fontWeight: FontWeight.w700))
              ]),
          SizedBox(height: 6),
          if (couponList != null && couponList!.isNotEmpty)
            Column(
              children: couponList!.map((coupon) {
                return summaryRow(
                    'Coupon applied - ${coupon['coupon_name']}',
                    coupon['discount_offered']);
              }).toList(),
            )
          else
            Text("No coupons applied",
                style: TextStyle(color: Colors.grey, fontSize: 14)),
          SizedBox(height: 6),
          summaryRow('Tip', orderDetails![0]['tip']),
          DottedLine(),
          SizedBox(height: 6),
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                Text('₹${orderDetails![0]['grandTotal']}',
                    style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold))
              ])
        ]),
      ),
    );
  }

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                TextStyle(color: Color(0xFF999999), fontSize: 16)),
            Text("₹$value",
                style: TextStyle(color: Colors.white, fontSize: 16))
          ]),
    );
  }

  Widget buildBottomButton(bool isDisabled) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          gradient: (selectedStatus != null && !isDisabled)
              ? LinearGradient(colors: [
            Color(0xFFB27B2B),
            Color(0xFFFFEC8A),
            Color(0xFFB37C2C)
          ])
              : null,
          borderRadius: BorderRadius.circular(60),
        ),
        child: TextButton(
          onPressed: (selectedStatus != null && !isDisabled)
              ? () {
            updateOrderStatus(
                widget.orderId!, selectedStatus!, context);
          }
              : null,
          child: isLoading
              ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
                color: Colors.black, strokeWidth: 2),
          )
              : Text(
            "Update Status",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
