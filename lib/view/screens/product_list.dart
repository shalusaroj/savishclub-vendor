import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class UploadedImagesScreen extends StatefulWidget {
  const UploadedImagesScreen({Key? key}) : super(key: key);

  @override
  State<UploadedImagesScreen> createState() => _UploadedImagesScreenState();
}

class _UploadedImagesScreenState extends State<UploadedImagesScreen> {
  List<dynamic> uploadedFiles = [];
  bool isLoading = true;
  File? _selectedImage;
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchUploadedDocuments();
  }

  Future<void> fetchUploadedDocuments() async {
    var url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getseobyvendorid.php');
    var response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"vendorId": "127"}));

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      setState(() {
        uploadedFiles = data['status'] == 'success' ? data['data'] : [];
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
    if (_selectedImage == null || _textController.text.trim().isEmpty) return;

    setState(() => isLoading = true);
    try {
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));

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
        _textController.clear();
      });
    }
  }

  Future<void> addDocument(String url) async {
    var urlAPI = Uri.parse('https://www.savieshclub.com/restapi/vendor/createvendorseo.php');
    await http.post(urlAPI,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "vendorId": "127",
          "url": url,
          "text": _textController.text.trim(),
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
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Image with rounded corners
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: GestureDetector(
                            onTap: () => showImagePreview(file['url'], file['text'] ?? "No Description"),
                            child: Image.network(
                              file['url'],
                              height: 60,
                              width: 60,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 15), // Space between image and text
                        // Text with improved styling
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                file['text'] ?? "No Description",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 5),
                            ],
                          ),
                        ),
                        // Delete icon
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
                ElevatedButton.icon(
                  onPressed: pickImage,
                  label: const Text(
                    'Upload Document',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF7871B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(height: 10),
                  Image.file(_selectedImage!, height: 100, width: 100, fit: BoxFit.cover),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _textController,
                    style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: 'Enter Description',
                      labelStyle: TextStyle(color: Color(0xFFF7871B), fontWeight: FontWeight.bold),
                      filled: true,
                      fillColor: Color(0xFFFFF2D1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Color(0xFFF7871B), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Color(0xFFF7871B), width: 1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: uploadImage,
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
