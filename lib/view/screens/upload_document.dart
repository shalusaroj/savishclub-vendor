import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class UploadedDocumentScreen extends StatefulWidget {
  const UploadedDocumentScreen({Key? key}) : super(key: key);

  @override
  State<UploadedDocumentScreen> createState() => _UploadedImagesScreenState();
}

class _UploadedImagesScreenState extends State<UploadedDocumentScreen> {
  List<dynamic> uploadedFiles = [];
  bool isLoading = true;
  File? _selectedImage;
  final TextEditingController _textController = TextEditingController();
  Map<String, bool> selectedFiles = {};
  String documentName = "";


  @override
  void initState() {
    super.initState();
    fetchUploadedDocuments();
  }

  Future<void> fetchUploadedDocuments() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('🔍 Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    var url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getseobyvendorid.php');
    var requestBody = jsonEncode({"vendorId": vendorId});

    print("📤 Sending Request to: $url");
    print("📦 Request Body: $requestBody");

    try {
      var response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: requestBody,
      );

      print("🔄 Response Status: ${response.statusCode}");
      print("📩 Full Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        print("✅ Parsed Response Data: $data");

        List<dynamic> documents = [];
        if (data['status'] == 'success' && data.containsKey('documents')) {
          if (data['documents'] is List) {
            documents = List<dynamic>.from(data['documents']);
          } else {
            print("⚠️ Warning: Expected a List but got ${data['documents']}");
          }
        }

        // Assign default values for null fields
        for (var doc in documents) {
          doc['document_name'] = doc['document_name'] ?? "Unknown Document";
          doc['uploaded'] = doc['uploaded'] ?? false;
          doc['url'] = doc['url'] ?? "";
          doc['mediaType'] = doc['mediaType'] ?? "";
          doc['remarks'] = doc['remarks'] ?? "";

          doc['status'] = doc['status'] ?? "pending";
        }

        setState(() {
          uploadedFiles = documents.isNotEmpty ? documents : [];
          isLoading = false;
        });

        print("📂 Final Parsed Documents List: $uploadedFiles");
      } else {
        print("❌ Failed to fetch data. Status Code: ${response.statusCode}");
        setState(() {
          uploadedFiles = [];
          isLoading = false;
        });
      }
    } catch (error) {
      print("⚠️ Error fetching uploaded documents: $error");
      setState(() {
        uploadedFiles = [];
        isLoading = false;
      });
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    setState(() {
      _selectedImage = File(file.path);
    });
  }

  Future<void> uploadImage() async {
    if (_selectedImage == null) return;

    setState(() => isLoading = true);
    try {
      // Compress image
      File compressedFile = await ImageCompressor.compressImage(_selectedImage!);

      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', compressedFile.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var data = jsonDecode(responseData);
        if (data['status'] == 'success') {
          await addDocument(data['data']['url']);
        }
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        isLoading = false;
        _selectedImage = null;
      });
    }
  }

  Future<void> addDocument(String url,) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    var urlAPI = Uri.parse('https://www.savieshclub.com/restapi/vendor/createvendorseo.php');
    await http.post(urlAPI,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "vendorId": vendorId,
          "url": url,
          "text": documentName,  // 👈 Replace text with document_name
          "mediaType": "image",
          "updatedby": "admin"
        }));
    fetchUploadedDocuments();
  }

  Future<void> deleteDocument(String id) async {
    var url = Uri.parse('https://www.savieshclub.com/restapi/vendor/deleteseobyid.php');
    await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"id": id}));
    fetchUploadedDocuments();
  }

  void showImagePreview(String url, String text) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(url, fit: BoxFit.cover, width: 200, height: 200),
            SizedBox(height: 10),
            Text(
              text,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Close"),
          ),
        ],
      ),
    );
  }

  void showDeleteConfirmation(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Item"),
        content: Text("Are you sure you want to delete this item?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              deleteDocument(id);
              Navigator.pop(context);
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: LayoutBuilder(
          builder: (context, constraints) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Uploaded Documents",
                    style: TextStyle(fontSize: 20, color: Colors.white), // Make text larger and ensure color is white
                  ),
                ],
              ),
            );
          },
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 25, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : uploadedFiles.isEmpty
                ? const Center(child: Text("No images uploaded yet."))
                : ListView.builder(
              itemCount: uploadedFiles.length,
              itemBuilder: (context, index) {
                var file = uploadedFiles[index];
                return Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Checkbox with color indicator
                        // Checkbox(
                        //   value: file['uploaded'] ?? false, // Checkbox checked if uploaded is true
                        //   onChanged: null, // Non-interactable checkbox
                        //   checkColor: Colors.white,
                        //   fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                        //     switch (file['status']) {
                        //       case 'pending':
                        //         return Colors.yellow;
                        //       case 'rejected':
                        //         return Colors.red;
                        //       case 'approved':
                        //         return Colors.green;
                        //       default:
                        //         return Colors.grey;
                        //     }
                        //   }),
                        // ),

                        // Document Upload Box (with image preview)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: GestureDetector(
                            onTap: () async {
                              await pickImage(); // Function to pick an image
                              setState(() {
                                documentName = file['document_name'] ?? "Unknown Document"; // Update document name
                              });
                            },
                            child: Container(
                              height: 70,
                              width: 70,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey, width: 1),
                              ),
                              child: file['url'] != null && file['url'].isNotEmpty
                                  ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  file['url'],
                                  height: 70,
                                  width: 70,
                                  fit: BoxFit.cover,
                                ),
                              )
                                  : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, size: 30, color: Colors.black54),
                                  Text(
                                    "Upload",
                                    style: TextStyle(fontSize: 12, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 15), // Space between image and text

                        // Document Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Document Name with Title
                              
                              Text.rich(
                                TextSpan(
                                  children: [
                                    if ((file['document_name'] ?? "").isNotEmpty) ...[
                                      TextSpan(
                                        text: (file['document_name'] ?? "")
                                            .replaceAll(RegExp(r"\(.*?\)"), '') // Removes text inside brackets
                                            .trim(), // Trim any extra spaces
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold, // Bold for text outside brackets
                                          color: Colors.black,
                                        ),
                                      ),
                                      if (RegExp(r"\(.*?\)").hasMatch(file['document_name'] ?? ""))
                                        TextSpan(
                                          text: "\n" + // ✅ Moves the bracket text to the next line
                                              (RegExp(r"\(.*?\)").firstMatch(file['document_name'] ?? "")?.group(0) ?? ""),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w400, // Normal weight for text inside brackets
                                            color: Colors.black45,
                                          ),
                                        ),
                                    ] else
                                      TextSpan(
                                        text: "No Description",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold, // Bold for default text
                                          color: Colors.black,
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 5),

                              // Status Message
                              Text(
                                "Status",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                _getStatusText(file['status']), // Dynamic Status Text
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: _getStatusColor(file['status']),
                                ),
                              ),
                              const SizedBox(height: 5),

                              // Remarks with heading
                              Text(
                                "Remarks",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                file['remarks'] ?? "No remarks available",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Delete Icon
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => showDeleteConfirmation(file['id'].toString()),
                        ),
                      ],
                    ),
                  ),
                );


              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (_selectedImage != null) ...[
                  const SizedBox(height: 10),
                  Image.file(_selectedImage!, height: 100, width: 100, fit: BoxFit.cover),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (uploadedFiles.isNotEmpty) {
                        String documentName = uploadedFiles.first['document_name'] ?? "Unknown Document";
                        uploadImage();
                      } else {
                        print("⚠️ No documents available to fetch document_name.");
                      }
                    },
                    child: const Text(
                      'Upload',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      minimumSize: Size(double.infinity, 50),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Returns status message based on file status
String _getStatusText(String? status) {
  switch (status) {
    case 'pending':
      return "Pending Approval";
    case 'rejected':
      return "Rejected - Please re-upload";
    case 'approved':
      return "Approved!";
    default:
      return "Document Not Uploaded";
  }
}

// Returns color based on file status
Color _getStatusColor(String? status) {
  switch (status) {
    case 'pending':
      return Colors.orange;
    case 'rejected':
      return Colors.red;
    case 'approved':
      return Colors.green;
    default:
      return Colors.black54;
  }
}


class ImageCompressor {
  /// Returns the new compressed file.
  static Future<File> compressImage(File imageFile, {int width = 1000, int quality = 95}) async {
    final bytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);

    if (image == null) return imageFile; // Return original if decoding fails

    // Resize the image while maintaining aspect ratio
    img.Image resizedImage = img.copyResize(image, width: width);

    // Encode the image as high-quality JPG (change to PNG if needed)
    List<int> compressedBytes = img.encodeJpg(resizedImage, quality: quality);

    // Save the compressed image to a temporary file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/compressed_image.jpg');
    await tempFile.writeAsBytes(compressedBytes);

    return tempFile;
  }
}
