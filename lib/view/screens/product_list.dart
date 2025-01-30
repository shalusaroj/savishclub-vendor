import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class UploadedImagesScreen extends StatefulWidget {
  const UploadedImagesScreen({Key? key}) : super(key: key);

  @override
  State<UploadedImagesScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<UploadedImagesScreen> {
  List<File> uploadedFiles = []; // Store uploaded images

  void showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 150,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Image Source',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      pickImage(ImageSource.gallery); // Select from gallery
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.image),
                    label: const Text('Gallery'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      pickImage(ImageSource.camera); // Capture from camera
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.camera),
                    label: const Text('Camera'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      File imageFile = File(image.path);

      // Save to internal storage
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String fileName =
          '${DateTime.now().millisecondsSinceEpoch.toString()}.jpg';
      String filePath = '${appDocDir.path}/$fileName';

      // Save image
      imageFile.copy(filePath).then((savedImage) {
        setState(() {
          uploadedFiles.add(savedImage); // Add to the list of uploaded files
        });

        // Call the API to upload the image
        uploadImages(savedImage);
      });
    }
  }

  Future<void> uploadImages(File imageFile) async {
    var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
    var request = http.MultipartRequest('POST', uri)
      ..fields['folder'] = 'uploads'; // Add the folder parameter

    // Add image file to the request
    String fileName = imageFile.path.split('/').last;
    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path, filename: fileName),
    );

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        print('Response Body: $responseData');
      } else {
        print('Failed to upload image. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 23, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
        title: const Text(
          'Uploaded Documents',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: uploadedFiles.length,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  // Number on the left
                  Container(
                    width: 30,
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}', // Display index + 1
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Image preview
                  GestureDetector(
                    onTap: () => showFullImageDialog(context, uploadedFiles[index]),
                    child: Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(uploadedFiles[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // File name or placeholder text
                  Expanded(
                    child: Text(
                      'Image ${index + 1}', // Display file label
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  // Delete button
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        uploadedFiles.removeAt(index); // Remove the file from the list
                      });
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 24.0), // Add bottom padding
        child: SizedBox(
          height: 60,
          child: TextButton(
            onPressed: () {
              showImageSourceOptions(); // Trigger image selection
            },
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFF4AA62), // Button color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Rounded corners
              ),
            ),
            child: const Text(
              'Add Documents',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void showFullImageDialog(BuildContext context, File imageFile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8.0),
              child: Image.file(
                imageFile,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
}
