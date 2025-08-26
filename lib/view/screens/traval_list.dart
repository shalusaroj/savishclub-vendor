import 'package:flutter/material.dart';
import 'package:flutter_draggable_gridview/constants/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:savishclub_vendor/view/screens/TravalChat_screen.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/TravelBookingCard.dart';
import '../../widgets/TravelBottomBar.dart';
import '../../widgets/backbutton.dart';
import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class TravelListScreen extends StatefulWidget {
  @override
  _TravelListScreenState createState() => _TravelListScreenState();
}

class _TravelListScreenState extends State<TravelListScreen> {
  List<Map<String, dynamic>> bookings = [];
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
    _fetchTravelBookings(page: currentPage);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore &&
          hasMore &&
          !isLoading) {
        _fetchMoreTravelBookings();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchTravelBookings({int page = 1, bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close retry screen
                _fetchTravelBookings(page: page); // Retry current page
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
        bookings = [];
        hasMore = true;
      });
    } else {
      setState(() {
        isLoadingMore = true;
      });
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
      return;
    }

    final url = Uri.parse(
      "https://www.savieshclub.com/restapi/vendor/travel-support.php?action=get_queries&vendor_id=$vendorId&page=$page&limit=$limit",
    );

    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    try {
      final response = await http.get(url, headers: headers);

      print("🔵 Response body: ${response.body}");

      if (response.statusCode == 200) {
        final decodedResponse = json.decode(response.body);

        List<Map<String, dynamic>> fetchedBookings =
        List<Map<String, dynamic>>.from(decodedResponse['queries'] ?? []);

        setState(() {
          if (page == 1) {
            bookings = fetchedBookings;
          } else {
            bookings.addAll(fetchedBookings);
          }

          hasMore = fetchedBookings.length == limit;
          currentPage = page;
          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to fetch booking data")),
          );
        }
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    } catch (e) {
      print("❌ Error fetching travel bookings: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching data")),
        );
      }
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _fetchMoreTravelBookings() async {
    if (!hasMore) return;
    await _fetchTravelBookings(page: currentPage + 1);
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
                    'Travel support list',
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
                      ?  CircularProgressIndicator(color: Color(0xFFFEEB89),)
                      : error != null
                      ? Text("Error: $error", style: const TextStyle(color: Colors.red))
                      : bookings.isEmpty
                      ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 137,
                        width: 173,
                        child: Image.asset(
                          "assets/images/travallist.png",
                          fit: BoxFit.fill,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "No queries found yet.",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFEEB89),
                        ),
                      ),
                    ],
                  )
                      : ListView.builder(
                    controller: _scrollController,
                    itemCount: bookings.length + (isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == bookings.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89))),
                        );
                      }
                      return TravelBookingCard(
                        booking: bookings[index],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TravalchatScreen(
                                supportId: bookings[index]["id"],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: TravelBottomBar(),
      ),
    );
  }

}
