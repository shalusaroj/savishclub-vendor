import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:savishclub_vendor/view/screens/my_orders.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';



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
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getOrderDetails.php?orderid=$orderId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        print("Response Body order details: ${response.body}");
        var data = json.decode(response.body);

        setState(() {
          orderDetails = data['orders'] ?? [];
          // Set the selectedStatus to the current order status from the response
          if (orderDetails != null && orderDetails!.isNotEmpty) {
            selectedStatus = orderDetails![0]['status'];
          }
        });
      } else {
        print('Failed to load order details: ${response.statusCode}');
      }
    } catch (e) {
      print("Error occurred: $e");
    }
  }

  Future<void> updateOrderStatus(String orderId, String status, BuildContext context) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/updateOrderStatus.php');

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

      setState(() {
        isLoading = false; // Hide loader
      });

      if (response.statusCode == 200) {
        print("Order status updated successfully");

        // Optionally, you can refresh the order details or show a success message
        fetchOrderDetails(orderId);  // Re-fetch order details to get updated status

        // Navigate to My Orders screen after success
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MyOrder(),  // Replace with your "My Orders" screen widget
          ),
        );
      } else {
        print('Failed to update order status: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        isLoading = false; // Hide loader in case of error
      });
      print("Error occurred while updating order status: $e");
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

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 22, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "PRODUCT DETAILS",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())  // Loader shows when data is loading
          : orderDetails == null || orderDetails!.isEmpty  // Check if the orderDetails list is empty
          ? Center(child: Text("No order details available.")) // Show message if no details
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 3,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 21.0, right: 21, top: 10, bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order Date: ",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          DropdownButton<String>(
                            value: selectedStatus,
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedStatus = newValue;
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
                              style: TextStyle(color: Colors.black54),
                            ),
                          ),


                        ],
                      ),
                      Text(
                        orderDetails!.isNotEmpty
                            ? orderDetails![0]['datetime'] ?? 'Date not available'
                            : 'Date not available',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Divider(thickness: 0.8, color: Colors.grey),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Order ID: ${widget.orderId}",
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                "Customer Name: ",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                orderDetails![0]['name'] ?? 'Customer',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Divider(thickness: 0.8, color: Colors.grey),
                      SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(orderDetails!.length, (index) {
                            var product = orderDetails![index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${index + 1}. ${product['product_name']?.isNotEmpty == true ? product['product_name'] : 'Product name not found'}",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  "Quantity: ${product['quantity'] ?? 'N/A'}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                Text(
                                  "Amount: ₹${product['amount'] ?? 'N/A'}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                Divider(thickness: 0.8, color: Colors.grey),
                              ],
                            );
                          }),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 18.0, right: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Shipping Address",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Address: ${orderDetails![0]['address'] ?? 'No Address Available'}",
                              style: TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                            Text(
                              "City: ${orderDetails![0]['city'] ?? 'N/A'}",
                              style: TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                            Text(
                              "State: ${orderDetails![0]['state'] ?? 'N/A'}",
                              style: TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                            Text(
                              "Country: ${orderDetails![0]['country'] ?? 'N/A'}",
                              style: TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Add the button here
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: ElevatedButton(
                onPressed: () {
                  generatePDF(context, orderDetails!); // Generate PDF when the button is clicked
                },
                child: Text("Click to Print"),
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
            height: screenHeight * 0.08,
            child: TextButton(
              onPressed: () {
                if (selectedStatus != null) {
                  updateOrderStatus(
                    widget.orderId!,
                    selectedStatus!,
                    context,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please select a status!')),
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
                "Update Product",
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
    );
  }
}
