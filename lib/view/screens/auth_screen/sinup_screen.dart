import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../widgets/header_container.dart';
import '../../../widgets/sinupscreen_card.dart'; // Make sure this accepts states

class SinupScreen extends StatefulWidget {
  const SinupScreen({super.key});

  @override
  State<SinupScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SinupScreen> {
  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> cities = [];
  List<Map<String, dynamic>> companyTypes = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _subcategories = [];

  bool isLoading = false;
  bool isCityLoading = false;

  String? selectedCity;

  @override
  void initState() {
    super.initState();
    fetchStates();
    fetchCategoryData();
  }

  Future<void> fetchStates() async {
    const String url = 'https://www.savieshclub.com/restapi/vendor/getStates.php';

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Response: $data");

        if (data['states'] is List) {
          setState(() {
            states = (data['states'] as List)
                .map((item) => Map<String, dynamic>.from(item))
                .toList();
          });
        } else {
          print("Error: 'states' key missing or not a list");
        }

        if (data['companyTypes'] is List) {
          setState(() {
            companyTypes = (data['companyTypes'] as List)
                .map((item) => Map<String, dynamic>.from(item))
                .toList();
          });
          print("✅ Loaded Company Types: $companyTypes");
        }
      } else {
        print("Failed to load. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> fetchCities(int stateId) async {
    String url = 'https://www.savieshclub.com/restapi/vendor/getCities.php?state_id=$stateId';

    print("🌐 Fetching cities for state ID: $stateId");
    print("🔗 URL: $url");

    setState(() {
      isCityLoading = true;
    });

    try {
      final response = await http.get(Uri.parse(url));
      print("📥 Response Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("📦 Response Bodycity: $data");

        final List<Map<String, dynamic>> cityList = (data['data'] as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        print("✅ Cities loaded: ${cityList.length}");
        return cityList;
      } else {
        print("❌ Failed to load cities. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("🛑 Error while fetching cities: $e");
    } finally {
      setState(() {
        isCityLoading = false;
      });
      print("🔄 City loading state set to false");
    }

    return []; // Return empty list on failure
  }

  Future<void> fetchCategoryData() async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/home/category.php');
    print("Fetching category data from: $url");

    try {
      final response = await http.get(url);
      print("Response received with status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Response Data: $data");

        if (data['status'] == 'success' && data['data'] != null) {
          setState(() {
            _categories = List<Map<String, dynamic>>.from(data['data']);
          });
          print("Categories Loaded Successfully: $_categories");
        } else {
          print("Error: API response did not return 'success' or data is null.");
        }
      } else {
        print("Error: Server returned status code ${response.statusCode} with body: ${response.body}");
      }
    } catch (e) {
      print("Exception occurred while fetching category data: $e");
    }
  }

  Future<void> fetchSubcategoryData(String categoryId) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/home/subcategory.php?category_id=$categoryId');
    print("Fetching subcategory data from: $url");

    try {
      final response = await http.get(url);
      print("Response received with status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Raw Subcategory Response Data: $data");

        if (data['status'] == 'success' && data['data'] != null) {
          // Extract the 'subcategories' list from 'data'
          setState(() {
            _subcategories = List<Map<String, dynamic>>.from(data['data']['subcategories']);
          });
          print("Subcategories Loaded Successfully: $_subcategories");
        } else {
          print("Error: Subcategory API response did not return 'success' or data is null.");
        }
      } else {
        print("Error: Server returned status code ${response.statusCode} with body: ${response.body}");
      }
    } catch (e) {
      print("Exception occurred while fetching subcategory data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true, // allow scrolling with keyboard
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/Login.png',
              fit: BoxFit.cover,
            ),
          ),
          // Main content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 50,),
                          Center(
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 120,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              LoginHeaderContainer(title: 'Sign Up'),
                              SignupScreenCard(
                                states: states,
                                fetchCities: fetchCities,
                                categories: _categories,
                                subcategories: _subcategories,
                                fetchSubcategoryData: fetchSubcategoryData,
                                companyTypes: companyTypes,
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
