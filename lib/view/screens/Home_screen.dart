import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savishclub_vendor/view/screens/add_product.dart';
import 'package:savishclub_vendor/view/screens/graph_screen.dart';
import 'package:savishclub_vendor/view/screens/product_list.dart';

import 'products_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {


  TextEditingController searchController = TextEditingController();
  List<String> allNames = ['Dwarika', 'Delhi', 'Mumbai', 'Chennai', 'Kolkata'];
  List<String> filteredNames = [];
  List<Map<String, dynamic>> subcategories = [];
  Map<String, dynamic>? bannerData;
  List<Map<String, dynamic>> categories = [];
  int uploadedFile = 0; // Track the number of uploaded files
  List<File> uploadedFiles = [];  // Store uploaded images



  void filterNames(String query) {
    final results = allNames
        .where((name) => name.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
    setState(() {
      filteredNames = results;
    });
  }


  Future<void> requestPermissions() async {
    PermissionStatus status = await Permission.camera.request();
    if (status != PermissionStatus.granted) {

    }

    status = await Permission.photos.request();
    if (status != PermissionStatus.granted) {

    }
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      File imageFile = File(image.path);

      // Save to internal storage
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String fileName = DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
      String filePath = '${appDocDir.path}/$fileName';

      // Save image
      imageFile.copy(filePath).then((savedImage) {
        setState(() {
          uploadedFiles.add(savedImage);  // Add to the list of uploaded files
        });
      });
    }
  }



  @override
  void initState() {
    super.initState();
    requestPermissions();  // Request permissions when the widget is initialized
  }

  void showUploadOptions(BuildContext context) {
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
                'Upload Options',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // Simulate file upload
                      setState(() {
                        uploadedFile++; // Increment file count
                      });
                      Navigator.pop(context); // Close the modal
                    },
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload File'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // Close the modal
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(37),
          child: Padding(
            padding: const EdgeInsets.only(
                top: 16.0, left: 18, right: 8, bottom: 18),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: filterNames,
                    decoration: InputDecoration(
                      hintText: 'searchhint'.tr,
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      // Set background color to white
                      prefixIcon: const Icon(Icons.search, color: Colors.black),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(
                        color: Colors.black), // Set text input color to black
                  ),
                ),
                IconButton(
                  icon: const Icon(
                      Icons.notifications_outlined, color: Colors.white,
                      size: 33),
                  onPressed: () {
                    // Add your notification logic here
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Good Morning',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
              ),
              const Text(
                'Hello Everyone',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.grey),
              ),
              const SizedBox(height: 13),
              const Text(
                'Project Storage',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.black),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 23),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => UploadedImagesScreen(
                                        ),
                                      ),
                                    );
                                  },
                                  child: Image.asset("assets/images/doc.png"),
                                ),

                                const Icon(Icons.more_vert, size: 35, color: Colors.grey),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Documents',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, color: Colors.black),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${uploadedFiles.length} Files', // Display the number of uploaded files
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 18),

                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),

                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Navigate to the next screen when the container is tapped
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddProductScreen(), // Replace with your next screen widget
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12.0, right: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 23),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Image.asset("assets/images/doc.png"),
                                  const Icon(Icons.more_vert, size: 35, color: Colors.grey),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Products',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, color: Colors.black),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '34 Files',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.grey),
                              ),
                              const SizedBox(height: 18),
                              // Stack for overlapping containers
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12,),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order Completed',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w400),
                  ),
                  const Text(
                    '2.2',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w400),
                  ),
                ],
              ),

              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Expanded(
                        child: CustomPaint(
                          painter: GraphPainter(),
                          child: Container(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text("Jan", style: TextStyle(color: Colors.grey)),
                          Text("Feb", style: TextStyle(color: Colors.grey)),
                          Text("Mar", style: TextStyle(color: Colors.grey)),
                          Text("Apr", style: TextStyle(color: Colors.grey)),
                          Text("May", style: TextStyle(color: Colors.grey)),
                          Text("Jun", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            ],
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
