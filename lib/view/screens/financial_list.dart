import 'package:flutter/material.dart';
import 'package:flutter_draggable_gridview/constants/colors.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/create_query_button.dart';
import '../../widgets/financial_support_listview.dart';
import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class FinancialSupportScreenList extends StatefulWidget {
  @override
  _FinancialSupportScreenState createState() => _FinancialSupportScreenState();
}

class _FinancialSupportScreenState extends State<FinancialSupportScreenList> {
  List<dynamic> queries = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 1;
  final int limit = 10;
  String? error;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchQueries(page: currentPage);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore &&
          hasMore &&
          !isLoading) {
        fetchMoreQueries();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchQueries({int page = 1, bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close no-internet screen
                fetchQueries(page: page); // Retry
              },
            ),
          ),
        );
      }
      return;
    }

    if (page == 1) {
      setState(() {
        isLoading = true;
        error = null;
        queries = [];
        hasMore = true;
      });
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
      return;
    }

    final url =
        "https://www.savieshclub.com/restapi/vendor/financial-support.php?action=get_queries&vendor_id=$vendorId&page=$page&limit=$limit";

    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    print("📤 Request URL: $url");

    try {
      final response = await http.get(Uri.parse(url), headers: headers);

      print("📥 Response Status Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "success") {
          final List<dynamic> fetchedQueries = data["queries"] ?? [];

          setState(() {
            if (page == 1) {
              queries = fetchedQueries;
            } else {
              queries.addAll(fetchedQueries);
            }
            isLoading = false;
            isLoadingMore = false;
            hasMore = fetchedQueries.length == limit;
            currentPage = page;
          });
        } else {
          // Failure status from API, treat as an error/no data
          throw Exception("Failed to fetch queries");
        }
      } else {
        // HTTP error, treat as an error/no data
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      // Catch network or parsing errors
      setState(() {
        error = e.toString();
        isLoading = false;
        isLoadingMore = false;
        // Ensure queries is empty on error if it wasn't already cleared at the start
        if (page == 1) {
          queries = [];
        }
      });
    }
  }

  Future<void> fetchMoreQueries() async {
    if (!hasMore) return;
    setState(() {
      isLoadingMore = true;
    });
    await fetchQueries(page: currentPage + 1);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => DashBoardScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF101010),
        body: Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16),
          child: Column(
            children: [
              const SizedBox(height: 60),
              Stack(
                alignment: Alignment.center,
                children: [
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
                    ],
                  ),
                  Center(
                    child: Text(
                      'Financial Support List',
                      style: TextStyle(
                        color: const Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: isLoading
                    ? Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89),))
                // If loading is finished AND the queries list is empty,
                // display the 'No queries found yet' UI, regardless of whether
                // an error occurred (error != null) or simply no data was returned.
                    : queries.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 175,
                        width: 175,
                        child: Image.asset(
                          "assets/images/Financial Strategy.png",
                          fit: BoxFit.fill,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        // Display a user-friendly message based on whether an error was registered.
                        error != null
                            ? "Failed to load queries. Please try again."
                            : "No queries found yet.",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:Color(0xFFFEEB89),
                        ),
                      ),
                    ],
                  ),
                )
                    : NotificationListener<ScrollNotification>(
                  onNotification: (scrollNotification) {
                    if (scrollNotification.metrics.pixels >=
                        scrollNotification
                            .metrics.maxScrollExtent -
                            200 &&
                        !isLoadingMore &&
                        hasMore &&
                        !isLoading) {
                      fetchMoreQueries();
                    }
                    return false;
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: FinancialSupportList(
                          queries: queries,
                        ),
                      ),
                      if (isLoadingMore)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                            child:
                            CircularProgressIndicator(color: Color(0xFFFEEB89)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        bottomNavigationBar: const CreateQueryButton(),
      ),
    );
  }
}