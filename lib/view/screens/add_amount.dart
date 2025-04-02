import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:intl/intl.dart';
import 'package:savishclub_vendor/view/screens/transaction_saved.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';


class AddAmountScreen extends StatefulWidget {
  final String partyName;
  final String transactionType;
  final String userId; // ✅ Added userId
  final String? transactionId;


  AddAmountScreen({
    required this.partyName,
    required this.transactionType,
    required this.userId, // ✅ Receive userId
    this.transactionId
  });

  @override
  _AddAmountScreenState createState() => _AddAmountScreenState();
}

class _AddAmountScreenState extends State<AddAmountScreen> {
  TextEditingController _controller = TextEditingController();
  TextEditingController _detailsController = TextEditingController();

  String _expression = ""; // User input
  String _result = ""; // Evaluated result
  bool _isButtonActive = false;
  DateTime? _selectedDate;
  List<File> _images = [];
  File? _selectedImage;
  bool isLoading = false;
  List<String> uploadedImageUrls = [];  // List to store multiple image URLs
  List<dynamic> _selectedImages = [];
  Map<String, dynamic>? user;
  Map<String, dynamic>? transaction;
  List<dynamic>? attachments;
  String _userName = "";
  String transactionType = "";


  @override
  void initState() {
    super.initState();
    fetchTransactions();
    _controller.addListener(_updateButtonState);
  }

  void _updateButtonState() {
    setState(() {
      _isButtonActive = _controller.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateButtonState);
    _controller.dispose();
    super.dispose();
  }

  void _onKeyPressed(String value) {
    setState(() {
      if (value == "C") {
        _expression = "";
        _result = "";
      } else if (value == "=") {
        _evaluateExpression();
      } else {
        _expression += value;
        _evaluateExpression(); // Live update result
      }
    });
  }

  void _evaluateExpression() {
    try {
      Parser p = Parser();
      Expression exp = p.parse(_expression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      setState(() {
        _result = eval.toString(); // Update result dynamically
      });
    } catch (e) {
      setState(() {
        _result = "wait";
      });
    }
  }

  void _saveData() {
    print("Party Name: ${widget.partyName}");
    print("Saved Amount: $_result");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Saved Successfully!")),
    );
  }

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Widget _buildCalculatorButton(String text, {Color? color}) {
    return Expanded(
      child: InkWell(
        onTap: () => _onKeyPressed(text),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 50,
          margin: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color ?? Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Future<void> fetchTransactions() async {
    setState(() {
      isLoading = true;
    });

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/khatabookTransectionID.php?transaction_id=${widget.transactionId}&user_id=${widget.userId}');

    try {
      final response = await http.get(url);
      print('Response fetchTransactionsData: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          user = data['user'];
          transaction = data['transaction'];
          attachments = data['attachments'];

          // ✅ Name ko populate karna
          if (user != null && user!['name'] != null) {
            _userName = user!['name'].toString();
          }


          // ✅ Transaction Type ko populate karna
          if (transaction != null && transaction!['transaction_type'] != null) {
            transactionType = transaction!['transaction_type'].toString();
          }


          // ✅ Amount field ko populate karna
          if (transaction != null && transaction!['amount'] != null) {
            _expression = transaction!['amount'].toString();
            _result = transaction!['amount'].toString();
          }

          // ✅ Details field ko populate karna
          if (transaction != null && transaction!['details'] != null) {
            _detailsController.text = transaction!['details'];
          }

          // ✅ Date field ko populate karna
          if (transaction != null && transaction!['transaction_datetime'] != null) {
            _selectedDate = DateTime.parse(transaction!['transaction_datetime']);
          }

          // ✅ Attachments ko populate karna
          uploadedImageUrls = attachments?.map<String>((attach) => attach['file_url'].toString()).toList() ?? [];

          isLoading = false;
        });
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> updateTransaction() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final Uri url = Uri.parse('https://www.savieshclub.com/restapi/vendor/addKhatabookTransections.php');
    List<String> imageUrls = uploadedImageUrls;



    // ✅ Prepare request body
    final Map<String, dynamic> requestBody = {
      "transaction_id": widget.transactionId,
      "vendor_id": vendorId,
      "user_id": widget.userId,
      "amount": double.tryParse(_result) ?? 0.0,
      "transaction_type": widget.transactionType, // ✅ Corrected transaction type
      "details": _detailsController.text,
      "attachments": imageUrls // ✅ Pass the uploaded image URLs


    };

    print('Request Body: ${jsonEncode(requestBody)}');

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print("Transaction updated successfully!");
      } else {
        print("Failed to update transaction");
      }
    } catch (e) {
      print("Error: $e");
    }
  }



  Future<void> _addTransaction() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/addKhatabookTransections.php');

    List<String> imageUrls = uploadedImageUrls; // ✅ Use uploaded image URLs from API response

    // ✅ Setting transaction_type based on condition
    String transactionStatus = widget.transactionType;
    if (transactionStatus.contains("YOU GAVE")) {
      transactionStatus = "paid";
    } else if (transactionStatus.contains("YOU GOT")) {
      transactionStatus = "received";
    } else {
      transactionStatus = "unknown";
    }

    final Map<String, dynamic> requestBody = {
      "vendor_id": vendorId,
      "user_id": widget.userId,
      "amount": double.tryParse(_result) ?? 0.0,
      "transaction_type": transactionStatus, // ✅ Corrected transaction type
      "details": _detailsController.text,
      "bill_id": "BILL123",
      "order_id": "ORD456",
      "attachments": imageUrls // ✅ Pass the uploaded image URLs
    };

    print('Request Body: ${jsonEncode(requestBody)}');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Transaction added successfully!")),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionSavedScreen(
              result: _result,
              partyName: widget.partyName,
              transactionType: transactionStatus, // ✅ Pass modified transaction type
              userId: widget.userId,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to add transaction")),
        );
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred")),
      );
    }
  }


  Future<void> _pickImage(ImageSource source) async {
    if (isLoading) return; // Prevent multiple uploads at the same time

    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      setState(() {
        _images.add(imageFile);
        uploadedImageUrls.add(""); // Placeholder to show loader
        isLoading = true; // Show preloader while image is uploading
      });

      await uploadImage(imageFile);
    }
  }

  Future<void> uploadImage(File imageFile) async {
    try {
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      print("Image Upload Response: $responseData");

      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        String imageUrl = data['data']['url'];
        setState(() {
          uploadedImageUrls.remove(""); // Remove placeholder
          uploadedImageUrls.add(imageUrl); // Add real image URL
        });
        print("Image uploaded successfully: $imageUrl");
      } else {
        print("Failed to upload image: ${data['message']}");
        setState(() {
          uploadedImageUrls.remove(""); // Remove placeholder if failed
        });
      }
    } catch (e) {
      print('Error uploading image: $e');
      setState(() {
        uploadedImageUrls.remove(""); // Remove placeholder if error occurs
      });
    } finally {
      setState(() {
        isLoading = false; // Hide preloader after upload
      });
    }
  }


  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Take Photo"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "${transactionType == "received" ? "You Got" : "You Gave"} ₹ ${_result.isNotEmpty ? _result : "0"} to ${_userName}",
          style: TextStyle(
            fontSize: 17,
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
        ),


        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8,),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey, width: 0.4),
                bottom: BorderSide(color: Colors.grey, width: 0.4),
              ),
              borderRadius: BorderRadius.circular(10), // Optional: Adjust rounding
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12, // Light shadow effect
                  blurRadius: 6, // Soften the shadow
                  spreadRadius: 2, // Expand the shadow
                  offset: Offset(0, 3), // Position of the shadow
                ),
              ],
            ),

            child: Padding(
              padding: const EdgeInsets.only(left: 15.0,right: 15,top: 8,bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  /// User-entered expression

                  Row(
                    children: [
                      Text(
                        "₹",
                        style: TextStyle(fontSize: 21, color: Colors.green),
                      ),

                      SizedBox(width: 8,),

                      Text(
                        _expression,
                        style: TextStyle(fontSize: 20, color: Colors.black54),
                      ),
                    ],
                  ),


                  SizedBox(height: 5),
                  Divider(thickness: 1,color: Colors.grey[100],),

                  /// Evaluated result
                  Text(
                    _result.isNotEmpty ? "=  $_result" : "",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ],
              ),
            ),
          ),

          if (_result.isNotEmpty) ...[
            SizedBox(height: 15),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Container(
                padding: EdgeInsets.only(left: 12,right: 12,top: 6,bottom: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                ),
                child: TextField(
                  controller: _detailsController,
                  decoration: InputDecoration(
                    hintText: "Enter details (Items, bill no., quantity, etc.)",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: _pickDate,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month, color: Colors.black,size: 13,),
                        SizedBox(width: 5,),

                        Text(_selectedDate == null ? "Select Date" : DateFormat('yyyy-MM-dd').format(_selectedDate!), style: TextStyle(fontSize: 13)),
                        SizedBox(width: 3,),

                        Icon(Icons.arrow_drop_down_sharp, color: Colors.black,size: 13,),

                      ],
                    ),
                  ),
                ),

                InkWell(
                  onTap: isLoading ? null : _showImagePickerOptions, // Disable button while uploading
                  child: Container(
                    padding: EdgeInsets.all(10),
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                    ),
                    child: isLoading
                        ? Center(
                      child: SizedBox(
                        height: 25,
                        width: 25,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                        : Wrap(
                      children: [
                        Icon(Icons.camera_alt, color: Colors.blue),
                        if (uploadedImageUrls.isEmpty)
                          Text(" Attach Bill", style: TextStyle(fontSize: 13, color: Colors.blue)),
                        ...uploadedImageUrls.map((imageUrl) {
                          return imageUrl.isEmpty
                              ? Padding(
                            padding: EdgeInsets.all(2.0),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                              : Padding(
                            padding: EdgeInsets.all(2.0),
                            child: Image.network(imageUrl, width: 20, height: 20, fit: BoxFit.cover),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
          Spacer(),

          Padding(
            padding: const EdgeInsets.only(left: 6.0, right: 6),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_result.isNotEmpty && _result != "Error")
                    ? () async {
                  if (widget.transactionId != null) {
                    // ✅ Call update API if transectionid is not null
                    await updateTransaction();
                  } else {
                    // ✅ Call add API if transectionid is null
                    await _addTransaction();
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TransactionSavedScreen(
                        result: _result,
                        partyName: widget.partyName,
                        transactionType: widget.transactionType,
                        userId: widget.userId,
                      ),
                    ),
                  );
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: (_result.isNotEmpty && _result != "Error") ? Colors.black : Colors.grey,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
                child: Text(
                  widget.transactionId != null ? "Update" : "Save", // ✅ Change button text
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ),

          SizedBox(height: 15),



          /// 📌 **Mini Calculator Keyboard**
          Container(
            width: double.infinity, // Compact size
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Column(
              children: [
                _buildRow(["7", "8", "9", "/"]),
                _buildRow(["4", "5", "6", "*"]),
                _buildRow(["1", "2", "3", "-"]),
                _buildRow(["C", "0", "=", "+"]),
              ],
            ),
          ),

        ],
      ),


    );
  }

  Widget _buildRow(List<String> values) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: values
          .map((value) => _buildCalculatorButton(
        value,
        color: (value == "C")
            ? Colors.red[300]
            : (value == "=")
            ? Colors.green[300]
            : null,
      ))
          .toList(),
    );
  }
}
