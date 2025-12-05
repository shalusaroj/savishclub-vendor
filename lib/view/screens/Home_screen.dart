import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/transaction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import '../../widgets/Ellipseappbar.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/info_row.dart';
import '../../widgets/status_banner.dart';
import '../../widgets/upload_options_modal.dart';
import 'helper/hasInternetConnection.dart';
import 'package:carousel_slider/carousel_slider.dart';


const String _kTargetScrollCardIndexKey = 'targetScrollCardIndex';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {

  TextEditingController responseController = TextEditingController();
  bool showStatusContainer = true;
  bool isEmailVerified = false;
  bool isLoading = true;
  List<int> monthlyOrders = List.filled(6, 0);
  List<String> lastSixMonthLabels = [];
  int documentsCount = 0;
  int productsCount = 0;
  int servicesCount = 0;
  String documentPercentage = "";

  final ScrollController _scrollController = ScrollController();
  int? _targetScrollCardIndex;
  bool _isDataAndPrefsLoaded = false;

  final List<GlobalKey> _infoCardKeys = List.generate(9, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _initializeApp();
    requestPermissions();
  }

  Future<void> _initializeApp() async {
    await Future.wait([
      _loadTargetScrollCardIndex(),
      fetchData(),
    ]);

    if (mounted) {
      setState(() {
        _isDataAndPrefsLoaded = true;
      });

      // Move scroll attempt here
      WidgetsBinding.instance.addPostFrameCallback((_) => _attemptScrollToCard());
    }
  }

  void _attemptScrollToCard() {
    if (_targetScrollCardIndex != null && _scrollController.hasClients) {
      final GlobalKey targetKey = _infoCardKeys[_targetScrollCardIndex!];
      final RenderBox? targetRenderBox = targetKey.currentContext?.findRenderObject() as RenderBox?;

      if (targetRenderBox != null) {
        final RenderBox? scrollRenderBox = context.findRenderObject() as RenderBox?;
        if (scrollRenderBox != null) {
          final Offset localOffset = targetRenderBox.localToGlobal(Offset.zero, ancestor: scrollRenderBox);
          final double targetOffset = localOffset.dy;

          _scrollController.animateTo(
            targetOffset,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );

          _targetScrollCardIndex = null;
          _saveTargetScrollCardIndex(null);
        }
      } else {
        print("DEBUG: Target RenderBox is null. Will retry after a delay...");
        Future.delayed(const Duration(milliseconds: 300), _attemptScrollToCard);
      }
    }
  }

  Future<void> _loadTargetScrollCardIndex() async {
    final prefs = await SharedPreferences.getInstance();
    _targetScrollCardIndex = prefs.getInt(_kTargetScrollCardIndexKey);
    print("DEBUG: Loaded _targetScrollCardIndex: $_targetScrollCardIndex");
  }

  Future<void> _saveTargetScrollCardIndex(int? index) async {
    final prefs = await SharedPreferences.getInstance();
    if (index != null) {
      await prefs.setInt(_kTargetScrollCardIndexKey, index);
    } else {
      await prefs.remove(_kTargetScrollCardIndexKey);
    }
  }

  Future<void> requestPermissions() async {
    PermissionStatus status = await Permission.camera.request();
    if (status != PermissionStatus.granted) {
      print('Camera permission not granted');
    }

    status = await Permission.photos.request();
    if (status != PermissionStatus.granted) {
      print('Photos permission not granted');
    }
  }

  Future<void> fetchData() async {
    // 🔌 Check internet connection
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchData();             // Retry fetching data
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
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    try {
      final url = 'https://www.savieshclub.com/restapi/vendor/vendorHome.php?vendorId=$vendorId';
      final response = await http.get(Uri.parse(url), headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Expires': '0',
      });

      print("API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        List orders = data['orders'];
        DateTime now = DateTime.now();
        List<DateTime> lastSixMonths = List.generate(6, (i) => DateTime(now.year, now.month - (5 - i), 1));

        List<int> tempOrders = List.filled(6, 0);
        List<String> tempLabels = [];

        Map<String, int> ordersMap = {};
        for (var order in orders) {
          int month = order['month'];
          int year = order['year'];
          int orderCount = order['order_count'];
          String monthKey = "$year-${month.toString().padLeft(2, '0')}";
          ordersMap[monthKey] = orderCount;
        }

        for (int i = 0; i < 6; i++) {
          String key = "${lastSixMonths[i].year}-${lastSixMonths[i].month.toString().padLeft(2, '0')}";
          tempOrders[i] = ordersMap[key] ?? 0;
          tempLabels.add(DateFormat('MMM').format(lastSixMonths[i]));
        }

        if (mounted) {
          setState(() {
            monthlyOrders = tempOrders;
            lastSixMonthLabels = tempLabels;
            documentsCount = data['total_documents_required'] ?? 0;
            productsCount = data['products'] ?? 0;
            servicesCount = data['services'] ?? 0;
            documentPercentage = (data['document_verification_percentage'] ?? "").split('.').first;
            responseController.text = data['status'] ?? "";
            isEmailVerified = data['is_email_verified'] == 1;
            showStatusContainer = true;

            if (isEmailVerified && responseController.text.toLowerCase() == "active") {
              Future.delayed(const Duration(seconds: 3), () {
                if (mounted) {
                  setState(() {
                    showStatusContainer = false;
                  });
                }
              });
            }
          });
        }
      }
    } catch (e) {
      print('Error during API request: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _handleCardTap(int index) {
    _targetScrollCardIndex = index;
    _saveTargetScrollCardIndex(index);
  }

  void showUploadOptions() => showUploadOptionsModal(context);

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: isLoading || !_isDataAndPrefsLoaded
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89)))
          : SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 45),
            Padding(
              padding: const EdgeInsets.only(left: 8.0,right: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hello!',
                          style: TextStyle(
                            color: Color(0xFFE7E7E7),
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Urbanist',
                          ),
                        ),
                        Text(
                          getGreeting(),
                          style: const TextStyle(
                            color: Color(0xFFFEEB89),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Urbanist',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Ellipseappbar(
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: const Color(0xFFFEEB89),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TransactionScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
            HomeBanner(),
            SizedBox(height: 10,),

             Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFF1F1F1F),
            borderRadius: BorderRadius.circular(30),
            border: const Border(
              top: BorderSide(
                color: Color(0x5BD4AD55), // सिर्फ़ top border का color
                width: 0.8,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                if (showStatusContainer)
                  StatusBanner(
                    status: responseController.text,
                    isEmailVerified: isEmailVerified,
                  ),
                InfoRow(
                  documentsCount: documentsCount,
                  productsCount: productsCount,
                  servicesCount: servicesCount,
                  documentPercentage: documentPercentage,
                  onCardTap: _handleCardTap,
                  cardKeys: _infoCardKeys,
                ),
              ],
            ),
          ),
        ),


            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }
}

class HomeBanner extends StatefulWidget {
  @override
  _HomeBannerState createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  int _currentIndex = 0;

  final List<String> _bannerImages = [
    "assets/images/homebanner.png",
    "assets/images/homebanner.png",
    "assets/images/homebanner.png",
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 200,
            autoPlay: true,
            enlargeCenterPage: true,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
          items: _bannerImages.map((imagePath) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _bannerImages.asMap().entries.map((entry) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentIndex == entry.key
                    ? const Color(0xFFFEEB89) // active dot
                    : Colors.grey, // inactive dot
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}