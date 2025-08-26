import 'package:flutter/material.dart';
import 'package:flutter_draggable_gridview/constants/colors.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../widgets/NoInternetScreen.dart';
import '../../../widgets/backbutton.dart';
import '../helper/hasInternetConnection.dart';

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

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchTermsAndConditions();             // Retry fetching data
              },
            ),
          ),
        );
      }
      return;
    }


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
            color: Color(0xFFE6E6E6),
          ),
        ));
      } else if (tag == 'p') {
        spans.add(TextSpan(
          text: "$content\n\n",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Color(0xFFE6E6E6),
          ),
        ));
      }
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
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
                  const SizedBox(width: 50),
                  const Text(
                    'Terms & Conditions',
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
                  ?  Center(
                child: CircularProgressIndicator(color: Color(0xFFFEEB89),),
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
