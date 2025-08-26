import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';

import '../../widgets/DottedBorderPainter.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'content_center.dart';
import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class EditRequestPage extends StatefulWidget {
  const EditRequestPage({super.key});

  @override
  State<EditRequestPage> createState() => _EditRequestPageState();
}

class _EditRequestPageState extends State<EditRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _requestTextController = TextEditingController();
  File? _pickedFile;
  bool _isLoading = false;
  String? _uploadStatus;
  List<File> _contenctImages = [];



  @override
  void initState() {
    super.initState();
    _loadUploadStatus();
  }

  void _showImagePreviewDialog({
    required List<File> files,
    required int initialIndex,
    required VoidCallback onFilesUpdated, // Callback to update UI after deletion
  }) {
    PageController controller = PageController(initialPage: initialIndex);
    Map<String, VideoPlayerController> videoControllers = {};

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Initialize video controllers for video files not initialized yet
            for (var file in files) {
              final ext = file.path.split('.').last.toLowerCase();
              if (['mp4', 'mov', 'avi'].contains(ext)) {
                if (!videoControllers.containsKey(file.path)) {
                  final videoController = VideoPlayerController.file(file);
                  videoController.initialize().then((_) {
                    setState(() {}); // Refresh UI after initialization
                    videoController.setLooping(true);
                    videoController.play();
                  });
                  videoControllers[file.path] = videoController;
                }
              }
            }

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: Center(
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 195,
                          width: 258,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(18.59),
                          ),
                          child: PageView.builder(
                            controller: controller,
                            itemCount: files.length,
                            itemBuilder: (context, index) {
                              final file = files[index];
                              final ext = file.path.split('.').last.toLowerCase();

                              if (['mp4', 'mov', 'avi'].contains(ext)) {
                                // Video preview
                                final videoController = videoControllers[file.path];
                                if (videoController != null && videoController.value.isInitialized) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(18.59),
                                    child: VideoPlayer(videoController),
                                  );
                                } else {
                                  return const Center(child: CircularProgressIndicator());
                                }
                              } else {
                                // Image preview
                                return Container(
                                  decoration: ShapeDecoration(
                                    image: DecorationImage(
                                      image: FileImage(file),
                                      fit: BoxFit.contain,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      side: const BorderSide(
                                        width: 1,
                                        color: Color(0xFFB27B2B),
                                      ),
                                      borderRadius: BorderRadius.circular(18.59),
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SmoothPageIndicator(
                              controller: controller,
                              count: files.length,
                              effect: WormEffect(
                                dotColor: Colors.grey,
                                activeDotColor: const Color(0xFFB27B2B),
                                dotHeight: 8,
                                dotWidth: 8,
                              ),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context); // Close dialog
                                // TODO: Add your upload logic here
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB27B2B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              ),
                              child: const Text(
                                'Upload',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 32.8,
                                height: 32.8,
                                decoration: const ShapeDecoration(
                                  color: Color(0xFF303030),
                                  shape: OvalBorder(),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Color(0xFFB27B2B),
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          int currentIndex = controller.page?.round() ?? 0;
                          if (files.isNotEmpty) {
                            setState(() {
                              final removed = files.removeAt(currentIndex);
                              // Dispose video controller if video removed
                              if (videoControllers.containsKey(removed.path)) {
                                videoControllers[removed.path]?.dispose();
                                videoControllers.remove(removed.path);
                              }
                              onFilesUpdated(); // Notify parent UI
                              if (files.isEmpty) {
                                Navigator.pop(context);
                              }
                            });
                          }
                        },
                        child: Container(
                          width: 32.8,
                          height: 32.8,
                          decoration: const ShapeDecoration(
                            color: Color(0xFF303030),
                            shape: OvalBorder(),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Color(0xFFB27B2B),
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      // Dispose all video controllers when dialog closes
      videoControllers.forEach((key, controller) => controller.dispose());
    });
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          color: Colors.black,
          child: SafeArea(
            child: Theme(
              data: Theme.of(context).copyWith(
                iconTheme: const IconThemeData(color: Colors.yellow),
                textTheme: Theme.of(context).textTheme.copyWith(
                  bodyLarge: const TextStyle(color: Colors.yellow),
                  bodyMedium: const TextStyle(color: Colors.yellow),
                ),
              ),
              child: Wrap(
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_library, color: AppColors.yellowHead),
                    title: const Text('Choose from Gallery', style: TextStyle(color: AppColors.yellowHead)),
                    onTap: () async {
                      Navigator.pop(context);
                      await _pickFileFromGallery();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.camera_alt, color: AppColors.yellowHead),
                    title: const Text('Take a Picture', style: TextStyle(color: AppColors.yellowHead)),
                    onTap: () async {
                      Navigator.pop(context);
                      await _captureFromCamera();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadUploadStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _uploadStatus = prefs.getString('last_upload_status');
    });
  }

  Future<void> _saveUploadStatus(String status) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_upload_status', status);
    setState(() => _uploadStatus = status);
  }

  Future<void> _pickFileFromGallery() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov', 'avi'],
    );

    if (result != null && result.files.single.path != null) {
      final picked = File(result.files.single.path!);
      final ext = picked.path.split('.').last.toLowerCase();

      print('Picked file path: ${picked.path}');

      setState(() {
        _pickedFile = picked;
        _contenctImages.clear(); // Clear both image and video
        _contenctImages.add(picked); // Add new one regardless of type
      });

      _showImagePreviewDialog(
        files: _contenctImages,
        initialIndex: 0,
        onFilesUpdated: () {
          setState(() {
            _pickedFile = null;
          });
        },
      );
    } else {
      print('File picking cancelled or failed.');
    }
  }

  Future<void> _captureFromCamera() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final picked = File(pickedFile.path);
      final ext = picked.path.split('.').last.toLowerCase();

      print('Captured file path: ${picked.path}');

      setState(() {
        _pickedFile = picked;
        _contenctImages.clear(); // Clear existing content
        _contenctImages.add(picked);
      });

      _showImagePreviewDialog(
        files: _contenctImages,
        initialIndex: 0,
        onFilesUpdated: () {
          setState(() {
            _pickedFile = null;
          });
        },
      );
    } else {
      print('Camera cancelled.');
    }
  }

  Future<void> _submitRequest() async {
    // 🔌 Check internet connection first
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _submitRequest();       // Retry submit
              },
            ),
          ),
        );
      }
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');
    if (vendorId == null || vendorId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor ID not found. Please login again.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });
    await _saveUploadStatus('Uploading...');

    try {
      var uri = Uri.parse('https://www.savieshclub.com/restapi/vendor/submit_edit_request.php');
      var request = http.MultipartRequest('POST', uri);
      request.fields['vendor_id'] = vendorId;
      request.fields['request_text'] = _requestTextController.text.trim();

      // Attach file only if picked
      if (_pickedFile != null) {
        request.files.add(await http.MultipartFile.fromPath('edited_media', _pickedFile!.path));
      }

      var response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        _requestTextController.clear();
        setState(() => _pickedFile = null);
        await _saveUploadStatus('Success');

        if (!mounted) return;

        _showDialog(
          context,
          title: 'Success',
          content: 'Your edit request has been submitted successfully!',
          onOkay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => VendorContentPage(initialTabIndex: 2)),
            );
          },
        );

      } else {
        await _saveUploadStatus('Failed');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit request: $respStr')),
        );
      }
    } catch (e) {
      await _saveUploadStatus('Failed');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting request: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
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

  Future<bool> _onWillPop() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => VendorContentPage()),
          (route) => false,
    );
    return false; // Prevent default pop
  }

  @override
  void dispose() {
    _requestTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Padding(
          padding: const EdgeInsets.all(18.0),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.amber))
              : Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 10),
                Row(
                  children: [
                    BackButtonWidget(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => VendorContentPage()),
                                (route) => false,
                          );
                        },
                    ),
                    const SizedBox(width: 40),
                    Text(
                      'Content request',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                _buildImagePickerContainer(
                  title: 'Image OR Video',
                  images: _contenctImages,
                  isProfile: true,
                  onUploadTap: _showImageSourceDialog,
                  fixedHeight: 150,
                ),

                const SizedBox(height: 20),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Request Text',
                           style: const TextStyle(
                            color: Color(0xFFD4AD55),
                        fontSize: 18,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),

                          children: [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 8,),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment(0.50, -1.64),
                          end: Alignment(0.50, 1.00),
                          colors: [AppColors.charcoal, Color(0x19676767)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0x5BD4AD55),
                          width: 0.5,
                        ),
                      ),
                      child: TextFormField(
                        controller: _requestTextController,
                        maxLines: 5,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: InputBorder.none,
                          hintText: 'Enter your request here...',
                          hintStyle: TextStyle(color: Colors.white70),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'This field is required';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // ElevatedButton.icon(
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: Colors.black,
                //     foregroundColor: Color(0xFFB27B2B),
                //     side:  BorderSide(color: Color(0xFFB27B2B)),
                //   ),
                //   onPressed: _pickFile,
                //   icon: const Icon(Icons.attach_file),
                //   label: Text(
                //     _pickedFile == null
                //         ? 'Pick Edited Media (Image/Video)'
                //         : 'Selected: ${_pickedFile!.path.split('/').last}',
                //   ),
                // ),
                const SizedBox(height: 32),
                GestureDetector(
                  onTap: _submitRequest,
                  child: Container(
                    width: 343,
                    height: 55,
                    decoration: ShapeDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      ),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 0.5,
                          color: Color(0x5BD4AD55),
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Submit request',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF303030),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerContainer({
    required String title,
    required List<File> images,
    required bool isProfile,
    required VoidCallback onUploadTap,
    double? fixedHeight,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = MediaQuery.of(context).size.width * 0.38;
        double height = fixedHeight ?? (width * 0.85);

        const double thumbnailsHeight = 33 + 8;

        return SizedBox(
          height: height + thumbnailsHeight + 8,
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onUploadTap,
                child: CustomPaint(
                  painter: DottedBorderPainter(
                    color: const Color(0x5BD4AD55),
                    strokeWidth: 2,
                  ),
                  child: Container(
                    height: height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      gradient: LinearGradient(
                        begin: const Alignment(0.50, -1.64),
                        end: const Alignment(0.50, 1.00),
                        colors: [
                          Colors.white.withAlpha(153),
                          const Color(0x19676767),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Opacity(
                        opacity: 0.8,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/pickimg.png',
                              width: 30,
                              height: 30,
                              color: const Color(0xFF999999),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Upload your\n$title',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (images.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Builder(
                      builder: (_) {
                        final file = images.first;
                        final ext = file.path.split('.').last.toLowerCase();

                        return Stack(
                          children: [
                            GestureDetector(
                              onTap: () {
                                _showImagePreviewDialog(
                                  files: images,
                                  initialIndex: 0,
                                  onFilesUpdated: () => setState(() {}),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: (['mp4', 'mov', 'avi'].contains(ext))
                                    ? Container(
                                  width: 33,
                                  height: 33,
                                  color: Colors.black,
                                  child: const Center(
                                    child: Icon(
                                      Icons.videocam,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                )
                                    : Image.file(
                                  file,
                                  width: 33,
                                  height: 33,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }


}
