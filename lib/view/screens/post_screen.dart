import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/CustomImageWidget.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'dashbord.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;


class PostScreen extends StatefulWidget {
  final int? postId;

  const PostScreen({super.key, this.postId});

  @override
  State<PostScreen> createState() => _PostState();
}

class _PostState extends State<PostScreen> {
  final TextEditingController _captionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String _selectedCategory = 'News';
  XFile? _selectedMedia;
  String? mediaUrl;
  bool _isLoading = false;
  final Set<String> _ongoingUploads = {};
  bool _isImageUploading = false;


  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.postId != null) {
      _fetchPostById();
    }
  }

  Future<void> _fetchPostById() async {
    setState(() {
      _isLoading = true;
    });

    final String url = 'https://www.savieshclub.com/restapi/vendor/getPostById.php?post_id=${widget.postId}';

    try {
      final response = await http.get(Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Cache-Control': 'no-cache',
            'Pragma': 'no-cache',
            'Expires': '0',
          });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final postData = data['data'];
          setState(() {
            _captionController.text = postData['content'] ?? '';
            _selectedCategory = postData['post_type']?.toLowerCase() == 'event' ? 'Event' : 'News';
            mediaUrl = postData['media_url']?.isNotEmpty == true ? postData['media_url'] : null;
          });
        }
      }
    } catch (e) {
      print("❌ Error: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> editPost() async {
    setState(() {
      _isLoading = true;
    });

    final requestBody = {
      "post_id": widget.postId,
      "title": "Updated Post Title",
      "content": _captionController.text,
      "media_url": mediaUrl,
      "post_type": _selectedCategory,
    };

    try {
      final response = await http.post(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/editPost.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      final responseData = jsonDecode(response.body);
      if (responseData['status'] == 'success') {
        _showDialog(
          context,
          title: 'Success',
          content: 'Post Edit  successfully!',
          onOkay: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DashBoardScreen(initialIndex: 2),
              ),
            );
          },
        );
      } else {
        _showErrorSnackBar("Failed to update post: ${responseData['message']}");
      }
    } catch (e) {
      print("❌ Exception occurred: $e");
      _showErrorSnackBar("An error occurred while updating post");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _postContent() async {
    if (_captionController.text.isEmpty && _selectedMedia == null) {
      _showErrorSnackBar("Please add a description or select media.");
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      _showErrorSnackBar("Vendor ID not found. Please log in again.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String? uploadedUrl = mediaUrl;
    if (_selectedMedia != null) {
      uploadedUrl = await _uploadImage(File(_selectedMedia!.path));
    }

    final requestBody = jsonEncode({
      "user_id": vendorId,
      "title": "My Post",
      "content": _captionController.text,
      "media_url": uploadedUrl ?? '',
      "post_type": _selectedCategory,
    });

    try {
      final response = await http.post(
        Uri.parse('https://www.savieshclub.com/restapi/vendor/addPost.php'),
        headers: {"Content-Type": "application/json"},
        body: requestBody,
      );

      final responseData = jsonDecode(response.body);
      if (responseData['status'] == 'success') {
        _resetForm();
        _showDialog(
          context,
          title: 'Success',
          content: 'New Post Added successfully!',
          onOkay: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DashBoardScreen(initialIndex: 2),),
            );
          },
        );
      } else {
        _showErrorSnackBar("Failed: ${responseData['message']}");
      }
    } catch (e) {
      print("Error posting: $e");
      _showErrorSnackBar("An error occurred.");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<String?> _uploadImage(File image) async {
    final uploadId = DateTime.now().millisecondsSinceEpoch.toString(); // Unique ID

    setState(() {
      _ongoingUploads.add(uploadId);
      _isImageUploading = true;
    });

    try {
      // ✅ Decode and fix orientation
      final bytes = await image.readAsBytes();
      final originalImage = img.decodeImage(Uint8List.fromList(bytes));
      if (originalImage == null) {
        print("❌ Could not decode image");
        return null;
      }

      final fixedImage = img.bakeOrientation(originalImage);
      final fixedBytes = Uint8List.fromList(img.encodeJpg(fixedImage));

      // 📁 Save fixed image to temporary file
      final tempDir = image.parent;
      final fixedImageFile = await File(
        '${tempDir.path}/fixed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ).writeAsBytes(fixedBytes);

      final uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/image.php');
      final request = http.MultipartRequest('POST', uri)
        ..fields['folder'] = 'uploads'
        ..files.add(await http.MultipartFile.fromPath('image', fixedImageFile.path));

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = jsonDecode(responseData);

      return data['status'] == 'success' ? data['data']['url'] : null;
    } catch (e) {
      print("🔥 Error uploading image: $e");
    } finally {
      setState(() {
        _ongoingUploads.remove(uploadId);
        _isImageUploading = _ongoingUploads.isNotEmpty;
      });
    }

    return null;
  }

  void _handlePost() {
    if (widget.postId != null) {
      editPost();
    } else {
      _postContent();
    }
  }

  void _resetForm() {
    setState(() {
      _captionController.clear();
      _selectedMedia = null;
      mediaUrl = null;
      _selectedCategory = 'News';
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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

  void _showMediaPickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPickerOption(Icons.photo, 'Choose from Gallery', () {
              Navigator.pop(context);
              _pickMedia(ImageSource.gallery);
            }),
            _buildPickerOption(Icons.camera_alt, 'Take a Photo', () {
              Navigator.pop(context);
              _pickMedia(ImageSource.camera);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFFEEB89)),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFFEEB89),
          fontSize: 16,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  Future<void> _pickMedia(ImageSource source) async {
    setState(() => _isLoading = true);

    final XFile? media = await _picker.pickImage(source: source);
    if (media != null) {
      setState(() => _selectedMedia = media);

      final uploadedUrl = await _uploadImage(File(media.path));
      if (uploadedUrl != null) {
        setState(() => mediaUrl = uploadedUrl);
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 80),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Row(children: [BackButtonWidget()]),
                        Center(
                          child: Text(
                            widget.postId != null ? 'Edit Post' : 'Add Post',
                            style: const TextStyle(
                              color: Color(0xFFFEEB89),
                              fontSize: 20,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 38),
                    CustomImageWidget(
                      imageUrl: mediaUrl,
                      onCancel: () {
                        setState(() {
                          mediaUrl = null;
                          _selectedMedia = null;
                        });
                      },
                    ),


                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0x5BD4AD55),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              icon: const Icon(Icons.keyboard_arrow_down_outlined, color: Color(0xFFFEEB89), size: 14),
                              dropdownColor: const Color(0xFF101010),
                              style: const TextStyle(
                                color: Color(0xFFFEEB89),
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedCategory = newValue;
                                  });
                                }
                              },
                              items: <String>['News', 'Event'].map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _showMediaPickerSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0x5BD4AD55),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.add_a_photo_outlined, color: Color(0xFFFEEB89), size: 14),
                                SizedBox(width: 8),
                                Text(
                                  'Add Image',
                                  style: TextStyle(
                                    color: Color(0xFFFEEB89),
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Descriptions',
                        style: TextStyle(
                          color: const Color(0xFF999999),
                          fontSize: 20,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 160,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0x5BD4AD55),
                          width: 1,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment(0.50, -1.64),
                          end: Alignment(0.50, 1.00),
                          colors: [
                            AppColors.charcoal,
                            const Color(0x19676767),
                          ],
                        ),
                      ),
                      child: TextField(
                        controller: _captionController,
                        maxLines: null,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Urbanist',
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Write a caption for your post',
                          hintStyle: TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_captionController.text.length}/2200',
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: GestureDetector(
                  onTap: _isLoading ? null : _handlePost,
                  child: Container(
                    height: 49,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF545454)),
                      ),
                    )
                        : Text(
                      widget.postId != null ? 'Update Post' : 'Add Post',
                      style: const TextStyle(
                        color: Color(0xFF545454),
                        fontSize: 16,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
