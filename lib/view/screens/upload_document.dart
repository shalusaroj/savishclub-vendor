import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/documentstuts.dart';
import '../../widgets/uploadimage.dart';
import '../../widgets/coloors.dart';
import 'helper/hasInternetConnection.dart';

class UploadedDocumentScreen extends StatefulWidget {
  const UploadedDocumentScreen({Key? key}) : super(key: key);

  @override
  State<UploadedDocumentScreen> createState() => _UploadedImagesScreenState();
}

class _UploadedImagesScreenState extends State<UploadedDocumentScreen> {
  List<dynamic> uploadedFiles = [];
  bool isLoading = true;
  File? _selectedImage;
  String documentName = "";
  Map<int, bool> expandedRemarks = {};
  bool _isUploading = false;



  @override
  void initState() {
    super.initState();
    fetchUploadedDocuments();
  }

  Future<void> fetchUploadedDocuments() async {
    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);
              fetchUploadedDocuments(); // Retry
            },
          ),
        ),
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      return;
    }

    var url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getDocumentsbyvendorid.php');
    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      },
      body: jsonEncode({"vendorId": vendorId}),
    );

    // 🔍 Log the raw response body
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      List<dynamic> documents = [];

      if (data['status'] == 'success' && data.containsKey('documents')) {
        if (data['documents'] is List) {
          documents = List<dynamic>.from(data['documents']);
        }
      }

      for (var doc in documents) {
        doc['document_name'] = doc['document_name'] ?? "Unknown Document";
        doc['uploaded'] = doc['uploaded'] ?? false;
        doc['url'] = doc['url'] ?? "";
        doc['mediaType'] = doc['mediaType'] ?? "";
        doc['remarks'] = doc['remarks'] ?? "";
        doc['status'] = doc['status'] ?? "pending";
      }

      setState(() {
        uploadedFiles = documents;
        isLoading = false;
      });
    } else {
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

    if (!await hasInternetConnection()) {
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
      return;
    }

    try {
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

          if (context.mounted) {
            _showDialog(
              context,
              title: 'Success',
              content: 'Image uploaded successfully!',
              onOkay: () {
                Navigator.of(context).pop();
              },
            );
          }
        }
      }
    } catch (e) {
      print("Error uploading image: $e");
    } finally {
      // No need to set isLoading
      setState(() {
        _selectedImage = null;
        _isUploading = false;
      });
    }
  }

  Future<void> addDocument(String url) async {

    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);
              addDocument(url); // Retry with same URL
            },
          ),
        ),
      );
      return;
    }


    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) return;

    var bodyData = {
      "vendorId": vendorId,
      "url": url,
      "text": documentName,
      "mediaType": "image",
      "updatedby": "admin"
    };

    var response = await http.post(
      Uri.parse('https://www.savieshclub.com/restapi/vendor/createvendorDocuments.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(bodyData),
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        fetchUploadedDocuments();
      }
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
                    onPressed: onOkay, // 🔄 Just call the provided callback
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: Column(
        children: [
          SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                BackButtonWidget(),
                SizedBox(width: 40),
                Text(
                  'Uploaded document',
                  style: TextStyle(
                    color: const Color(0xFFFEEB89),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
                : uploadedFiles.isEmpty
                ? Center(
              child: Text(
                "No images uploaded yet.",
                style: TextStyle(color: Colors.white),
              ),
            )
                : ListView.builder(
              itemCount: uploadedFiles.length,
              itemBuilder: (context, index) {
                var file = uploadedFiles[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
                  child: Container(
                    decoration: ShapeDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0.5, -1.64),
                        end: Alignment(0.5, 1.0),
                        colors: [AppColors.charcoal, AppColors.charcoalDark],
                      ),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(width: 0.5, color: const Color(0x5BD4AD55)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if ((file['url'] ?? '').isNotEmpty) {
                                showDialog(
                                  context: context,
                                  builder: (_) => Dialog(
                                    backgroundColor: Colors.transparent,
                                    insetPadding: EdgeInsets.all(10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: Colors.black,
                                      ),
                                      padding: EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Container(
                                              height: 400,
                                              width: double.infinity,
                                              child: Image.network(
                                                file['url'],
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          TextButton(
                                            onPressed: () => Navigator.of(context).pop(),
                                            child: Text(
                                              "Close",
                                              style: TextStyle(
                                                color: AppColors.yellowHead,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 106,
                                height: 200,
                                color: const Color(0xFF545454),
                                child: (file['url'] ?? '').isNotEmpty
                                    ? Image.network(
                                  file['url'],
                                  width: 106,
                                  height: 200,
                                  fit: BoxFit.cover,
                                )
                                    : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add, size: 30, color: Colors.black54),
                                    Text("Upload", style: TextStyle(color: Colors.black54)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: (file['document_name'] ?? "")
                                            .replaceAll(RegExp(r"\(.*?\)"), '')
                                            .trim(),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      if (RegExp(r"\(.*?\)").hasMatch(file['document_name'] ?? ""))
                                        TextSpan(
                                          text:
                                          "\n${RegExp(r"\(.*?\)").firstMatch(file['document_name']!)?.group(0) ?? ""}",
                                          style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                                        ),
                                    ],
                                  ),
                                ),
                                if ((file['url'] ?? '').isNotEmpty) ...[
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Text("Status : ", style: TextStyle(color: Colors.white)),
                                      Documentstuts(
                                        label: _getStatusText(file['status']),
                                        borderColor: _getStatusColor(file['status']),
                                        textColor: _getStatusColor(file['status']),
                                      ),
                                    ],
                                  ),
                                  if ((file['remarks'] ?? '').trim().isNotEmpty &&
                                      (file['status']?.toString().toLowerCase() != 'approved')) ...[
                                    SizedBox(height: 5),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("Remarks : ", style: TextStyle(color: Colors.white)),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                expandedRemarks[index] =
                                                !(expandedRemarks[index] ?? false);
                                              });
                                            },
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  file['remarks']!.trim(),
                                                  maxLines: (expandedRemarks[index] ?? false) ? null : 2,
                                                  overflow: (expandedRemarks[index] ?? false)
                                                      ? TextOverflow.visible
                                                      : TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: Color(0xFF999999),
                                                  ),
                                                ),
                                                if ((file['remarks'] ?? '').trim().length >20 &&
                                                    (file['status']?.toString().toLowerCase() == 'pending' ||
                                                        file['status']?.toString().toLowerCase() == 'rejected'))
                                                  Text(
                                                    (expandedRemarks[index] ?? false)
                                                        ? "Read less"
                                                        : "Read more",
                                                    style: TextStyle(
                                                      color: AppColors.yellowHead,
                                                      decoration: TextDecoration.underline,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                                SizedBox(height: 15),
                                if ((file['status'] ?? '').toString().toLowerCase() != 'approved')
                                  Uploadimage(
                                    label: (file['url'] ?? '').isNotEmpty
                                        ? 'Re-upload image'
                                        : 'Upload image',
                                    onTap: () async {
                                      setState(() {
                                        documentName = file['document_name'] ?? "Unknown Document";
                                      });
                                      await pickImage();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_selectedImage != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Image.file(
                        _selectedImage!,
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: -10,
                        right: -10,
                        child: IconButton(
                          icon: Icon(Icons.cancel, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              _selectedImage = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_isUploading) return; // 🚫 Prevent multiple rapid taps

                        setState(() {
                          _isUploading = true;
                        });

                        try {
                          await uploadImage();
                        } finally {
                          setState(() {
                            _isUploading = false;
                            _selectedImage = null;
                          });
                        }
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: _isUploading
                          ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellowHead),
                          strokeWidth: 2,
                        ),
                      )
                          : Text(
                        'Upload',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF545454),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _getStatusText(String? status) {
  switch (status) {
    case 'pending':
      return "Pending Approval";
    case 'rejected':
      return "Rejected";
    case 'approved':
      return "Approved!";
    default:
      return "Document Not Uploaded";
  }
}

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
  static Future<File> compressImage(File imageFile, {int width = 1000, int quality = 95}) async {
    final bytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return imageFile;

    img.Image resizedImage = img.copyResize(image, width: width);
    List<int> compressedBytes = img.encodeJpg(resizedImage, quality: quality);

    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/compressed_image.jpg');
    await tempFile.writeAsBytes(compressedBytes);

    return tempFile;
  }
}
