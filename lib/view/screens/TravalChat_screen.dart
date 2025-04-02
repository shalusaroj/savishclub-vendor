import 'dart:io';

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TravalchatScreen extends StatefulWidget {
  final int supportId;
  TravalchatScreen({required this.supportId});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<TravalchatScreen> {
  List<dynamic> messages = [];
  bool isLoading = true;
  String? error;
  String imageUrl = "";
  String message = "";
  Map<String, dynamic>? queryDetails;
  File? _selectedImage;

  TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchQueryDetails();
  }

  Future<void> fetchQueryDetails() async {
    final String url = "https://www.savieshclub.com/restapi/vendor/travel-support.php?action=get_query_details&support_id=${widget.supportId}";
    try {
      final response = await http.get(Uri.parse(url));
      print("📥 Response Body: ${response.body}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "success") {
          setState(() {
            queryDetails = data["query"];
            messages = [...data["chats"], ...data["documents"]];

            messages.sort((a, b) {
              DateTime dateA = DateTime.parse(a["created_at"] ?? a["uploaded_at"]);
              DateTime dateB = DateTime.parse(b["created_at"] ?? b["uploaded_at"]);
              return dateA.compareTo(dateB);
            });

            isLoading = false;
          });
        } else {
          throw Exception("Failed to fetch query details");
        }
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }


  Future<void> sendMessage() async {
    print("sendMessage function called!");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      print("Vendor ID not found!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    final Map<String, dynamic> requestBody = {
      "support_id": widget.supportId.toString(),
      "sender_type": "vendor",
      "sender_id": vendorId,
      "message": message.isNotEmpty ? message : "Here is my document.",
      "file_name": imageUrl != null ? "uploaded_image.png" : "document.pdf",
      "file_url": imageUrl ?? "https://example.com/document.pdf"
    };

    print("📤 Request Body: ${json.encode(requestBody)}");

    final String url = "https://www.savieshclub.com/restapi/vendor/travel-support.php?action=add_chat";
    final response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: json.encode(requestBody),
    );
    fetchQueryDetails();
    print("📥 Response Body: ${response.body}");
    _messageController.clear();
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      uploadImage();
    }
  }

  Future<void> uploadImage() async {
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
        imageUrl = data['data']['url'];
        setState(() {
          messages.add({
            "sender_type": "Vendor",
            "message": imageUrl,
            "isImage": true,
            "timestamp": DateTime.now().toString()
          });
        });
        sendMessage();
        print("Image uploaded successfully: $imageUrl");
      } else {
        print("Failed to upload image: ${data['message']}");
      }
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  void showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Wrap(
        children: [
          ListTile(
            leading: Icon(Icons.camera),
            title: Text('Camera'),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: Icon(Icons.photo_library),
            title: Text('Gallery'),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Widget buildMessageItem(dynamic message) {
    bool isMe = message["sender_type"] == "Vendor";
    bool isImage = message.containsKey("file_path") && message["file_path"].toString().isNotEmpty;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
          margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isMe ? Colors.orange : Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              isImage
                  ? Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(), // Loader while image is loading
                  Image.network(
                    message["file_path"],
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        width: 50,
                        height: 50,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.error, size: 50, color: Colors.red),
                  ),
                ],
              )
                  : Text(message["message"] ?? ""),
              SizedBox(height: 5),
              Text(
                message["created_at"] ?? message["uploaded_at"] ?? "",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          )

      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Color(0xFFF7871B),
          leading:  IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text("Chat with Support",style: TextStyle(fontSize: 18,color: Colors.white),)),
      body: Column(
        children: [
          if (isLoading)
            Expanded(child: Center(child: CircularProgressIndicator()))
          else if (error != null)
            Expanded(child: Center(child: Text("Error: $error")))
          else ...[
              Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10,),

                    Text("Support Type: ${queryDetails?["support_type"] ?? "N/A"}",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    Text("Description: ${queryDetails?["description"] ?? "N/A"}"),
                    SizedBox(height: 5),
                    Text("Status: ${queryDetails?["status"] ?? "N/A"}",
                        style: TextStyle(color: Colors.grey)),
                    Text("Created At: ${queryDetails?["created_at"] ?? "N/A"}",
                        style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 10,),
                    Divider(),
                  ],
                ),
              ),
              Expanded(
                child: messages.isEmpty
                    ? Center(child: Text("No messages yet."))
                    : ListView.builder(
                  padding: EdgeInsets.all(10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) => buildMessageItem(messages[index]),
                ),
              ),
            ],
          Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.add, color: Colors.orange),
                  onPressed: showImagePickerOptions,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: "Type your message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.orange),
                  onPressed: () {
                    print("Send button pressed: ${_messageController.text}");
                    if (_messageController.text.isNotEmpty) {
                      message = _messageController.text;
                      sendMessage();
                    }
                  },
                )

              ],
            ),
          ),
        ],
      ),
    );
  }
}