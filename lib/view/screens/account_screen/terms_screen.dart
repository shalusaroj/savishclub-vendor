import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TermsScreen extends StatefulWidget {
  const TermsScreen({Key? key}) : super(key: key);

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  List<TextSpan>? termsContent;

  @override
  void initState() {
    super.initState();
    fetchTermsAndConditions();
  }

  Future<void> fetchTermsAndConditions() async {
    const url = 'https://www.savieshclub.com/restapi/terms-and-conditions.php';
    try {
      final response = await http.get(Uri.parse(url));
      print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success' && jsonResponse['data'] != null) {
          final data = jsonResponse['data'];
          final String content = data['content'];

          setState(() {
            termsContent = parseHtmlToTextSpans(content);
          });
        } else {
          print('Invalid response format');
        }
      } else {
        print('Failed to load terms: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching terms and conditions: $e');
    }
  }

  List<TextSpan> parseHtmlToTextSpans(String htmlContent) {
    final List<TextSpan> spans = [];
    final RegExp tagRegExp = RegExp(r'<(\/?)(h1|h2|p)>(.*?)<\/\2>', dotAll: true);
    final matches = tagRegExp.allMatches(htmlContent);

    for (final match in matches) {
      final tag = match.group(2);
      final content = match.group(3)?.trim() ?? '';

      if (tag == 'h1' || tag == 'h2') {
        spans.add(TextSpan(
          text: "$content\n\n",
          style: TextStyle(
            fontSize: tag == 'h1' ? 20 : 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ));
      } else if (tag == 'p') {
        spans.add(TextSpan(
          text: "$content\n\n",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.black54,
          ),
        ));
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
          "Terms & Conditions",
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
