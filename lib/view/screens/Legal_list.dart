import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/legal_query_card.dart';
import '../../widgets/legal_support_bottom_bar.dart';
import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class LegalSupportListScreen extends StatefulWidget {
  @override
  _LegalSupportQueriesScreenState createState() => _LegalSupportQueriesScreenState();
}

class _LegalSupportQueriesScreenState extends State<LegalSupportListScreen> {
  List<dynamic> queries = [];
  bool isLoading = true;
  bool isFetchingMore = false;
  bool hasMore = true;
  String? error;
  int page = 1;
  final int limit = 10;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    fetchLegalQueries();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200 &&
        !isFetchingMore &&
        hasMore) {
      fetchLegalQueries();
    }
  }

  Future<void> fetchLegalQueries() async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close the NoInternetScreen
                fetchLegalQueries();    // Retry fetch
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      setState(() => isLoading = false);
      return;
    }

    if (page == 1) {
      setState(() => isLoading = true);
    } else {
      setState(() => isFetchingMore = true);
    }

    final String url =
        "https://www.savieshclub.com/restapi/vendor/legal-support.php?action=get_queries&vendor_id=$vendorId&page=$page&limit=$limit";

    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    print("📤 Request URL: $url");
    print("📤 Request Headers: $headers");

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print("📥 API Response Page $page: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["status"] == "success") {
          List<dynamic> newQueries = data["queries"];
          setState(() {
            queries.addAll(newQueries);
            hasMore = newQueries.length == limit;
            isLoading = false;
            isFetchingMore = false;
            page++;
          });
        } else {
          throw Exception("Failed to fetch queries");
        }
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
        isFetchingMore = false;
      });
      print("❌ API Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
      return  WillPopScope(
        onWillPop: () async {
          // Navigate to Dashboard when device back button is pressed
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashBoardScreen()),
          );
          return false;
        },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16),
          child: Column(
            children: [
              const SizedBox(height: 60),
              Row(
                children: [
                  BackButtonWidget(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => DashBoardScreen()),
                            (route) => false,
                      );
                    },
                  ),
                  const SizedBox(width: 40),
                  const Text(
                    'Legal support list',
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
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: isLoading
                      ? const CircularProgressIndicator(color: Color(0xFFFEEB89))
                      : error != null
                      ? Text("Error: $error", style: const TextStyle(color: Colors.red))
                      : queries.isEmpty
                      ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 129,
                        width: 229,
                        child: Image.asset(
                          "assets/images/legallist.png",
                          fit: BoxFit.fill,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "No queries found yet.",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:Color(0xFFFEEB89),
                        ),
                      ),
                    ],
                  )
                      : ListView.builder(
                    controller: _scrollController,
                    itemCount: queries.length + (isFetchingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < queries.length) {
                        return LegalQueryCard(query: queries[index]);
                      } else {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89))),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const LegalSupportBottomBar(),
      ),
    );
  }
}
