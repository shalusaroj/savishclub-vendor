import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:savishclub_vendor/view/screens/ContentDetailPage.dart';
import 'package:savishclub_vendor/view/screens/EditRequestPage.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/ReadMoreText.dart';
import '../../widgets/backbutton.dart';
import 'helper/hasInternetConnection.dart';

class VendorContentPage extends StatefulWidget {
  final int initialTabIndex;
  const VendorContentPage({Key? key, this.initialTabIndex = 0}) : super(key: key);

  @override
  State<VendorContentPage> createState() => _VendorContentPageState();
}

class _VendorContentPageState extends State<VendorContentPage> with SingleTickerProviderStateMixin {
  int page = 1;
  final int limit = 10;
  bool isLoading = false;
  bool hasMore = true;
  late TabController _tabController;

  final ScrollController _scrollController = ScrollController();

  Map<String, List<dynamic>> photoContent = {};
  Map<String, List<dynamic>> videoContent = {};
  List<dynamic> editRequests = [];
  bool _isPressed = false; // Add this in your _FinancialsupportFormState


  final RegExp photoRegex = RegExp(r'\.(jpg|jpeg|png|webp)$', caseSensitive: false);
  final RegExp videoRegex = RegExp(r'\.(mp4|mov|webm)$', caseSensitive: false);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTabIndex);
    fetchContent();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100 && !isLoading && hasMore) {
        fetchContent();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchContent() async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close the NoInternetScreen
                fetchContent();         // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    if (isLoading) return;
    setState(() => isLoading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id') ?? '127';

    final url = Uri.parse(
      'https://www.savieshclub.com/restapi/vendor/get_vendor_content.php?vendor_id=$vendorId&page=$page&limit=$limit',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      print('🔍 Response Body content: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          final List<dynamic> assignments = json['assignments'] ?? [];
          final List<dynamic> requests = json['edit_requests'] ?? [];
          print("requests:$requests");

          if (assignments.length < limit) hasMore = false;
          page++;

          for (var item in assignments) {
            final assignedDate = DateTime.tryParse(item['assigned_at'] ?? '') ?? DateTime.now();
            final key = DateFormat('MMMM yyyy').format(assignedDate);
            final type = item['content_type']?.toString().toLowerCase() ?? '';
            final mediaUrl = item['media_url']?.toString() ?? '';

            if (type == 'photo' || photoRegex.hasMatch(mediaUrl)) {
              photoContent.putIfAbsent(key, () => []).add(item);
            } else if (type == 'video' || videoRegex.hasMatch(mediaUrl)) {
              videoContent.putIfAbsent(key, () => []).add(item);
            }
          }

          editRequests = requests;

          photoContent = _sortByMonth(photoContent);
          videoContent = _sortByMonth(videoContent);
        }
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ fetchContent error: $e');
    }

    setState(() => isLoading = false);
  }

  Map<String, List<dynamic>> _sortByMonth(Map<String, List<dynamic>> input) {
    final currentMonth = DateFormat('MMMM yyyy').format(DateTime.now());
    final sorted = input.entries.toList()
      ..sort((a, b) {
        if (a.key == currentMonth) return -1;
        if (b.key == currentMonth) return 1;
        return b.key.compareTo(a.key);
      });
    return Map.fromEntries(sorted);
  }

  Widget buildContentItem(Map item, List<dynamic> currentTabItems) {
    final String baseUrl = 'https://savieshclub.com/admin/';
    final mediaUrl = item['media_url'].toString();
    final fullMediaUrl = mediaUrl.startsWith('http') ? mediaUrl : baseUrl + mediaUrl;
    final isVideo = RegExp(r'\.(mp4|mov|webm)$', caseSensitive: false).hasMatch(fullMediaUrl);

    return FutureBuilder<Uint8List?>(
      future: isVideo
          ? VideoThumbnail.thumbnailData(
        video: fullMediaUrl,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 400,
        quality: 75,
      )
          : Future.value(null),
      builder: (context, snapshot) {
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ContentDetailPage(
                  contentId: item['content_id'],
                  contentItems: currentTabItems,
                  isVideoTab: isVideo,
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
            ),
            child: ClipRRect(
              child: isVideo
                  ? Stack(
                alignment: Alignment.center,
                children: [
                  snapshot.hasData
                      ? Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 210,
                  )
                      : Container(
                    height: 210,
                    width: double.infinity,
                    color: Colors.grey.shade900,
                    child: const Center(
                        child: CircularProgressIndicator(
                            color: Colors.amber)),
                  ),
                  const Icon(Icons.play_circle_fill,
                      color: Colors.amber, size: 50),
                ],
              )
                  : Image.network(
                fullMediaUrl,
                fit: BoxFit.cover,
                height: 210,
                width: double.infinity,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image,
                    color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildGroupedList(Map<String, List<dynamic>> groupedData) {
    final allItems = groupedData.values.expand((e) => e).toList();


    if (allItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/contentcenterlist.png', // 📸 replace with your own asset
              width: 190,
              height: 190,
            ),
            const SizedBox(height: 20),
            const Text(
              'No content available',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color:Color(0xFFFEEB89),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        page = 1;
        hasMore = true;
        photoContent.clear();
        videoContent.clear();
        editRequests.clear();
        await fetchContent();
      },
      child: ListView.builder(
        controller: _scrollController,
        itemCount: groupedData.length + (isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == groupedData.length) {
            return Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          final month = groupedData.keys.elementAt(index);
          final items = groupedData[month]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10,),
              Padding(
                padding: const EdgeInsets.only(left: 18.0,right: 18),
                child: Container(
                  width: 115,
                  height: 38,
                  alignment: Alignment.center, // Center text vertically and horizontally
                  decoration: ShapeDecoration(
                    color: const Color(0xFF303030),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(
                        width: 0.50,
                        color: Color(0x5BD4AD55), // semi-transparent stroke color
                      ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(
                    month,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  ),
              ),

              const SizedBox(height: 20),
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: items.length,
                gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 3,
                  crossAxisSpacing:3,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, gridIndex) {
                  return buildContentItem(items[gridIndex], allItems);
                },
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget buildEditRequests() {
    if (editRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/contentcenterlist.png',
              width: 190,
              height: 190,
            ),
            const SizedBox(height: 20),
            const Text(
              'No edit requests yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFEEB89),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: editRequests.length,
      itemBuilder: (context, index) {
        final item = editRequests[index];
        final editedUrl = item['edited_media_url'] ?? '';
        final requestText = item['request_text'] ?? '';
        final status = item['status'] ?? '';
        final fullUrl = 'https://www.savieshclub.com/restapi/vendor/$editedUrl';

        final isVideo = editedUrl.toLowerCase().endsWith('.mp4') ||
            editedUrl.toLowerCase().endsWith('.mov') ||
            editedUrl.toLowerCase().endsWith('.avi');

        return Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.50, -1.64),
                    end: Alignment(0.50, 1.00),
                    colors: [
                      Colors.white.withAlpha(153),
                      const Color(0x19676767),
                    ],
                  ),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 1,
                      color: Color(0xFFD4AD55),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: editedUrl.isNotEmpty
                      ? isVideo
                      ? GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              VideoPreviewPage(videoUrl: fullUrl),
                        ),
                      );
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: ShapeDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(0.50, -1.64),
                              end: Alignment(0.50, 1.00),
                              colors: [
                                Colors.white.withAlpha(153),
                                const Color(0x19676767),
                              ],
                            ),
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(
                                width: 1,
                                color: Color(0xFFD4AD55),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Icon(Icons.videocam, color: Colors.amber),
                        ),
                        const Icon(Icons.play_circle, color: Colors.white70),
                      ],
                    ),
                  )
                      : GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ImagePreviewPage(imageUrl: fullUrl),
                        ),
                      );
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Color(0xFFD4AD55), // 🌟 Your desired border color
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Image.network(
                            fullUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  )

                      : null,
                  title: ReadMoreText(text: requestText),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        height: 38,
                        decoration: ShapeDecoration(
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              width: 1,
                              color: _getStatusColor(status),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Status: $status',
                            style: TextStyle(
                              color: _getStatusColor(status),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.redAccent;
      case 'resolved':
        return Colors.blueAccent;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.black,

        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditRequestPage()),
                );
                if (result == true) fetchContent();
              },
              child: Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  gradient: _isPressed
                      ? const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFF9A6823),
                      Color(0xFFE5D37A),
                      Color(0xFF9B6924),
                    ],
                  )
                      : const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(80),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Customize your own design',
                  style: TextStyle(
                    color: Color(0xFF545454),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),

        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFFEEB89),
          ),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.only(left: 18.0, right: 18),
              child: Row(
                children: [
                  BackButtonWidget(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => DashBoardScreen()),
                            (route) => false,
                      );
                    },
                  ),
                  const SizedBox(width: 40),
                  Text(
                    'Content center',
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
            ),
            const SizedBox(height: 30),

            Material(
              color: Colors.transparent,
              child: TabBar(
                controller: _tabController,
                indicatorColor: Color(0xFFB27B2B),
                indicatorWeight: 2,
                labelColor: Color(0xFFB27B2B),
                unselectedLabelColor: Color(0xFF999999),
                isScrollable: true,
                overlayColor: MaterialStateProperty.all(Colors.transparent),
                labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                unselectedLabelStyle: const TextStyle(fontSize: 16),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Photos'),
                  Tab(text: 'Videos'),
                  Tab(text: 'Requested Edits'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  buildGroupedList(photoContent),
                  buildGroupedList(videoContent),
                  buildEditRequests(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}
class VideoPreviewPage extends StatefulWidget {
  final String videoUrl;

  const VideoPreviewPage({Key? key, required this.videoUrl}) : super(key: key);

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
     return WillPopScope(
      onWillPop: () async {
        // Navigate to Dashboard when device back button is pressed
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashBoardScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
                    child: Row(
                      children: [
                        BackButtonWidget(),
                        const SizedBox(width: 40),
                        const Expanded(
                          child: Text(
                            'Video Preview',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFFEEB89),
                              fontSize: 20,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Decorated video preview
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withOpacity(0.1),
                            Colors.white.withOpacity(0.05),
                          ],
                        ),
                        border: Border.all(color: Color(0xFFFEEB89), width: 1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: _controller.value.isInitialized
                          ? AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: VideoPlayer(_controller),
                        ),
                      )
                          : const Padding(
                        padding: EdgeInsets.only(left: 40.0,right: 40,bottom: 40),
                        child: CircularProgressIndicator(color: Color(0xFFFEEB89),),
                      ),
                    ),
                  ),
                ],
              ),

              // Cancel button (top-right)
            ],
          ),
        ),

        // Play/Pause FAB
        floatingActionButton: FloatingActionButton(
          backgroundColor:Color(0xFFFEEB89),
          foregroundColor: Colors.black,
          onPressed: () {
            setState(() {
              _controller.value.isPlaying
                  ? _controller.pause()
                  : _controller.play();
            });
          },
          child: Icon(
            _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
        ),
      ),
    );
  }
}


class ImagePreviewPage extends StatelessWidget {
  final String imageUrl;

  const ImagePreviewPage({Key? key, required this.imageUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16),
              child: Row(
                children: [
                  BackButtonWidget(),
                  const SizedBox(width: 40),
                  const Expanded(
                    child: Text(
                      'Image Preview',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: InteractiveViewer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Color(0xFFD4AD55), // Golden border color
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

