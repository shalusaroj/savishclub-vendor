import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FaqScreen extends StatefulWidget {
  const FaqScreen({Key? key}) : super(key: key);

  @override
  State<FaqScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<FaqScreen> {
  List<TextSpan>? termsContent;

  @override
  void initState() {
    super.initState();
    fetchTermsAndConditions();
  }

  Future<void> fetchTermsAndConditions() async {
    const url = 'https://www.savieshclub.com/restapi/faqs.php';
    try {
      final response = await http.get(Uri.parse(url));
      print('Response body: ${response.body}'); // Debugging the response body
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success' && jsonResponse['data'] != null) {
          final List<dynamic> data = jsonResponse['data'];

          setState(() {
            termsContent = parseFaqToTextSpans(data);
          });
        } else {
          print('Invalid response format');
          setState(() {
            termsContent = [TextSpan(text: 'No content available.')];
          });
        }
      } else {
        print('Failed to load terms: ${response.statusCode}');
        setState(() {
          termsContent = [TextSpan(text: 'Failed to load terms.')];
        });
      }
    } catch (e) {
      print('Error fetching terms and conditions: $e');
      setState(() {
        termsContent = [TextSpan(text: 'Error fetching terms.')];
      });
    }
  }

  List<TextSpan> parseFaqToTextSpans(List<dynamic> faqs) {
    final List<TextSpan> spans = [];

    for (var faq in faqs) {
      final String heading = faq['heading'];
      final String content = faq['content'] ?? '';

      // Add heading
      spans.add(TextSpan(
        text: "$heading\n\n",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ));

      // Add content
      spans.add(TextSpan(
        text: "$content\n\n",
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: Colors.black54,
        ),
      ));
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
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "FAQs",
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
              children: termsContent!,
            ),
          ),
        ),
      ),
    );
  }
}
