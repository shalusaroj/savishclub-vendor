import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/NoInternetScreen.dart';
import 'helper/hasInternetConnection.dart';

class TravalchatScreen extends StatefulWidget {
  final int supportId;
  TravalchatScreen({required this.supportId});

  @override
  _TravalchatScreenState createState() => _TravalchatScreenState();
}

class _TravalchatScreenState extends State<TravalchatScreen> {
  List<dynamic> messages = [];
  bool isLoading = true;
  String? error;
  String imageUrl = "";
  String previewImageUrl = "";
  String message = "";
  Map<String, dynamic>? queryDetails;
  File? _selectedImage;
  bool isSending = false;
  bool isSendEnabled = false;
  int currentPage = 1;
  bool hasMore = true;
  bool isFetchingMore = false;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchQueryDetails(initialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels <=
          _scrollController.position.minScrollExtent + 100 &&
          !isFetchingMore &&
          hasMore) {
        fetchQueryDetails(initialLoad: false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> fetchQueryDetails({bool initialLoad = false, bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                fetchQueryDetails(initialLoad: initialLoad);
              },
            ),
          ),
        );
      }
      return;
    }

    if (initialLoad) {
      currentPage = 1;
      hasMore = true;
      setState(() {
        isLoading = true;
        messages.clear();
      });
    } else {
      isFetchingMore = true;
    }

    final String url =
        "https://www.savieshclub.com/restapi/vendor/travel-support.php?action=get_query_details&support_id=${widget.supportId}&page=$currentPage&limit=10";

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      if (response.statusCode == 200) {
        print("API Response Body: ${response.body}");

        final data = json.decode(response.body);
        if (currentPage == 1) messages.clear();

        if (data["status"] == "success") {
          final newMessages = [...data["chats"], ...data["documents"]];

          setState(() {
            queryDetails ??= data["query"];
            if (initialLoad) {
              messages = newMessages;
            } else {
              messages.insertAll(0, newMessages);
            }

            messages.sort((a, b) {
              DateTime dateA = DateTime.parse(a["created_at"] ?? a["uploaded_at"]);
              DateTime dateB = DateTime.parse(b["created_at"] ?? b["uploaded_at"]);
              return dateA.compareTo(dateB);
            });

            if (newMessages.length < 10) hasMore = false;
            if (!initialLoad) currentPage++;
          });
        } else {
          throw Exception("Failed to fetch query details");
        }
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error: $e");
      if (initialLoad) {
        setState(() {
          error = e.toString();
          isLoading = false;
        });
      }
    } finally {
      setState(() {
        if (initialLoad) isLoading = false;
        isFetchingMore = false;
      });
    }
  }

  Future<void> sendMessage() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                sendMessage();
              },
            ),
          ),
        );
      }
      return;
    }

    if (isSending) return;

    setState(() => isSending = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      setState(() => isSending = false);
      return;
    }

    final Map<String, dynamic> requestBody = {
      "support_id": widget.supportId.toString(),
      "sender_type": "vendor",
      "sender_id": vendorId,
      "message": message.isNotEmpty ? message : "",
      "file_name": imageUrl.isNotEmpty ? "" : "",
      "file_url": imageUrl.isNotEmpty ? imageUrl : ""
    };

    try {
      final response = await http.post(
        Uri.parse("https://www.savieshclub.com/restapi/vendor/travel-support.php?action=add_chat"),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        await fetchQueryDetails(initialLoad: true);
        _messageController.clear();
        message = "";
        imageUrl = "";
        previewImageUrl = "";
        isSendEnabled = false;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send message")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error sending message: $e")),
      );
    } finally {
      setState(() => isSending = false);
    }
  }

  Future<void> pickImage(ImageSource source) async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                pickImage(source);
              },
            ),
          ),
        );
      }
      return;
    }

    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
      await uploadImage();
    }
  }

  Future<void> uploadImage() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                uploadImage();
              },
            ),
          ),
        );
      }
      return;
    }

    if (_selectedImage == null) return;
    setState(() => isLoading = true);

    try {
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        setState(() {
          imageUrl = data['data']['url'];
          previewImageUrl = imageUrl;
          isSendEnabled = true;
        });
      } else {
        print("Image upload failed: ${data['message'] ?? 'Unknown error'}");
      }
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void showImagePreviewDialog(String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 350,
              width: 250,
              child: Image.network(url, fit: BoxFit.fill),
            ),
            SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Close", style: TextStyle(color: Color(0xFFB37C2C))),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMessageItem(dynamic message) {
    bool isMe = message["sender_type"].toString().toLowerCase() == "vendor";
    bool isImage = message.containsKey("file_path") && message["file_path"].toString().isNotEmpty;
    bool isText = message.containsKey("message") && message["message"].toString().trim().isNotEmpty;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: isMe
              ? LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
          )
              : null,
          color: isMe ? null : Color(0xFF303030),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (isImage)
              GestureDetector(
                onTap: () => showImagePreviewDialog(message["file_path"]),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    message["file_path"],
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.error, size: 50, color: Colors.red),
                  ),
                ),
              ),
            if (isImage && isText) SizedBox(height: 8),
            if (isText)
              Text(
                message["message"],
                style: TextStyle(
                  color: const Color(0xFF545454),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),
            SizedBox(height: 5),
            Text(
              message["created_at"] ?? message["uploaded_at"] ?? "",
              style: TextStyle(color: Color(0xFF757474), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String get status => queryDetails?["status"] ?? "No status";
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {

      case "rejected":
        return Colors.red;
      case "in progress":
        return Colors.blue;
      case "pending":
        return Colors.amber; // or whatever the current color is
      default:
        return Colors.green;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Color(0xFF303030),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Color(0xFFD4AD55), size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Chat with Support", style: TextStyle(fontSize: 18, color: Color(0xFFD4AD55))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (isLoading)
              Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.yellowHead,)))
            else if (error != null)
              Expanded(child: Center(child: Text("Error: $error", style: TextStyle(color: Colors.white))))
            else ...[
                Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Support Type: ${queryDetails?["support_type"] ?? "N/A"}",
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      SizedBox(height: 5),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                                text: "Description: ",
                                style: TextStyle(color: Color(0xFFE6E6E6), fontWeight: FontWeight.w700)),
                            TextSpan(
                                text: queryDetails?["description"] ?? "N/A",
                                style: TextStyle(color: Color(0xFF999999))),
                          ],
                        ),
                      ),
                      Text(
                        "Status: $status",
                        style: TextStyle(
                          color: getStatusColor(status),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text("Created At: ${queryDetails?["created_at"] ?? "N/A"}",
                          style: TextStyle(color: Color(0xFF999999), fontSize: 12)),
                      Divider(color: Colors.grey[100]),
                    ],
                  ),
                ),
                Expanded(
                  child: messages.isEmpty
                      ? Center(child: Text("No messages yet.", style: TextStyle(color: Colors.white)))
                      : ListView.builder(
                    controller: _scrollController,
                    reverse: true,
                    padding: EdgeInsets.all(10),
                    itemCount: messages.length,
                    itemBuilder: (context, index) =>
                        buildMessageItem(messages[messages.length - 1 - index]),
                  ),
                ),
              ],
            if (previewImageUrl.isNotEmpty)
              Container(
                margin: EdgeInsets.only(bottom: 10),
                padding: EdgeInsets.all(8),
                color: Colors.grey[900],
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => showImagePreviewDialog(previewImageUrl),
                      child: Image.network(previewImageUrl, width: 50, height: 50, fit: BoxFit.cover),
                    ),
                    SizedBox(width: 10),
                    Text("Image ready to send", style: TextStyle(color: Colors.white)),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: () => setState(() {
                        previewImageUrl = "";
                        imageUrl = "";
                        isSendEnabled = _messageController.text.trim().isNotEmpty;
                      }),
                    ),
                  ],
                ),
              ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      onChanged: (text) {
                        setState(() {
                          message = text.trim();
                          isSendEnabled = message.isNotEmpty || imageUrl.isNotEmpty;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Type your message...",
                        filled: true,
                        fillColor: Colors.grey,
                        suffixIcon: IconButton(
                          icon: Icon(Icons.attachment, color: AppColors.yellowHead),
                          onPressed: () => pickImage(ImageSource.gallery),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(80),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: isSendEnabled
                        ? () {
                      sendMessage();
                      setState(() {
                        isSendEnabled = false;
                      });
                    }
                        : () {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Please type a message or attach an image.")),
                      );
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      width: 49,
                      height: 49,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isSendEnabled
                            ? LinearGradient(
                          colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
                        )
                            : LinearGradient(
                          colors: [Colors.grey.shade800, Colors.grey.shade600],
                        ),
                      ),
                      child: Icon(Icons.send, color: isSendEnabled ? Colors.black : Colors.grey),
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
