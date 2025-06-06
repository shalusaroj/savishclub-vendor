import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/post_screen.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import '../../widgets/CreatePostCard.dart';

class InstagramPage extends StatefulWidget {
  @override
  _InstagramPageState createState() => _InstagramPageState();
}

class _InstagramPageState extends State<InstagramPage> {
  List<dynamic> posts = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _limit = 5;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchPosts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        if (!_isLoadingMore && _hasMore && !_isLoading) {
          _fetchMorePosts();
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _removePostById(int postId) {
    setState(() {
      posts.removeWhere((post) => (int.tryParse(post['post_id'].toString()) ?? 0) == postId);
    });
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _isLoading = true;
      _currentPage = 1;
      _hasMore = true;
    });

    final fetched = await _fetchPostsFromApi(_currentPage);

    setState(() {
      posts = fetched;
      _isLoading = false;
      _hasMore = fetched.length == _limit;
    });
  }

  Future<void> _fetchMorePosts() async {
    if (!_hasMore || _isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });

    final fetched = await _fetchPostsFromApi(_currentPage);

    setState(() {
      posts.addAll(fetched);
      _isLoadingMore = false;
      _hasMore = fetched.length == _limit;
    });
  }

  Future<List<dynamic>> _fetchPostsFromApi(int page) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      print('❌ Vendor ID not found in SharedPreferences');
      return [];
    }

    var url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/getUserPosts.php?vendor_id=$vendorId&page=$page&limit=$_limit');

    try {
      var response = await http.get(url, headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      });

      print('📬 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return responseData['data'];
        } else {
          print("⚠️ API returned failure: ${responseData['status']}");
        }
      } else {
        print('⚠️ Failed to load posts. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("💥 Error fetching posts: $e");
    }

    return [];
  }

  void _refreshPosts() {
    _fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isLoading && posts.isEmpty
          ? Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFEEB89),
        ),
      )
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            SizedBox(height: 60),
            Center(
              child: Text(
                'Posts & Events',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFFFEEB89),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: posts.isEmpty
                  ? Center(child: CreatePostCard())
                  : ListView.builder(
                controller: _scrollController,
                itemCount: posts.length + (_isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == posts.length) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFEEB89),
                        ),
                      ),
                    );
                  }

                  var post = posts[index];
                  return InstagramPost(
                    postId: int.tryParse(post['post_id'].toString()) ?? 0,
                    title: post['title'] ?? '',
                    content: post['content'] ?? '',
                    mediaUrl: post['media_url'] ?? '',
                    postType: post['post_type'] ?? '',
                    likesCount: post['likes_count'] ?? 0,
                    commentsCount: post['comments_count'] ?? 0,
                    onDeleteSuccess: () {
                      _removePostById(int.tryParse(post['post_id'].toString()) ?? 0);
                    },

                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Builder(
        builder: (context) {
          final screenHeight = MediaQuery.of(context).size.height;
          final bottomPadding = screenHeight * 0.09;

          return Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 1, bottomPadding),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PostScreen()),
                ).then((value) {
                  _refreshPosts();
                });
              },
              borderRadius: BorderRadius.circular(14),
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
                child: const Text(
                  'Post',
                  style: TextStyle(
                    color: Color(0xFF545454),
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


class InstagramPost extends StatelessWidget {
  final int postId;
  final String title;
  final String content;
  final String mediaUrl;
  final String postType;
  final int likesCount;
  final int commentsCount;
  final VoidCallback? onDeleteSuccess;

  InstagramPost({
    required this.postId,
    required this.title,
    required this.content,
    required this.mediaUrl,
    required this.postType,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.onDeleteSuccess,
  });

  void _sharePost() async {
    String shareText = "$title\n\n$content\n\nCheck this out!";

    if (mediaUrl.isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(mediaUrl));
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/shared_image.jpg');
        await file.writeAsBytes(response.bodyBytes);

        XFile sharedFile = XFile(file.path);
        Share.shareXFiles([sharedFile], text: shareText);
      } catch (e) {
        print("Error downloading image: $e");
        Share.share("$shareText\n$mediaUrl");
      }
    } else {
      Share.share(shareText);
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorIdStr = prefs.getString('vendor_id');
    int vendorId = int.tryParse(vendorIdStr ?? '') ?? 0;

    if (vendorId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Cannot delete post.')),
      );
      return;
    }

    // Store original context for showing dialogs later
    final originalContext = context;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.black,
          title: const Text(
            "Are you sure?",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "Do you want to delete this post? This action cannot be undone.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close confirmation dialog
              },
              child: const Text(
                "No",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop(); // Close confirmation dialog

                bool success = await deletePost(originalContext, postId, vendorId);

                if (success) {
                  showDialog(
                    context: originalContext,
                    builder: (context) => AlertDialog(
                      backgroundColor: Colors.black,
                      title: const Text("Deleted", style: TextStyle(color: Colors.white)),
                      content: const Text(
                        "The post has been deleted successfully.",
                        style: TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context); // close dialog
                              if (onDeleteSuccess != null) onDeleteSuccess!(); // refresh posts
                            },
                            child: Text("OK", style: TextStyle(color: AppColors.yellowHead)),
                          ),
                        )
                      ],
                      actionsAlignment: MainAxisAlignment.center,
                    ),
                  );
                }

              },
              child: Text(
                "Yes",
                style: TextStyle(color: AppColors.yellowHead),
              ),
            ),
          ],
          actionsAlignment: MainAxisAlignment.center,
        );
      },
    );
  }

  Future<bool> deletePost(BuildContext context, int postId, int vendorId) async {
    print("🆔 Deleting Post with postId: $postId and vendorId: $vendorId");

    final String url =
        'https://www.savieshclub.com/restapi/vendor/deletePost.php?post_id=$postId&user_id=$vendorId';

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print("🛰️ Sent: DELETE $url");
      print("📥 Response Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return true;  // Return true on success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Failed: ${data['message'] ?? "Unknown error"}')),
          );
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete post. Server error.')),
        );
        return false;
      }
    } catch (e) {
      print("💥 Error deleting post: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting post')),
      );
      return false;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage('assets/images/image (1).png'),
              ),
              SizedBox(width: 10),
              Text(
                "Username",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              Theme(
                data: Theme.of(context).copyWith(
                  popupMenuTheme: PopupMenuThemeData(
                    color: Colors.black,
                  ),
                ),
                child: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      // ✅ Print the postId being sent to the PostScreen
                      print("✏️ Navigating to edit post with postId: $postId");

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PostScreen(postId: postId),
                        ),
                      ).then((value) {
                        // Optional: trigger refresh if post updated
                      });
                    } else if (value == 'delete') {
                      _showDeleteConfirmationDialog(context);
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18, color: Color(0xFFFEEB89)),
                            SizedBox(width: 10),
                            Text("Edit", style: TextStyle(color: Color(0xFFFEEB89))),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Color(0xFFFEEB89)),
                            SizedBox(width: 10),
                            Text("Delete", style: TextStyle(color: Color(0xFFFEEB89))),
                          ],
                        ),
                      ),
                    ];
                  },
                  icon: Icon(Icons.more_vert, color: Color(0xFFFEEB89)),
                ),
              )
            ],
          ),
          SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: mediaUrl.isNotEmpty
                ? Image.network(
              mediaUrl,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                } else {
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                          (loadingProgress.expectedTotalBytes ?? 1)
                          : null,
                    ),
                  );
                }
              },
            )
                : Container(),
          ),
          SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.favorite_border, color: Color(0xFFB19607)),
                    onPressed: () {},
                  ),
                  SizedBox(width: 2),
                  Text(
                    likesCount.toString(),
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      height: 1.50,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.comment_outlined, color: Color(0xFFB19607)),
                    onPressed: () {},
                  ),
                  SizedBox(width: 2),
                  Text(
                    commentsCount.toString(),
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      height: 1.50,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.share_sharp, color: Color(0xFFB19607)),
                onPressed: () {
                  _sharePost(); // make sure _sharePost exists in your widget class
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
