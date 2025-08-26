import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:intl/intl.dart';
import 'package:savishclub_vendor/view/screens/transaction_saved.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/coloors.dart';
import 'helper/hasInternetConnection.dart';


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
  bool _isKeyboardActive = false;
  final FocusNode _detailsFocusNode = FocusNode();
  bool _isButtonDisabled = false;


  @override
  void initState() {
    super.initState();
    fetchTransactions();
    _controller.addListener(_updateButtonState);
    _selectedDate = DateTime.now(); // Set today's date as default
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
      } else if (value == "⌫") {
        if (_expression.isNotEmpty) {
          // Remove last character
          _expression = _expression.substring(0, _expression.length - 1);
          _evaluateExpression();
        }
      } else {
        _expression += value;
        _evaluateExpression();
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

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.yellowHead,      // Header, selected date circle
              onPrimary: Colors.black,            // Text inside selected circle
              surface: Colors.black,              // Calendar background
              onSurface: AppColors.yellowHead,    // Default date text color
            ),
            dialogBackgroundColor: Colors.black, // Entire dialog background
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.yellowHead, // OK / Cancel buttons
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _openImagePreview(String imageUrl, int index) {
    PageController _pageController = PageController(initialPage: index);
    int currentPage = index;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: MediaQuery.of(context).size.height * 0.5,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.yellowHead, width: 1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: uploadedImageUrls.length,
                            onPageChanged: (page) {
                              setModalState(() => currentPage = page);
                            },
                            itemBuilder: (context, i) {
                              return InteractiveViewer(
                                child: Image.network(
                                  uploadedImageUrls[i],
                                  fit: BoxFit.contain,
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Delete Button (top-right)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            setState(() {
                              uploadedImageUrls.removeAt(currentPage);
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black,
                            ),
                            child: Icon(Icons.delete, color: AppColors.yellowHead, size: 24),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Dot Indicator
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: uploadedImageUrls.length,
                    effect: WormEffect(
                      dotColor: Colors.grey.shade400,
                      activeDotColor: AppColors.yellowHead,
                      dotHeight: 8,
                      dotWidth: 8,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Close Button
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Close',
                      style: TextStyle(
                        color: AppColors.yellowHead,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCalculatorButton(
      String text, {
        Color? color,
        Color? textColor,
      }) {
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
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor ?? Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> fetchTransactions({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchTransactions();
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
        'https://www.savieshclub.com/restapi/vendor/khatabookTransectionID.php?transaction_id=${widget.transactionId}&user_id=${widget.userId}');

    try {
      final response = await http.get(url, headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      });

      print('Response fetchTransactionsData: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          user = data['user'];
          transaction = data['transaction'];
          attachments = data['attachments'];

          if (user != null && user!['name'] != null) {
            _userName = user!['name'].toString();
          }
          if (transaction != null && transaction!['transaction_type'] != null) {
            transactionType = transaction!['transaction_type'].toString();
          }
          if (transaction != null && transaction!['amount'] != null) {
            _expression = transaction!['amount'].toString();
            _result = transaction!['amount'].toString();
          }
          if (transaction != null && transaction!['details'] != null) {
            _detailsController.text = transaction!['details'];
          }
          if (transaction != null && transaction!['transaction_datetime'] != null) {
            _selectedDate = DateTime.parse(transaction!['transaction_datetime']);
          }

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

  Future<void> updateTransaction({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                updateTransaction();
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    final Uri url = Uri.parse('https://www.savieshclub.com/restapi/vendor/addKhatabookTransections.php');
    List<String> imageUrls = uploadedImageUrls;

    final Map<String, dynamic> requestBody = {
      "transaction_id": widget.transactionId,
      "vendor_id": vendorId,
      "user_id": widget.userId,
      "amount": double.tryParse(_result) ?? 0.0,
      "transaction_type": widget.transactionType,
      "details": _detailsController.text,
      "attachments": imageUrls,
      "transaction_datetime": DateFormat('yyyy-MM-dd').format(_selectedDate ?? DateTime.now()),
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
        _showDialog(
          context,
          title: "Success",
          content: "Transaction updated successfully!",
          onOkay: () {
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
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update transaction")),
        );
        setState(() => _isButtonDisabled = false);
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred")),
      );
      setState(() => _isButtonDisabled = false);
    }
  }

  Future<void> _addTransaction({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _addTransaction();
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || widget.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Missing vendor or user ID")),
      );
      return;
    }

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/addKhatabookTransections.php');

    List<String> imageUrls = uploadedImageUrls;
    String transactionStatus = widget.transactionType;

    if (transactionStatus.contains("YOU GAVE")) {
      transactionStatus = "paid";
    } else if (transactionStatus.contains("YOU GOT")) {
      transactionStatus = "received";
    } else {
      transactionStatus = "unknown";
    }

    final Map<String, dynamic> requestBody = {
      "vendor_id": vendorId.toString(),
      "user_id": widget.userId.toString(),
      "amount": _result,
      "transaction_type": transactionStatus,
      "details": _detailsController.text,
      "bill_id": "BILL123",
      "order_id": "ORD456",
      "transaction_datetime": DateFormat('yyyy-MM-dd').format(_selectedDate ?? DateTime.now()),
    };

    if (imageUrls.isNotEmpty) {
      requestBody["attachments"] = imageUrls;
    }

    final jsonBody = jsonEncode(requestBody);
    print('📤 Sending Request to $url');
    print('📝 Request Body: $jsonBody');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      print('📬 Response Status: ${response.statusCode}');
      print('📬 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data["success"] == true) {
          _showDialog(
            context,
            title: "Success",
            content: "Transaction added successfully!",
            onOkay: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TransactionSavedScreen(
                    result: _result,
                    partyName: widget.partyName,
                    transactionType: transactionStatus,
                    userId: widget.userId,
                  ),
                ),
              );
            },
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Something went wrong. Try again.")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to add transaction")),
        );
      }
    } catch (e) {
      print('❌ Exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred")),
      );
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
      // Step 1: Decode and fix orientation
      final bytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(Uint8List.fromList(bytes));

      if (originalImage == null) {
        print("❌ Failed to decode image.");
        setState(() {
          uploadedImageUrls.remove(""); // Remove placeholder
        });
        return;
      }

      final fixedImage = img.bakeOrientation(originalImage);
      final fixedBytes = Uint8List.fromList(img.encodeJpg(fixedImage));

      // Step 2: Write corrected image to a temp file
      final tempDir = imageFile.parent;
      final fixedImageFile = await File(
        '${tempDir.path}/fixed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ).writeAsBytes(fixedBytes);

      // Step 3: Upload the corrected image
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', fixedImageFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      print("📤 Image Upload Response: $responseData");

      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        String imageUrl = data['data']['url'];
        setState(() {
          uploadedImageUrls.remove(""); // Remove placeholder
          uploadedImageUrls.add(imageUrl); // Add real image URL
        });
        print("✅ Image uploaded successfully: $imageUrl");
      } else {
        print("❌ Upload failed: ${data['message']}");
        setState(() {
          uploadedImageUrls.remove(""); // Remove placeholder if failed
        });
      }
    } catch (e) {
      print('🔥 Error uploading image: $e');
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
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0.50, -1.64),
              end: Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
          ),
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt,color: Color(0xFFB37C2C),),
                title: Text("Take Photo",style: TextStyle(fontSize: 13,color: Colors.grey),),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library,color: Color(0xFFB37C2C),),
                title: Text("Choose from Gallery",style: TextStyle(fontSize: 13,color: Colors.grey),),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(List<String> values) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: values.map((value) {
        return _buildCalculatorButton(
          value,
          color: (value == "C")
              ? Colors.redAccent.withOpacity(0.8)
              : (value == "=")
              ? Colors.greenAccent.withOpacity(0.8)
              : const Color(0xFF2C2C2E),
          textColor: (value == "C" || value == "=")
              ? Colors.black
              : Colors.white,
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "${transactionType == "received" ? "You Got" : "You Gave"} ₹ ${_result.isNotEmpty ? _result : "0"} to $_userName",
          style: TextStyle(
            color: const Color(0xFFFEEB89),
            fontSize: 20,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Color(0xFFD4AD55)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: AppColors.yellowHead),
      )
          : SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8),
              _buildAmountCard(),
              if (_result.isNotEmpty) ...[
                SizedBox(height: 15),
                _buildDetailsInput(),
                if (_isKeyboardActive) _buildHideKeyboardButton(),
                SizedBox(height: 15),
                _buildDateAndBillRow(),
              ],
              SizedBox(height: _isKeyboardActive ? 15 : 0),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  Widget _buildAmountCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey, width: 0.4),
          bottom: BorderSide(color: Colors.grey, width: 0.4),
        ),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            spreadRadius: 2,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text("\u20b9", style: TextStyle(fontSize: 21, color: Colors.green)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _expression.isEmpty ? "Please enter amount" : _expression,
                    style: TextStyle(
                      fontSize: 20,
                      color: _expression.isEmpty ? Colors.grey : Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Divider(thickness: 1, color: Colors.grey[100]),
            Text(
              _result.isNotEmpty ? "=  $_result" : "",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsInput() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
        ),
        child: TextField(
          controller: _detailsController,
          focusNode: _detailsFocusNode,
          readOnly: !_isKeyboardActive,
          decoration: InputDecoration(
            hintText: "Enter details (Items, bill no., quantity, etc.)",
            border: InputBorder.none,
          ),
          onTap: () {
            setState(() {
              _isKeyboardActive = true;
            });
          },
          onEditingComplete: () {
            _detailsFocusNode.unfocus();
            setState(() {
              _isKeyboardActive = false;
            });
          },
        ),
      ),
    );
  }

  Widget _buildHideKeyboardButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextButton.icon(
        onPressed: () {
          FocusScope.of(context).unfocus();
          setState(() {
            _isKeyboardActive = false;
          });
        },
        icon: Icon(Icons.keyboard_hide),
        label: Text("Back to Calculator"),
      ),
    );
  }

  Widget _buildDateAndBillRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildDatePicker(),
        _buildBillAttachment(),
      ],
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _pickDate,
      child: Container(
        padding: EdgeInsets.all(10),
        margin: EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Color(0xFFD5953B),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month, color: Colors.black, size: 13),
            SizedBox(width: 5),
            Text(
              _selectedDate == null ? "Select Date" : DateFormat('yyyy-MM-dd').format(_selectedDate!),
              style: TextStyle(fontSize: 13),
            ),
            SizedBox(width: 3),
            Icon(Icons.arrow_drop_down_sharp, color: Colors.black, size: 13),
          ],
        ),
      ),
    );
  }

  Widget _buildBillAttachment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: isLoading ? null : _showImagePickerOptions,
          child: Container(
            padding: EdgeInsets.all(10),
            margin: EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Color(0xFFD5953B),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment(0.50, -1.64),
                      end: Alignment(0.50, 1.00),
                      colors: [
                        Colors.white.withAlpha(153),
                        const Color(0x19676767),
                      ],
                    ),
                  ),
                  child: Icon(Icons.camera_alt, color: Colors.black, size: 18),
                ),
                SizedBox(width: 6),
                Text(
                  uploadedImageUrls.isEmpty ? "Update Bill" : "Attach Bill",
                  style: TextStyle(fontSize: 13, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
        if (isLoading)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.yellowHead,
              ),
            ),
          ),
        if (!isLoading && uploadedImageUrls.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ...uploadedImageUrls.asMap().entries.take(3).map((entry) {
                  int index = entry.key;
                  String imageUrl = entry.value;
                  return GestureDetector(
                    onTap: () => _openImagePreview(imageUrl, index),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.yellowHead, width: 2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                  );
                }).toList(),
                if (uploadedImageUrls.length > 3)
                  GestureDetector(
                    onTap: () => _openImagePreview(uploadedImageUrls[3], 3),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '+${uploadedImageUrls.length - 3}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    final bool isButtonActive = _result.isNotEmpty &&
        _result != "Error" &&
        !_isButtonDisabled &&
        !isLoading;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom > 0
            ? MediaQuery.of(context).viewInsets.bottom
            : 0,
      ),
      child: Container(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              AppColors.charcoalDark,
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                child: InkWell(
                  onTap: isButtonActive
                      ? () async {
                    setState(() {
                      _isButtonDisabled = true;
                    });

                    if (widget.transactionId != null) {
                      await updateTransaction();
                    } else {
                      await _addTransaction();
                    }

                    setState(() {
                      _isButtonDisabled = false;
                    });
                  }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: isButtonActive
                          ? LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      )
                          : LinearGradient(
                        colors: [Colors.grey, Colors.grey],
                      ),
                      borderRadius: BorderRadius.circular(80),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.transactionId != null ? "Update" : "Save",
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
            ),
            if (!_isKeyboardActive) ...[
              _buildRow(["7", "8", "9", "/"]),
              _buildRow(["4", "5", "6", "*"]),
              _buildRow(["1", "2", "3", "-"]),
              _buildRow(["C", "0", "⌫", "+"]),
              _buildRow(["="]),
            ],
          ],
        ),
      ),
    );
  }


}
