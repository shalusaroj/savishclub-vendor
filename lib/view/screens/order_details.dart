import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../../widgets/DottedLinedivider.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';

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

  @override
  void initState() {
    super.initState();
    print("Order ID: ${widget.orderId}");

    if (widget.orderId != null) {
      fetchOrderDetails(widget.orderId!);
    } else {
      print("Order ID is null");
    }
  }

  Future<void> fetchOrderDetails(String orderId) async {

    setState(() {
      isLoading = true; // Start loader
    });

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getOrderDetails.php?orderid=$orderId');
    print('📡 Fetching order details for Order ID: $orderId');
    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    try {
      final response = await http.get(url,
        headers: headers,

      );
      print('📥 Response status code: ${response.statusCode}');
      print('📄 Response body: ${response.body}');

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        setState(() {
          orderDetails = data['orders'] ?? [];
          if (orderDetails != null && orderDetails!.isNotEmpty) {
            selectedStatus = orderDetails![0]['status'];
            print('✅ Selected order status: $selectedStatus');
          } else {
            print('⚠️ No order details found in response');
          }
        });
      } else {
        print('❌ Failed to load order details: HTTP ${response.statusCode}');
      }
    } catch (e) {
      print("⚠️ Error occurred while fetching order details: $e");
    }
    finally {
      setState(() {
        isLoading = false; // Stop loader
      });
    }
  }

  Future<void> updateOrderStatus(String orderId, String status, BuildContext context) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/updateOrderStatus.php');
    print('📡 Updating order status for Order ID: $orderId to status: $status');

    try {
      setState(() {
        isLoading = true; // Show loader
      });

      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'orderid': orderId,
          'status': status,
        },
      );

      print('📥 Update status response code: ${response.statusCode}');
      print('📄 Update status response body: ${response.body}');

      setState(() {
        isLoading = false; // Hide loader
      });

      if (response.statusCode == 200) {
        print("✅ Order status updated successfully");

        // Refresh order details before showing dialog (optional)
        await fetchOrderDetails(orderId);

        // Show success pop-up dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.black54, // Semi-transparent black overlay
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.grey[900], // Dark background
              title: const Text(
                'Success',
                style: TextStyle(color: Colors.white),
              ),
              content: const Text(
                'Order updated successfully',
                style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    // Navigate to MyOrder screen after dialog closes
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => DashBoardScreen()),
                    );
                  },
                  child: const Text(
                    'OK',
                    style: TextStyle(color: Color(0xFFB27B2B)),
                  ),
                ),
              ],
            );
          },
        );
      } else {
        print('❌ Failed to update order status: HTTP ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        isLoading = false; // Hide loader in case of error
      });
      print("⚠️ Error occurred while updating order status: $e");
    }
  }


  Future<void> generatePDF(BuildContext context, List orderDetails) async {
    final pdf = pw.Document();

    final image = pw.MemoryImage(
      (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(58 * PdfPageFormat.mm, double.infinity, marginAll: 5 * PdfPageFormat.mm),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(child: pw.Image(image, width: 80)),
              pw.SizedBox(height: 12),

              pw.Text("Saviesh Club", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text("GST No :  XYZ12345678", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Website :  www.savieshclub.com", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Sector 13, Dwarka, New Delhi, Delhi, 110078", style: pw.TextStyle(fontSize: 8)),
              pw.Divider(),

              pw.Text("Order Date :  ${orderDetails[0]['datetime'] ?? 'N/A'}", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Order ID :  12345", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Customer Name :  ${orderDetails[0]['name'] ?? 'N/A'}", style: pw.TextStyle(fontSize: 8)),
              pw.SizedBox(height: 5),

              pw.Text("Items:", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Table.fromTextArray(
                headers: ["#", "Item", "Qty", "Amt"],
                cellStyle: pw.TextStyle(fontSize: 7),
                data: List.generate(orderDetails.length, (index) {
                  var product = orderDetails[index];
                  return [
                    index + 1,
                    product['product_name'] ?? 'N/A',
                    product['quantity'] ?? 'N/A',
                    "${product['amount'] ?? 'N/A'}"
                  ];
                }),
              ),

              pw.SizedBox(height: 5),

              pw.Divider(),



              pw.Text("Payment Mode: Online EFT", style: pw.TextStyle(fontSize: 8)),

              pw.Text("Coupon Code: 0X1111", style: pw.TextStyle(fontSize: 8)),

              pw.Text("Coupon Discount: 5%", style: pw.TextStyle(fontSize: 8)),


              pw.Text(
                "Total Amount: ${orderDetails.fold<double>(0.0, (sum, item) => sum + (double.tryParse(item['amount'].toString()) ?? 0.0)).toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
              ),



              pw.Divider(),

              pw.Center(
                child: pw.Text(
                  "You got 50% off\nIn this Visit",
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
              ),

              pw.Divider(),




              pw.Text("<AMOUNT INCLUSIVE OF APPLICABLE TAXES>", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Customer Care Phone 1800 102 7382", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Custcare Email: customerserviceoril.com", style: pw.TextStyle(fontSize: 8)),
              pw.Text("Call for Free Home delivery ", style: pw.TextStyle(fontSize: 8)),

              pw.Text("No Cash refunds", style: pw.TextStyle(fontSize: 8)),
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/order_12345.pdf");
    await file.writeAsBytes(await pdf.save());
    print("PDF saved to: ${file.path}");

    OpenFile.open(file.path);
  }


  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final deliveryInfo = orderDetails != null && orderDetails!.isNotEmpty ? orderDetails![0] : null;
    final dDate = deliveryInfo?['d_date']?.toString().isNotEmpty == true ? deliveryInfo!['d_date'] : '';
    final dTime = deliveryInfo?['d_time']?.toString().isNotEmpty == true ? '  ${deliveryInfo!['d_time']}' : '';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 60,),
            Padding(
              padding: const EdgeInsets.only(left: 16.0,right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackButtonWidget(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => DashBoardScreen()),
                            (route) => false,
                      );
                    },
                  ),
                  const Text(
                    'Order Details',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.print, color: Color(0xFFFEEB89)),
                    onPressed: () {
                      generatePDF(context, orderDetails!);
                    },
                  )
                ],
              ),
            ),
            SizedBox(height: 40,),
            Center(
              child: isLoading
                  ? CircularProgressIndicator()  // Loader shows when data is loading
                  : orderDetails == null || orderDetails!.isEmpty  // Check if the orderDetails list is empty
                  ?Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 172,
                    width: 172,
                    child: Image.asset("assets/images/cross.png", fit: BoxFit.fill),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "No orders placed yet",
                    style: TextStyle(color: AppColors.yellowHead, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              )// Show message if no details
                  : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding:  EdgeInsets.symmetric(vertical: 8.0,horizontal: 12),
                      child: Container(
                        width: double.infinity ,
                        decoration: ShapeDecoration(
                          color: const Color(0xFF303030),
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              width: 1,
                              color: const Color(0x5BD4AD55),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 21.0, right: 21, top: 10, bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Order ID:  ',
                                          style: TextStyle(
                                            color: Color(0xFFFEEB89),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        TextSpan(
                                          text: (orderDetails != null && orderDetails!.isNotEmpty && orderDetails![0]['orderid'] != null)
                                              ? orderDetails![0]['orderid']
                                              : 'OrderId not available',
                                          style: TextStyle(
                                            color: Color(0xFFE6E6E6),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  IntrinsicWidth(
                                    child: Container(
                                      height: 34,
                                      padding: EdgeInsets.symmetric(horizontal: 4),
                                      decoration: ShapeDecoration(
                                        color: const Color(0xFF303030),
                                        shape: RoundedRectangleBorder(
                                          side: BorderSide(
                                            width: 1,
                                            color: const Color(0xFFB27B2B),
                                          ),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          dropdownColor: const Color(0xFF424242),
                                          value: selectedStatus,
                                          isExpanded: true,
                                          iconEnabledColor: const Color(0xFFB27B2B),
                                          style: TextStyle(
                                            color: const Color(0xFFB27B2B),
                                            fontSize: 14,
                                            fontFamily: 'Urbanist',
                                            fontWeight: FontWeight.w600,
                                          ),
                                          onChanged: (String? newValue) {
                                            setState(() {
                                              selectedStatus = newValue!;
                                            });
                                          },
                                          items: <String>[
                                            'Cancelled',
                                            'Shipped',
                                            'Pending',
                                            'Delivered',
                                            'Confirmed'
                                          ].map<DropdownMenuItem<String>>((String value) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value),
                                            );
                                          }).toList(),
                                          hint: Text(
                                            'Select Status',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12,),
                              Row(
                                children: [
                                  Text(
                                    "Order Date:  ",
                                    style: TextStyle(
                                      color: Color(0xFFFEEB89),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    orderDetails!.isNotEmpty
                                        ? orderDetails![0]['datetime'] ?? 'Date not available'
                                        : 'Date not available',
                                    style: TextStyle(
                                      color: Color(0xFFE6E6E6),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),

                                ],
                              ),

                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    "Customer Name:  ",
                                    style: TextStyle(
                                      color: Color(0xFFFEEB89),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    orderDetails![0]['name'] ?? 'Customer',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),


                              Divider(thickness: 0.8, color: Color(0xFFFEEB89),),





                              SizedBox(height: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: List.generate(orderDetails!.length, (index) {
                                  var product = orderDetails![index];
                                  return Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: ShapeDecoration(
                                      gradient: LinearGradient(
                                        begin: const Alignment(0.50, -2.87),
                                        end: const Alignment(0.50, 1.00),
                                        colors: [
                                          Colors.white.withOpacity(0.1),
                                          const Color(0x19676767),
                                        ],
                                      ),
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                          width: 0.50,
                                          color: Color(0x5BD4AD55),
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(9),
                                          child: Image.network(
                                            product['product_image'] ?? '',
                                            width: 70,
                                            height: 64,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Image.asset(
                                                'assets/images/crossbranding.png',
                                                width: 70,
                                                height: 64,
                                                fit: BoxFit.cover,
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              Text(
                                                "${index + 1}. ${product['product_name']?.isNotEmpty == true ? product['product_name'] : 'Product name not found'}",
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                "Quantity: ${product['quantity'] ?? 'N/A'}",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                              Text(
                                                "Amount: ₹${product['amount'] ?? 'N/A'}",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ),

                              SizedBox(height: 4,),

                              Divider(thickness: 0.8, color: Color(0xFFFEEB89),),
                              SizedBox(height: 4,),

                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Delivery date : ',
                                      style: TextStyle(
                                        color: Color(0xFFFEEB89),
                                        fontSize: 16,
                                        fontFamily: 'Urbanist',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '$dDate$dTime',
                                      style: const TextStyle(
                                        color: Color(0xFFE6E6E6),
                                        fontSize: 16,
                                        fontFamily: 'Urbanist',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 4,),


                              Divider(thickness: 0.8, color: Color(0xFFFEEB89),),
                              SizedBox(height: 10,),

                              Text(
                                'Delivery address',
                                style: TextStyle(
                                  color: const Color(0xFFFEEB89) /* head */,
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              SizedBox(height: 8),
                              Text(
                                "Address: ${orderDetails![0]['address'] ?? 'No Address Available'}",
                                style: TextStyle(
                                  color: const Color(0xFFE6E6E6) /* white */,
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "City: ${orderDetails![0]['city'] ?? 'N/A'}",
                                style: TextStyle(
                                  color: const Color(0xFFE6E6E6) /* white */,
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "State: ${orderDetails![0]['state'] ?? 'N/A'}",
                                style: TextStyle(
                                  color: const Color(0xFFE6E6E6) /* white */,
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Country: ${orderDetails![0]['country'] ?? 'N/A'}",
                                style: TextStyle(
                                  color: const Color(0xFFE6E6E6) /* white */,
                                  fontSize: 16,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 20),
                              Container(
                                width: double.infinity,
                                decoration: ShapeDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment(0.50, -2.87),
                                    end: Alignment(0.50, 1.00),
                                    colors: [
                                      AppColors.charcoal,
                                      Color(0x19676767)                                  ],
                                  ),
                                  shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                      width: 0.50,
                                      color: const Color(0x5BD4AD55) /* stroke */,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 6,),
                                      Text(
                                        'Bill Summary',
                                        style: TextStyle(
                                          color: const Color(0xFFFEEB89) /* head */,
                                          fontSize: 16,
                                          fontFamily: 'Urbanist',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Item total',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['item_total'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          )
                                        ],
                                      ),
                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'GST',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['gst'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          ),

                                        ],
                                      ),
                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Delivery Charges',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['delivery_charges'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          ),

                                        ],
                                      ),

                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Handling Charges',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['handling_charges'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          ),

                                        ],
                                      ),
                                      SizedBox(height: 3,),

                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Tax (3.5%)',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['vat'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          ),

                                        ],
                                      ),
                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Platform fee',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['platform_fee'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          ),

                                        ],
                                      ),
                                      SizedBox(height: 6,),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 8.0),
                                        child: DottedLine(), // or customize: DottedLine(dotSpacing: 5, dotRadius: 2),
                                      ),
                                      SizedBox(height: 6,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Sub total',
                                            style: TextStyle(
                                              color: const Color(0xFFB27B2B),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w400,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            '₹180',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              color: const Color(0xFFB27B2B),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Coupon applied-SUM20',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),                                        Text(
                                            '₹50',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              color: const Color(0xFFB27B2B),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 3,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Tip',
                                            style: TextStyle(
                                              color: const Color(0xFF999999),
                                              fontSize: 16,
                                              fontFamily: 'Urbanist',
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            "₹${orderDetails![0]['tip'] ?? '0'}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Urbanist',
                                            ),
                                          ),

                                        ],
                                      ),
                                      SizedBox(height: 6,),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 8.0),
                                        child: DottedLine(), // or customize: DottedLine(dotSpacing: 5, dotRadius: 2),
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Total',
                                            style: TextStyle(
                                              color: const Color(0xFFB27B2B),
                                              fontSize: 16,
                                              fontFamily: 'Satoshi',
                                              fontWeight: FontWeight.w400,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                          Text(
                                            '₹180.99',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              color: const Color(0xFFB27B2B),
                                              fontSize: 16,
                                              fontFamily: 'Satoshi',
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 6,),


                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),

                            ],
                          ),
                        ),
                      ),
                    ),
                    // // Add the button here
                    // Padding(
                    //   padding: const EdgeInsets.all(18.0),
                    //   child: ElevatedButton(
                    //     onPressed: () {
                    //       generatePDF(context, orderDetails!); // Generate PDF when the button is clicked
                    //     },
                    //     child: Text("Click to Print"),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(
            height: screenHeight * 0.06,
            child: Container(
              decoration: selectedStatus != null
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
              child: TextButton(
                onPressed: (selectedStatus != null && !isLoading)
                    ? () {
                  updateOrderStatus(
                    widget.orderId!,
                    selectedStatus!,
                    context,
                  );
                }
                    : null, // disables button if isLoading is true or selectedStatus null
                style: TextButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(60),
                  ),
                ),
                child: isLoading
                    ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.black,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  "Update Status",
                  style: TextStyle(
                    color: Colors.black, // Adjust if needed
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
