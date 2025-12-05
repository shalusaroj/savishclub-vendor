import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/khata_book_screen.dart';
import 'package:savishclub_vendor/view/screens/khatabook_details.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../widgets/BalanceOverviewCard.dart';
import '../../widgets/BottomButtons.dart';
import '../../widgets/HeaderSection.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/TransactionList.dart';
import '../../widgets/UserInfoHeader.dart';
import '../../widgets/coloors.dart';
import 'helper/hasInternetConnection.dart';

class SingleCusSupScreen extends StatefulWidget {
  final String userId;

  SingleCusSupScreen({required this.userId});

  @override
  _SingleCusSupScreenState createState() => _SingleCusSupScreenState();
}

class _SingleCusSupScreenState extends State<SingleCusSupScreen> with SingleTickerProviderStateMixin {
  TextEditingController _nameController = TextEditingController();
  late AnimationController _controller;
  late Animation<double> _animation;
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _transactions = [];
  Map<String, dynamic>? _userData;
  bool _isLoading = false;
  bool _isFetchingMore = false;
  int _currentPage = 1;
  final int _limit = 10;
  bool _hasMoreData = true;

  @override
  void initState() {
    super.initState();
    _fetchTransaction();
    _controller = AnimationController(vsync: this, duration: Duration(seconds: 1))..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 10).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 && !_isFetchingMore && _hasMoreData) {
      _currentPage++;
      _fetchTransaction();
    }
  }

  Future<void> _fetchTransaction({bool showErrorScreen = true}) async {
    if (_isFetchingMore) return;

    // ✅ Internet Check
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _fetchTransaction();    // Retry
              },
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      _isFetchingMore = true;
      if (_currentPage == 1) _isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      _endLoading();
      return;
    }

    final url = Uri.parse(
      'https://www.savieshclub.com/restapi/vendor/khatabookTransections.php?vendor_id=$vendorId&user_id=${widget.userId}&page=$_currentPage&limit=$_limit',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> newTransactions = responseData['transactions'] ?? [];

        setState(() {
          _userData = responseData['user'];
          _transactions.addAll(newTransactions);
          if (newTransactions.length < _limit) _hasMoreData = false;
        });
      } else {
        _showError("Failed to fetch transactions.");
      }
    } catch (e) {
      _showError("An error occurred while fetching data.");
    } finally {
      _endLoading();
    }
  }

  void _endLoading() {
    setState(() {
      _isLoading = false;
      _isFetchingMore = false;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return "Invalid Date";

    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      String formattedDate = "${parsedDate.day} ${_getMonth(parsedDate.month)} ${parsedDate.year.toString().substring(2)}";
      String formattedTime = "${parsedDate.hour % 12 == 0 ? 12 : parsedDate.hour % 12}:${parsedDate.minute.toString().padLeft(2,'0')} ${parsedDate.hour >= 12 ? 'PM' : 'AM'}";
      return "$formattedDate, $formattedTime";
    } catch (e) {
      print("❌ Error parsing date: $dateTime — $e");
      return "Invalid Date";
    }
  }

  String _getMonth(int month) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return months[month - 1];
  }

  Future<List<double>> _calculateBalances({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context);          // Close NoInternetScreen
                _calculateBalances();            // Retry the balance calculation
              },
            ),
          ),
        );
      }
      return []; // Return empty list if no internet
    }

    List<double> balances = List.filled(_transactions.length, 0.0);
    double balance = 0.0;
    for (int i = _transactions.length - 1; i >= 0; i--) {
      String type = _transactions[i]['transaction_type']?.toString() ?? '';
      bool isPaid = type == 'paid';
      double amount = double.tryParse(_transactions[i]['amount']?.toString() ?? '0') ?? 0.0;
      balance = isPaid ? balance - amount : balance + amount;
      balances[i] = balance;
    }
    return balances;
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double columnWidth = MediaQuery.of(context).size.width / 3.2;
    String partyName = _userData?['name']?.toString() ?? 'Unknown';
    String userId = '';
    if (_userData != null && _userData!['user_id'] != null) {
      userId = _userData!['user_id'].toString();
    }
    String userType = _userData?['customer_type']?.toString() ?? 'Unknown';
    String phoneNumber = _userData?['phone_number']?.toString() ?? 'N/A';

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => KhataBookScreen()));
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xff1c2227),
        appBar: HeaderSection(
          nameController: _nameController,
          userType: userType,
          phoneNumber: phoneNumber,
          partyName: partyName,
          userId: userId,
        ),
        body: _isLoading && _transactions.isEmpty
            ?  Center(child: CircularProgressIndicator(color: AppColors.yellowHead,))
            : _transactions.isEmpty
            ? UserInfoHeader(partyName: partyName, animation: _animation)
            : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              const SizedBox(height: 30),
              BalanceOverviewCard(balanceFuture: _calculateBalances()),
              const SizedBox(height: 20),
              Container(
                height: 60,
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(0.50, -1.64),
                    end: Alignment(0.50, 1.00),
                    colors: [AppColors.charcoal, AppColors.charcoalDark],
                  ),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(width: 0.5, color: Color(0x5BD4AD55)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                        width: columnWidth,
                        child: const Text(
                          "ENTRIES",
                          style: TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500),
                        )),
                    const Text("YOU GOT",
                        style: TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                    const Text("YOU GIVE",
                        style: TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Urbanist', fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (!_isFetchingMore &&
                        scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
                        _hasMoreData) {
                      _currentPage++;
                      _fetchTransaction();
                    }
                    return false;
                  },
                  child: TransactionList(
                    scrollController: _scrollController,
                    transactions: _transactions,
                    balanceFuture: _calculateBalances(),
                    formatDateTime: _formatDateTime,
                    columnWidth: columnWidth,
                    onTransactionTap: (transaction, balance) async {
                      final int transactionId = transaction['transaction_id'];
                      final int userId = transaction['user_id'];
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              KhataBookDetails(transactionId: transactionId, userId: userId, balance: balance),
                        ),
                      );
                      if (result == true) {
                        await _fetchTransaction();
                        setState(() {});
                      }
                    },
                  ),
                ),
              ),
              if (_isFetchingMore) const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(color: AppColors.yellowHead)),
            ],
          ),
        ),
        bottomNavigationBar: BottomButtons(partyName: partyName, userId: widget.userId),
      ),
    );
  }
}
