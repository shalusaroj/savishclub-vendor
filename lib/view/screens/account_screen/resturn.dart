import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ResturnScreen extends StatefulWidget {
  const ResturnScreen({Key? key}) : super(key: key);

  @override
  State<ResturnScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<ResturnScreen> {
  List<TextSpan>? termsContent;

  @override
  void initState() {
    super.initState();
    fetchPrivcyData();
  }

  Future<void> fetchPrivcyData() async {
    const url = 'https://www.savieshclub.com/restapi/return-and-refund-policy.php';
    try {
      print('Fetching return and refund policy data...');
      final response = await http.get(Uri.parse(url));

      // Print response status code and body to debug
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('Decoded JSON Response: $jsonResponse');

        if (jsonResponse['status'] == 'success' && jsonResponse['data'] != null) {
          final data = jsonResponse['data'];
          final String content = data['content'];

          setState(() {
            termsContent = parseContentToTextSpans(content);
          });
        } else {
          print('Invalid response format');
        }
      } else {
        print('Failed to load privacy policy: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching privacy policy: $e');
    }
  }

  List<TextSpan> parseContentToTextSpans(String content) {
    final List<TextSpan> spans = [];

    // Split the content into lines
    final lines = content.split('\n');

    for (final line in lines) {
      if (line.isNotEmpty) {
        TextSpan span;

        // Check if the line starts with a heading indicator (e.g., '1.', '2.', etc.)
        if (line.startsWith(RegExp(r'^\d+\.')) || line.startsWith("Return & Refund Policy")) {
          // If it’s a heading, style it with dark and bold font
          span = TextSpan(
            text: "$line\n\n",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,  // Dark color for headings
            ),
          );
        } else {
          // For other content, keep the normal style
          span = TextSpan(
            text: "$line\n\n",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Colors.black54,  // Lighter color for regular text
            ),
          );
        }

        spans.add(span);
      }
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 26,
            color: Colors.white,
          ),
          onPressed: () {
            // Pop the current screen and return to the previous screen
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Return & Refund Policy",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart_outlined,
              size: 26,
              color: Colors.white,
            ),
            onPressed: () {
              print("Cart icon pressed");
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 40),
        child: SingleChildScrollView(
          child: termsContent == null
              ? const Center(
            child: CircularProgressIndicator(),
          )
              : RichText(
            text: TextSpan(
              children: termsContent,
            ),
          ),
        ),
      ),
    );
  }
}
