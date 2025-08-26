import 'package:flutter/material.dart';
import 'package:flutter_draggable_gridview/constants/colors.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import 'helper/hasInternetConnection.dart';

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
            color: Color(0xFFE6E6E6),// Making title black
          ),
        ),
        // Content
        TextSpan(
          text: "$content\n\n",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Color(0xFFE6E6E6),
          ),
        ),
      ],
    );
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
                  const SizedBox(width: 40),
                  const Text(
                    'About Us',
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
                text: termsContent!,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
