import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/post_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';


class InstagramPage extends StatefulWidget {
  @override
  _InstagramPageState createState() => _InstagramPageState();
}

class _InstagramPageState extends State<InstagramPage> {
  // Declare a list to hold the posts
  List<dynamic> posts = [];

  @override
  void initState() {
    super.initState();
    // Call the API when the widget is initialized
    _fetchPosts();
  }





  Future<void> _fetchPosts() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    print('Retrieved Vendor ID from SharedPreferences: $vendorId');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    var url = Uri.parse('https://www.savieshclub.com/restapi/vendor/getUserPosts.php?user_id=$vendorId');

    // Print the URL being requested (the request body for GET is usually part of the URL)
    print("Request URL: $url");

    try {
      // Sending a GET request to the API
      var response = await http.get(url, headers: {"Content-Type": "application/json"});

      if (response.statusCode == 200) {
        // If the server returns a 200 OK response, parse the JSON
        var responseData = jsonDecode(response.body);
        print("Response Data: $responseData");

        // If the status is success, update the list of posts
        if (responseData['status'] == 'success') {
          setState(() {
            posts = responseData['data']; // Populate the posts list with the fetched data
          });
        }
      } else {
        // If the server returns an error response, print it
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,

        title: Center(
            child: Text("Posts & Events", style: TextStyle(fontSize: 17, color: Colors.white))),
      ),
      body: posts.isEmpty
          ? Center(child: CircularProgressIndicator()) // Show loading indicator if no posts
          : ListView.builder(
        itemCount: posts.length, // Use the length of posts list for item count
        itemBuilder: (context, index) {
          // Access each post from the posts list
          var post = posts[index];
          return InstagramPost(
            postId: post['id'],
            title: post['title'],
            content: post['content'],
            mediaUrl: post['media_url'],
            postType: post['post_type'],
          );
        },
      ),
      bottomNavigationBar: Container(
        color: Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        child: SizedBox(
          height: 60,
          child: TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PostScreen()),
              );
            },
            style: TextButton.styleFrom(
              backgroundColor: Color(0xFFF4AA62), // Button color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Rounded corners
              ),
            ),
            child: Text(
              'Add Post',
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
}

class InstagramPost extends StatelessWidget {
  final int postId;
  final String title;
  final String content;
  final String mediaUrl;
  final String postType;

  InstagramPost({
    required this.postId,
    required this.title,
    required this.content,
    required this.mediaUrl,
    required this.postType,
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


  Future<void> deletePost(int postId, int userId) async {
    final String url = 'https://www.savieshclub.com/restapi/vendor/deletePost.php';

    final response = await http.delete(
      Uri.parse('$url?post_id=$postId&user_id=$userId'),
    );

    if (response.statusCode == 200) {
      // If the server returns a 200 OK response, then the post was deleted successfully.
      print('Post deleted successfully');
    } else {
      // If the server did not return a 200 OK response, then something went wrong.
      print('Failed to delete post. Status code: ${response.statusCode}');
      print('Response: ${response.body}');
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context, int postId, int userId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Are you sure?"),
          content: Text("Do you want to delete this post? This action cannot be undone."),
          actions: [
            TextButton(
              onPressed: () {
                // Close the dialog
                Navigator.of(context).pop();
              },
              child: Text("No"),
            ),
            TextButton(
              onPressed: () async {
                await deletePost(postId, userId); // Call the deletePost function
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => InstagramPage()), // Replace with the appropriate screen
                );
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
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
                "Username", // You can customize this with the actual username if you have it in the API response
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Spacer(),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    // Navigate to the EditPostScreen and pass the postId
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PostScreen(postId: postId), // Pass postId here
                      ),
                    );
                  } else if (value == 'delete') {
                    _showDeleteConfirmationDialog(context, postId, 127);
                  }
                },
                itemBuilder: (BuildContext context) {
                  return [
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 10),
                          Text("Edit"),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18),
                          SizedBox(width: 10),
                          Text("Delete"),
                        ],
                      ),
                    ),
                  ];
                },
                icon: Icon(Icons.more_vert),
              ),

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
                  return child; // Image is loaded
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
                : Container(), // Show an empty container if no media URL is provided
          ),
          SizedBox(height: 10),
          Text(
            content, // Display the content of the post
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.favorite_border),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.comment_outlined),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.share_sharp),
                onPressed: () {
                  _sharePost();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
