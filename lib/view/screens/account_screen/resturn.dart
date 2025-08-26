import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../widgets/NoInternetScreen.dart';
import '../../../widgets/backbutton.dart';
import '../helper/hasInternetConnection.dart';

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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchPrivcyData();             // Retry fetching data
              },
            ),
          ),
        );
      }
      return;
    }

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
              color: Color(0xFFE6E6E6),  // Dark color for headings
            ),
          );
        } else {
          // For other content, keep the normal style
          span = TextSpan(
            text: "$line\n\n",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Color(0xFFE6E6E6),  // Lighter color for regular text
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
      backgroundColor: Colors.black,
      body:  SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 18.0,right: 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Row(
                children: [
                  const BackButtonWidget(),
                  const SizedBox(width: 40),
                  const Text(
                    'Return & Refund Policy',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              termsContent == null
                  ? const Center(
                child: CircularProgressIndicator(color:Color(0xFFFEEB89)),
              )
                  : RichText(
                text: TextSpan(
                  children: termsContent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
