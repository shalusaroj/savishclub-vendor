import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/Seo_screen.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:savishclub_vendor/view/screens/upload_document.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PostScreen extends StatefulWidget {
  final int? postId;

  PostScreen({this.postId});

  @override
  _PostScreenState createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final TextEditingController _commentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedMedia;
  String selectedValue = 'News';
  String mediaUrl = '';
  bool _isLoading = false;
  bool _isEditingPost = false;

  @override
  void initState() {
    super.initState();
    _fetchPostById();
  }

  Future<void> _fetchPostById() async {
    final String url = 'https://www.savieshclub.com/restapi/vendor/getPostById.php?post_id=${widget.postId}';

    try {
      final response = await http.get(Uri.parse(url), headers: {"Content-Type": "application/json"});

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          var postData = responseData['data'];
          String postType = postData['post_type']?.toString().toLowerCase() ?? 'news';

          setState(() {
            _commentController.text = postData['content'] ?? '';
            selectedValue = postType == 'news' ? 'News' : 'Event';
            mediaUrl = postData['media_url'] ?? '';
          });
        }
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> _postContent() async {
    String comment = _commentController.text;

    if (comment.isEmpty && _selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please add a comment or select media to post.")),
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    // Show loader while uploading
    setState(() {
      _isLoading = true;
    });

    String? imageUrl = '';
    if (_selectedMedia != null) {
      File imageFile = File(_selectedMedia!.path);
      imageUrl = await _uploadImage(imageFile);  // Pass File object to upload function
    }

    imageUrl = imageUrl ?? '';

    var requestBody = jsonEncode({
      "user_id": vendorId,
      "title": "My First Post",
      "content": comment.isEmpty ? "" : comment,
      "media_url": imageUrl,  // Use the image URL if available
      "post_type": selectedValue, // 'News' or 'Event'
    });

    // Print the request body for debugging
    print("Request Body: $requestBody");

    // Make the API call to create a post with media URL and post type
    var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/addPost.php');
    try {
      var response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: requestBody,
      );

      // Print the response body for debugging
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Post submitted successfully!")),
          );

          // Navigate to the next screen (e.g., HomeScreen or any other screen)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => InstagramPage()), // Replace with the appropriate screen
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to create post: ${responseData['message']}")),
          );
        }
      } else {
        print("Error: ${response.statusCode}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to create post")),
        );
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred while posting")),
      );
    }

    // Hide loader after post submission
    setState(() {
      _isLoading = false;
    });

    // Clear the state after posting
    setState(() {
      _commentController.clear();
      _selectedMedia = null;
      mediaUrl = ''; // Reset media URL
    });
  }

  Future<void> editPost() async {
    if (!_hasChanges()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No changes detected.")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/editPost.php');

    final Map<String, dynamic> requestBody = {
      "post_id": widget.postId,
      "title": "Updated Post Title",
      "content": _commentController.text,
      "media_url": mediaUrl,
      "post_type": selectedValue,
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      setState(() {
        _isLoading = false;
      });

      var responseData = jsonDecode(response.body);
      if (responseData['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Post updated successfully!")),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashBoardScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update post: ${responseData['message']}")),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred while updating post")),
      );
    }
  }

  void _removeMedia() {
    setState(() {
      mediaUrl = '';
      _selectedMedia = null;
    });
  }

  bool _hasChanges() {
    return mediaUrl.isNotEmpty || _commentController.text.isNotEmpty || selectedValue != 'News';
  }

  Future<void> _pickMedia(ImageSource source, {bool isVideo = false}) async {
    final XFile? media = isVideo
        ? await _picker.pickVideo(source: source)
        : await _picker.pickImage(source: source);

    if (media != null) {
      setState(() {
        _selectedMedia = media;
      });

      String? uploadedUrl = await _uploadImage(File(media.path));
      if (uploadedUrl != null) {
        setState(() {
          mediaUrl = uploadedUrl;
        });
      }
    }
  }

  Future<String?> _uploadImage(File image) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Log original image size
      int originalSize = image.lengthSync();
      print("Original Image Size: \${originalSize / 1024} KB");

      // Compress the image
      File compressedFile = await ImageCompressor.compressImage(image);

      // Log compressed image size
      int compressedSize = compressedFile.lengthSync();
      print("Compressed Image Size: \${compressedSize / 1024} KB");

      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', compressedFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (data['status'] == 'success') {
        return data['data']['url'];
      }
    } catch (e) {
      print("Error: \$e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
    return null;
  }

  void _enableEditing() {
    setState(() {
      _isEditingPost = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: LayoutBuilder(
          builder: (context, constraints) {
            return FittedBox(
              fit: BoxFit.scaleDown, // Ensures content adapts dynamically
              child: Row(
                mainAxisSize: MainAxisSize.min, // Ensures the row takes minimal space
                children: [

                  Text(
                    widget.postId != null ? "Edit Post" : "Create Post",  // Change text based on postId
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(width: 8), // Adds spacing
                  GestureDetector(
                    onTap: _enableEditing, // When clicked, enable editing for dropdown
                    child: Row(
                      children: [
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedValue, // 'News' or 'Event'
                            icon: Icon(Icons.arrow_drop_down, color: Colors.white),
                            onChanged: _isEditingPost
                                ? (String? value) {
                              setState(() {
                                selectedValue = value ?? 'News';
                              });
                            }
                                : null, // Disable the dropdown until user starts editing
                            items: [
                              DropdownMenuItem<String>(
                                  value: 'News', child: Text('News', style: TextStyle(color: Colors.black))),
                              DropdownMenuItem<String>(
                                  value: 'Event', child: Text('Event', style: TextStyle(color: Colors.black))),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),
                        Text(
                          selectedValue,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextButton(
                onPressed: () {
                  if (widget.postId != null) {
                    editPost(); // Call update API if postId is not null
                  } else {
                    _postContent(); // Call post API if postId is null
                  }
                },
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Text(
                        widget.postId != null ? "Update" : "Post", // Change text based on postId
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: constraints.maxWidth < 100 ? 11 : 10,
                        ),
                      );
                    },
                  ),
                ),
              ),

            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _commentController,
                    decoration: InputDecoration(hintText: "Add a comment..."),
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 20),

                  if (mediaUrl.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: mediaUrl.endsWith('.mp4')
                                ? Container(
                              height: screenHeight - keyboardHeight - 200,
                              color: Colors.black,
                              child: Icon(Icons.play_arrow, size: 50, color: Colors.white),
                            )
                                : Image.network(mediaUrl, height: screenHeight - keyboardHeight - 200, width: double.infinity, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              icon: Icon(Icons.cancel, color: Colors.red),
                              onPressed: _removeMedia,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      IconButton(icon: Icon(Icons.image), onPressed: () => _pickMedia(ImageSource.gallery)),
                      IconButton(icon: Icon(Icons.camera_alt), onPressed: () => _pickMedia(ImageSource.camera)),
                      IconButton(icon: Icon(Icons.video_camera_back), onPressed: () => _pickMedia(ImageSource.gallery, isVideo: true)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading) Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
