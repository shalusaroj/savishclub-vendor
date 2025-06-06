import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../../widgets/backbutton.dart';

class ContentDetailPage extends StatefulWidget {
  final int contentId;
  final List<dynamic> contentItems;
  final bool isVideoTab;

  const ContentDetailPage({
    super.key,
    required this.contentId,
    required this.contentItems,
    required this.isVideoTab,
  });

  @override
  State<ContentDetailPage> createState() => _ContentDetailPageState();
}

class _ContentDetailPageState extends State<ContentDetailPage> {
  Map<String, dynamic>? contentDetails;
  bool isLoading = true;
  bool hasError = false;
  VideoPlayerController? _videoController;
  bool isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchContentDetails();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> fetchContentDetails() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    final url = Uri.parse(
        'https://www.savieshclub.com/restapi/vendor/get_content_details.php?content_id=${widget.contentId}');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody['success'] == true) {
          setState(() {
            contentDetails = jsonBody['content'];
            isLoading = false;
          });

          if (widget.isVideoTab && contentDetails!['media_url'] != null) {
            final videoUrl = contentDetails!['media_url'].startsWith('http')
                ? contentDetails!['media_url']
                : 'https://savieshclub.com/admin/${contentDetails!['media_url']}';

            _videoController = VideoPlayerController.network(videoUrl)
              ..initialize().then((_) {
                setState(() {
                  isVideoInitialized = true;
                });
              });
          }
        } else {
          setState(() {
            hasError = true;
            isLoading = false;
          });
        }
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch URL')),
      );
    }
  }

  Future<void> _shareMediaTo(String platform) async {
    final mediaUrl = contentDetails!['media_url'];
    if (mediaUrl == null || mediaUrl.isEmpty) return;

    final fullUrl = mediaUrl.startsWith('http')
        ? mediaUrl
        : 'https://savieshclub.com/admin/$mediaUrl';

    try {
      final response = await http.get(Uri.parse(fullUrl));
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/shared_media.jpg');
        await file.writeAsBytes(bytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text:
          '${contentDetails!['title'] ?? ''}\n\n${contentDetails!['description'] ?? ''}',
        );
      } else {
        _showSnack('Failed to download media for sharing');
      }
    } catch (e) {
      _showSnack('Error sharing media: $e');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final baseUrl = 'https://savieshclub.com/admin/';

    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : hasError || contentDetails == null
          ? Center(
        child: Text(
          'Failed to load content details.',
          style: TextStyle(color: Colors.red.shade400),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 60,),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackButtonWidget(),
                SizedBox(width: 40,),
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
            const SizedBox(height: 60),




            Center(
              child: ClipRRect(
                child: widget.isVideoTab
                    ? (isVideoInitialized && _videoController != null
                    ? AspectRatio(
                  aspectRatio:
                  _videoController!.value.aspectRatio,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      VideoPlayer(_videoController!),
                      VideoProgressIndicator(
                        _videoController!,
                        allowScrubbing: true,
                      ),
                      Center(
                        child: IconButton(
                          icon: Icon(
                            _videoController!.value.isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                            color: Colors.amber,
                            size: 50,
                          ),
                          onPressed: () {
                            setState(() {
                              _videoController!.value.isPlaying
                                  ? _videoController!.pause()
                                  : _videoController!.play();
                            });
                          },
                        ),
                      )
                    ],
                  ),
                )
                    : const SizedBox(
                  height: 208,
                  width: 215,
                  child: Center(
                      child: CircularProgressIndicator()),
                ))
                    : Image.network(
                  contentDetails!['media_url'] != null &&
                      (contentDetails!['media_url'] as String)
                          .startsWith('http')
                      ? contentDetails!['media_url']
                      : baseUrl +
                      (contentDetails!['media_url'] ?? ''),
                  fit: BoxFit.cover,
                  width:215,
                  height: 208,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 40),

            Text(
                'Caption',
                style: TextStyle(
                  color: const Color(0xFF999999) /* light-grey */,
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),



            Text(
              contentDetails!['title'] ?? '',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            // if (contentDetails!['created_at'] != null)
            //   Text(
            //     DateFormat('dd MMM yyyy, hh:mm a').format(
            //       DateTime.parse(contentDetails!['created_at']),
            //     ),
            //     style: const TextStyle(color: Colors.white70),
            //   ),
            //
            // // Media Preview
            // const SizedBox(height: 16),
            //
            // // Description

            Divider(
              thickness: 1,
              color: Color(0xFFB37C2C),
            ),
            const SizedBox(height: 6),


            Text(
              'Tags',
              style: TextStyle(
                color: const Color(0xFF999999) /* light-grey */,
                fontSize: 16,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
              ),
            ),

            Text(
              contentDetails!['description'] ?? '',
              style:
              const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 24),

          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: () {
            // Share a URL or some text
            final String shareText = 'Check out this awesome post: https://www.savieshclub.com';

            Share.share(shareText);
          },
          child: Container(
            width: double.infinity,
            height: 49,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.share, color: Color(0xFF545454)),
                SizedBox(width: 15),
                Text(
                  'Share Post',
                  style: TextStyle(
                    color: Color(0xFF545454),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Urbanist',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

    );
  }
}

