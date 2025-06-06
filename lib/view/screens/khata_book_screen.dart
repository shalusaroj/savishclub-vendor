import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:savishclub_vendor/view/screens/add_contact_screen.dart';
import 'package:savishclub_vendor/view/screens/dashbord.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/coloors.dart';
import '../../widgets/custom_tab_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/summary_card.dart';

class KhataBookScreen extends StatefulWidget {
  final bool reload;

  const KhataBookScreen({super.key, this.reload = true});
  @override
  _KhataBookScreenState createState() => _KhataBookScreenState();
}

class _KhataBookScreenState extends State<KhataBookScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _searchController;
  late ScrollController _customerScrollController;
  late ScrollController _supplierScrollController;

  List<dynamic> customers = [];
  List<dynamic> suppliers = [];
  List<dynamic> filteredCustomers = [];
  List<dynamic> filteredSuppliers = [];

  String searchQuery = "";
  bool isLoading = true;
  int customerPage = 1;
  int supplierPage = 1;
  final int pageLimit = 10; // Adjust limit per your needs

  bool isLoadingCustomersMore = false;
  bool isLoadingSuppliersMore = false;

  bool hasMoreCustomers = true;
  bool hasMoreSuppliers = true;
  bool _isFirstTime = true;

  double totalReceive = 0.0;
  double totalDue = 0.0;

  @override
  void initState() {
    super.initState();
    print('🚀 initState called');

    fetchVendorData(reset: true, isCustomer: true);

    _searchController = TextEditingController();
    _customerScrollController = ScrollController()..addListener(_customerScrollListener);
    _supplierScrollController = ScrollController()..addListener(_supplierScrollListener);

    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (_tabController.indexIsChanging) return;

        setState(() {
          print('🔁 Tab changed: Clearing search');
          searchQuery = "";
          _searchController.clear();
          _filterSearchResults("");
        });
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Screen returns to top of navigation stack
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      if (!_isFirstTime) {
        print("🔁 Reloading on screen revisit");
        fetchVendorData(reset: true);
      }
      _isFirstTime = false;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _customerScrollController.dispose();
    _supplierScrollController.dispose();
    super.dispose();
  }

  void _customerScrollListener() {
    if (_customerScrollController.position.pixels >=
        _customerScrollController.position.maxScrollExtent - 100 &&
        !isLoadingCustomersMore &&
        hasMoreCustomers &&
        searchQuery.isEmpty) {
      // Load more customers
      fetchVendorData(reset: false, isCustomer: true);
    }
  }

  void _supplierScrollListener() {
    if (_supplierScrollController.position.pixels >=
        _supplierScrollController.position.maxScrollExtent - 100 &&
        !isLoadingSuppliersMore &&
        hasMoreSuppliers &&
        searchQuery.isEmpty) {
      // Load more suppliers
      fetchVendorData(reset: false, isCustomer: false);
    }
  }

  String timeAgo(String dateTimeString) {
    try {
      final DateTime dateTime = DateTime.parse(dateTimeString);
      final Duration difference = DateTime.now().difference(dateTime);

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} minutes ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return DateFormat('dd MMM yyyy').format(dateTime);
      }
    } catch (e) {
      return "";
    }
  }

  Future<void> fetchVendorData({
    bool reset = true,
    bool? isCustomer,
  }) async {
    print('🔁 fetchVendorData called — reset: $reset | isCustomer: $isCustomer');

    if (reset) {
      setState(() {
        isLoading = true;
        customerPage = 1;
        supplierPage = 1;
        hasMoreCustomers = true;
        hasMoreSuppliers = true;
        customers.clear();
        suppliers.clear();
        filteredCustomers.clear();
        filteredSuppliers.clear();
      });
    } else {
      if (isCustomer == true) {
        customerPage++;
      } else if (isCustomer == false) {
        supplierPage++;
      }
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String vendorId = prefs.getString('vendor_id') ?? '127';

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final url = Uri.parse(
      'https://www.savieshclub.com/restapi/vendor/khatabook.php?vendor_id=$vendorId&customer_page=$customerPage&supplier_page=$supplierPage&limit=$pageLimit&cb=$timestamp',
    );
    print('🌐 API Request URL: $url');

    setState(() {
      if (isCustomer == true) {
        isLoadingCustomersMore = true;
      } else if (isCustomer == false) {
        isLoadingSuppliersMore = true;
      } else {
        isLoading = true;
      }
    });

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
        final data = json.decode(response.body);
        List<dynamic> newCustomers = data['customers'] ?? [];
        List<dynamic> newSuppliers = data['suppliers'] ?? [];

        setState(() {
          if (reset) {
            customers.clear();
            suppliers.clear();
            filteredCustomers.clear();
            filteredSuppliers.clear();

            customers.addAll(newCustomers);
            suppliers.addAll(newSuppliers);
            filteredCustomers.addAll(newCustomers);
            filteredSuppliers.addAll(newSuppliers);

            totalReceive = (data['total_receive'] ?? 0).toDouble();
            totalDue = (data['total_due'] ?? 0).toDouble();
          } else {
            if (isCustomer == true) {
              if (newCustomers.isEmpty) {
                hasMoreCustomers = false;
                customerPage--; // Revert increment
                print('📭 No more customers.');
              } else {
                customers.addAll(newCustomers);
                print('➕ Added ${newCustomers.length} customers | Total: ${customers.length}');
              }

              filteredCustomers = searchQuery.isEmpty
                  ? List.from(customers)
                  : List.from(filteredCustomers);
              _filterSearchResults(searchQuery);
            }

            if (isCustomer == false) {
              if (newSuppliers.isEmpty) {
                hasMoreSuppliers = false;
                supplierPage--; // Revert increment
                print('📭 No more suppliers.');
              } else {
                suppliers.addAll(newSuppliers);
                print('➕ Added ${newSuppliers.length} suppliers | Total: ${suppliers.length}');
              }

              filteredSuppliers = searchQuery.isEmpty
                  ? List.from(suppliers)
                  : List.from(filteredSuppliers);
              _filterSearchResults(searchQuery);
            }
          }

          isLoading = false;
          isLoadingCustomersMore = false;
          isLoadingSuppliersMore = false;
        });
      } else {
        print('❌ API failed. Status Code: ${response.statusCode}');
        setState(() {
          isLoading = false;
          isLoadingCustomersMore = false;
          isLoadingSuppliersMore = false;
        });
      }
    } catch (e) {
      print('❗ Exception occurred: $e');
      setState(() {
        isLoading = false;
        isLoadingCustomersMore = false;
        isLoadingSuppliersMore = false;
      });
    }
  }


  void _filterSearchResults(String query) {
    List<dynamic> dummyList = [];

    if (_tabController.index == 0) {
      dummyList = List.from(customers);
      if (query.isNotEmpty) {
        List<dynamic> dummyListData = [];
        for (var item in dummyList) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final createdAt = (item['created_at'] ?? '').toString();
          final formattedDate = createdAt.isNotEmpty
              ? DateFormat('dd MMM yyyy').format(DateTime.parse(createdAt))
              : '';
          if (name.contains(query.toLowerCase()) ||
              createdAt.contains(query) ||
              formattedDate.toLowerCase().contains(query.toLowerCase())) {
            dummyListData.add(item);
          }
        }
        setState(() {
          filteredCustomers = dummyListData;
          searchQuery = query;
        });
        return;
      } else {
        setState(() {
          filteredCustomers = List.from(customers);
          searchQuery = query;
        });
      }
    } else {
      dummyList = List.from(suppliers);
      if (query.isNotEmpty) {
        List<dynamic> dummyListData = [];
        for (var item in dummyList) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final createdAt = (item['created_at'] ?? '').toString();
          final formattedDate = createdAt.isNotEmpty
              ? DateFormat('dd MMM yyyy').format(DateTime.parse(createdAt))
              : '';
          if (name.contains(query.toLowerCase()) ||
              createdAt.contains(query) ||
              formattedDate.toLowerCase().contains(query.toLowerCase())) {
            dummyListData.add(item);
          }
        }
        setState(() {
          filteredSuppliers = dummyListData;
          searchQuery = query;
        });
        return;
      } else {
        setState(() {
          filteredSuppliers = List.from(suppliers);
          searchQuery = query;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashBoardScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SizedBox(height: 60),
              Text(
                'Khata book',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFFFEEB89),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 30),
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Color(0xFC504E4E),
                  borderRadius: BorderRadius.circular(41),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center, // Centers the content horizontally
                  crossAxisAlignment:
                  CrossAxisAlignment.center, // Centers the content vertically
                  children: [
                    Icon(Icons.search, color: Color(0xFF999999)),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          _filterSearchResults(value);
                        },
                        style: TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: Color(0xFF999999),
                        decoration: InputDecoration(
                          isDense: false,
                          contentPadding: EdgeInsets.zero,
                          border:
                          InputBorder.none, // Removes the default border
                          focusedBorder:
                          InputBorder.none, // Ensures no underline when focused
                          enabledBorder:
                          InputBorder.none, // Ensures no underline when enabled
                          disabledBorder:
                          InputBorder.none, // Ensures no underline when disabled
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 16,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              _filterSearchResults('');
                            },
                            child:
                            Icon(Icons.clear, color: Color(0xFF999999)),
                          )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              CustomTabBar(tabController: _tabController),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    searchQuery.isNotEmpty && filteredCustomers.isEmpty
                        ? Center(
                      child: Text(
                        'No customer found in this list',
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                        ),
                      ),
                    )
                        : filteredCustomers.isNotEmpty
                        ? buildListView(
                      filteredCustomers,
                      controller: _customerScrollController,
                      isLoadingMore: isLoadingCustomersMore,
                      hasMore: hasMoreCustomers,
                    )
                        : EmptyStateWidget(
                      imagePath: 'assets/images/kahtaempty.png',
                      message: 'Add Customer & Collect Payment faster',
                    ),
                    searchQuery.isNotEmpty && filteredSuppliers.isEmpty
                        ? Center(
                      child: Text(
                        'No supplier found in this list',
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                        ),
                      ),
                    )
                        : filteredSuppliers.isNotEmpty
                        ? buildListView(
                      filteredSuppliers,
                      controller: _supplierScrollController,
                      isLoadingMore: isLoadingSuppliersMore,
                      hasMore: hasMoreSuppliers,
                    )
                        : EmptyStateWidget(
                      imagePath: 'assets/images/kahtaempty.png',
                      message: 'Add Suppliers & Manage Your Purchases',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomBar(
          tabController: _tabController,
          totalDue: totalDue,
          totalReceive: totalReceive,
        ),
      ),
    );
  }

  Widget buildListView(
      List<dynamic> data, {
        required ScrollController controller,
        required bool isLoadingMore,
        required bool hasMore,
      }) {
    return ListView.builder(
      controller: controller,
      itemCount: data.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == data.length) {
          // Show loading indicator at bottom when loading more
          if (isLoadingMore) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator()),
            );
          } else {
            return SizedBox.shrink();
          }
        }

        final item = data[index];
        final String name = item['name'] ?? 'Unknown';
        final int userId = item['user_id'] ?? 0;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SingleCusSupScreen(userId: userId.toString()),
              ),
            );
            (Route<dynamic> route) => false;
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.50, -1.64),
                  end: Alignment(0.50, 1.00),
                  colors: [
                    AppColors.charcoal,
                    AppColors.charcoalDark,
                  ],
                ),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    width: 0.5,
                    color: const Color(0x5BD4AD55),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment(0.50, -1.64),
                      end: Alignment(0.50, 1.00),
                      colors: [
                        Colors.white.withAlpha(153),
                        const Color(0x19676767),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: const Color(0xFFFEEB89),
                      fontSize: 19.2,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: const Color(0xFFE6E6E6),
                        fontSize: 15,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      timeAgo(item['created_at'] ?? ''),
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '₹${item['amount'] ?? 'No contact'}',
                      style: TextStyle(
                        color: const Color(0xFFFEEB89),
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                trailing: Container(
                  width: 85,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFB27B2B),
                        Color(0xFFFFEC8A),
                        Color(0xFFB37C2C),
                      ],
                    ),
                  ),
                  child: Text(
                    "REMIND",
                    style: TextStyle(
                      color: const Color(0xFF545454),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),

        );
      },
    );
  }
}


class CustomBottomBar extends StatelessWidget {
  final TabController tabController;
  final double totalDue;
  final double totalReceive;

  CustomBottomBar({
    required this.tabController,
    required this.totalDue,
    required this.totalReceive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.18,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            Color(0x19676767),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        border: const Border(
          top: BorderSide(width: 1, color: Color(0x5B999999)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddContactScreen(
                      isCustomer: tabController.index == 0, // true for customer, false for supplier
                    ),
                  ),
                );
                (Route<dynamic> route) => false;
              },
              child: Container(
                height: 49,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                ),
                child: FittedBox(
                  child: Text(
                    tabController.index == 0 ? 'ADD CUSTOMER' : 'ADD SUPPLIER',
                    style: TextStyle(
                      color: const Color(0xFF545454),
                      fontSize: 16,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SummaryCard(
                totalReceive: totalReceive,
                totalDue: totalDue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
