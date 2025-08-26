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
import '../../widgets/NoInternetScreen.dart';
import 'helper/hasInternetConnection.dart';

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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _fetchPosts();
              },
            ),
          ),
        );
      }
      return;
    }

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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);
                _fetchMorePosts();
              },
            ),
          ),
        );
      }
      return;
    }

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
          color: AppColors.yellowHead,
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
                          color: AppColors.yellowHead,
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
                    vendorBusinessName: post['vendor_businessname'] ?? 'Unknown',
                    vendorLogo: post['vendor_logo'] ?? '',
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
          final bottomPadding = screenHeight * 0.11;

          return Padding(
            padding: const EdgeInsets.fromLTRB(13, 16, 13, 0), // 👈 Only top/side padding here
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PostScreen()),
                        ).then((value) {
                          _refreshPosts();
                        });
                      },
                      child: Ink(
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
                        child: const Center(
                          child: Text(
                            'Add New Post',
                            style: TextStyle(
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
                ),
                SizedBox(height: bottomPadding), // 👈 Add bottom space below the button
              ],
            ),
          );
        },
      ),
    );
  }
}


class InstagramPost extends StatefulWidget {
  final int postId;
  final String title;
  final String content;
  final String mediaUrl;
  final String postType;
  final int likesCount;
  final int commentsCount;
  final String vendorBusinessName;
  final String vendorLogo;
  final VoidCallback? onDeleteSuccess;

  const InstagramPost({
    super.key,
    required this.postId,
    required this.title,
    required this.content,
    required this.mediaUrl,
    required this.postType,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.onDeleteSuccess,
    required this.vendorBusinessName,
    required this.vendorLogo,
  });

  @override
  State<InstagramPost> createState() => _InstagramPostState();
}

class _InstagramPostState extends State<InstagramPost> {
  bool _isSharing = false;

  Future<void> _sharePost() async {
    String message = '${widget.title.isNotEmpty ? widget.title + '\n\n' : ''}'
        '${widget.content}\n\n'
        'Check out this post on SavieshClub!'
        '${widget.mediaUrl.isNotEmpty ? '\n${widget.mediaUrl}' : ''}';

    await Share.share(message, subject: 'SavieshClub Post');
  }


  void _showDeleteConfirmationDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorIdStr = prefs.getString('vendor_id');
    int vendorId = int.tryParse(vendorIdStr ?? '') ?? 0;

    if (vendorId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor ID not found. Cannot delete post.')),
      );
      return;
    }

    final originalContext = context;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.black,
          title: const Text("Are you sure", style: TextStyle(color: AppColors.yellowHead)),
          content: const Text("Do you want to delete this post?", style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("No", style: TextStyle(color: AppColors.yellowHead)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                bool success = await deletePost(originalContext, widget.postId, vendorId);

                if (success) {
                  _showDialog(
                    originalContext,
                    title: 'Deleted',
                    content: 'The post has been deleted successfully.',
                    onOkay: () {
                      if (widget.onDeleteSuccess != null) {
                        widget.onDeleteSuccess!();
                      }
                    },
                  );
                }
              },
              child: const Text("Yes", style: TextStyle(color: AppColors.yellowHead)),
            ),
          ],
          actionsAlignment: MainAxisAlignment.center,
        );
      },
    );
  }

  void _showDialog(BuildContext context, {required String title, required String content, VoidCallback? onOkay}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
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
                shadows: const [BoxShadow(color: Color(0x3F000000), blurRadius: 4, offset: Offset(0, 4))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 60, color: Color(0xFFFEEB89)),
                  const SizedBox(height: 10),
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(content, style: const TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> deletePost(BuildContext context, int postId, int vendorId) async {
    final String url = 'https://www.savieshclub.com/restapi/vendor/deletePost.php?post_id=$postId&user_id=$vendorId';

    try {
      final response = await http.delete(Uri.parse(url), headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return true;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Failed: ${data['message'] ?? "Unknown error"}')),
          );
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete post. Server error.')),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error deleting post')),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: widget.vendorLogo.isNotEmpty
                    ? NetworkImage(widget.vendorLogo)
                    : const AssetImage('assets/images/image (1).png') as ImageProvider,
              ),
              const SizedBox(width: 10),
              Text(
                widget.vendorBusinessName,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Urbanist', fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Theme(
                data: Theme.of(context).copyWith(popupMenuTheme: const PopupMenuThemeData(color: Colors.black)),
                child: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PostScreen(postId: widget.postId)),
                      );
                    } else if (value == 'delete') {
                      _showDeleteConfirmationDialog(context);
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18, color: Color(0xFFFEEB89)),
                          SizedBox(width: 10),
                          Text("Edit", style: TextStyle(color: Color(0xFFFEEB89))),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Color(0xFFFEEB89)),
                          SizedBox(width: 10),
                          Text("Delete", style: TextStyle(color: Color(0xFFFEEB89))),
                        ],
                      ),
                    ),
                  ],
                  icon: const Icon(Icons.more_vert, color: Color(0xFFFEEB89)),
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: widget.mediaUrl.isNotEmpty
                ? Image.network(
              widget.mediaUrl,
              width: double.infinity,
              height: 250,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                              color: AppColors.yellowHead,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                        (loadingProgress.expectedTotalBytes ?? 1)
                        : null,
                  ),
                );
              },
            )
                : Container(),
          ),
          const SizedBox(height: 10),
          Text(widget.content, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 10),
          Row(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.favorite_border, color: Color(0xFFB19607)),
                    onPressed: () {},
                  ),
                  const SizedBox(width: 2),
                  Text(
                    widget.likesCount.toString(),
                    style: const TextStyle(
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
                    icon: const Icon(Icons.comment_outlined, color: Color(0xFFB19607)),
                    onPressed: () {},
                  ),
                  const SizedBox(width: 2),
                  Text(
                    widget.commentsCount.toString(),
                    style: const TextStyle(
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
                icon: const Icon(Icons.share_sharp, color: Color(0xFFB19607)),
                onPressed: _isSharing
                    ? null
                    : () async {
                  setState(() {
                    _isSharing = true;
                  });

                  try {
                    await _sharePost();
                  } catch (e) {
                    debugPrint("Share error: $e");
                  } finally {
                    setState(() {
                      _isSharing = false;
                    });
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}