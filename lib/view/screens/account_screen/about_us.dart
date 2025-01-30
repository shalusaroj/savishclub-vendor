import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({Key? key}) : super(key: key);

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  TextSpan? termsContent;

  @override
  void initState() {
    super.initState();
    fetchTermsAndConditions();
  }

  Future<void> fetchTermsAndConditions() async {
    const url = 'https://www.savieshclub.com/restapi/about-us.php';
    try {
      final response = await http.get(Uri.parse(url));
      print('Response body: ${response.body}'); // Debugging the response body
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success' && jsonResponse['data'] != null) {
          final Map<String, dynamic> data = jsonResponse['data'];

          setState(() {
            termsContent = parseAboutUsToTextSpan(data);
          });
        } else {
          print('Invalid response format');
          setState(() {
            termsContent = TextSpan(text: 'No content available.');
          });
        }
      } else {
        print('Failed to load terms: ${response.statusCode}');
        setState(() {
          termsContent = TextSpan(text: 'Failed to load terms.');
        });
      }
    } catch (e) {
      print('Error fetching terms and conditions: $e');
      setState(() {
        termsContent = TextSpan(text: 'Error fetching terms.');
      });
    }
  }

  TextSpan parseAboutUsToTextSpan(Map<String, dynamic> data) {
    final String title = data['title'] ?? 'About Us';
    final String content = data['content'] ?? '';

    return TextSpan(
      children: [
        // Title
        TextSpan(
          text: "$title\n\n",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black, // Making title black
          ),
        ),
        // Content
        TextSpan(
          text: "$content\n\n",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.black54,
          ),
        ),
      ],
    );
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
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "About Us",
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
            text: termsContent!,
          ),
        ),
      ),
    );
  }
}
