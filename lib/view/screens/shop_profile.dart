import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/backbutton.dart';
import 'Edit_shop_profile.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_html/flutter_html.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({Key? key}) : super(key: key);

  @override
  State<ShopProfileScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<ShopProfileScreen> {
  double profileCompletion = 0.6;
  int _currentImage = 0;
  bool isExpanded = false;
  Map<String, dynamic> vendorData = {};
  bool isDescriptionExpanded = false;
  List<String> galleryImages = [];
  bool isLoading = false;


  @override
  void initState() {
    super.initState();
    print('🔄 initState called: Starting fetchVendorDetails()');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchVendorDetails();
    });
  }

  Future<void> fetchVendorDetails() async {

    setState(() {
      isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {

      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }
    final String apiUrl =
        'https://www.savieshclub.com/restapi/vendor/vendor.php?vendor_id=$vendorId';
    print('📡 Calling API: $apiUrl');

    final headers = {
      'Content-Type': 'application/json',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };

    try {
      final response = await http.get(Uri.parse(apiUrl),
        headers: headers,

      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ API Response: $data');
        setState(() {
          vendorData = data['vendor'] ?? {};

          // Extract gallery images from response and build full URLs
          final gallery = data['gallery'] as List<dynamic>? ?? [];
          galleryImages = gallery.map<String>((item) {
            // Ensure the URL is complete
            return '${item['image']}';
          }).toList();
        });
      } else {
        print('❌ Failed to load vendor details. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ Error fetching vendor details: $e');
    }
    finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  String getVendorField(String key, [String defaultValue = 'N/A']) {
    final val = vendorData[key];
    if (val == null || val.toString().trim().isEmpty) return defaultValue;
    return val.toString();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89)))
          :
      SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: screenWidth * 0.08),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BackButtonWidget(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => ProfileScreen()),
                              (route) => false,
                        );
                      },
                    ),
                    const Text(
                      'Update Shop Profile',
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Color(0xFFFEEB89)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditShopProfileScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenWidth * 0.1),
              _buildProfileCompletion(),
              SizedBox(height: screenWidth * 0.08),
              _buildImageCarousel(),
              const SizedBox(height: 10),
              _buildDotIndicator(),
              SizedBox(height: screenWidth * 0.07),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                child: Text(
                  getVendorField('businessname', 'Business Name Not Available'),
                  style: const TextStyle(
                    color: Color(0xFFB27B2B),
                    fontSize: 18,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                    height: 1.50,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.watch_later_outlined, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Open now :',
                              style: TextStyle(
                                color: Color(0xFF16A34A),
                                fontSize: 14,
                                fontFamily: 'Oxygen',
                                fontWeight: FontWeight.w700,
                                height: 1.71,
                              ),
                            ),
                            TextSpan(
                              text:
                              '  ${getVendorField('opentime', 'N/A')} to ${getVendorField('closetime', 'N/A')}',
                              style: const TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Oxygen',
                                fontWeight: FontWeight.w700,
                                height: 1.71,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Your renew button logic here
                        print('Renew button pressed');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent, // Transparent background
                        side: const BorderSide(color: Color(0xFFB27B2B), width: 2), // Border color & width
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12), // Rounded corners
                        ),
                        elevation: 0, // Remove shadow to keep it flat
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical:4),
                      ),
                      child: const Text(
                        'Renew',
                        style: TextStyle(
                          color: Color(0xFFB27B2B), // Text color matches border color
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                child: Row(
                  children: [
                    const Icon(Icons.call, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(
                      getVendorField('phone', 'No phone number'),
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 14,
                        fontFamily: 'Oxygen',
                        fontWeight: FontWeight.w700,
                        height: 1.71,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final description = getVendorField('content1', 'No description available.');
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          'Shop Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.20,
                          ),
                        ),

                        SizedBox(height: 5,),

                        Html(
                          data: description,
                          style: {
                            "body": Style(
                              color: const Color(0xFF999999),
                              fontSize: FontSize(14),
                              fontFamily: 'Oxygen',
                              fontWeight: FontWeight.w400,
                              lineHeight: LineHeight(1.5),
                            ),
                          },
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              isDescriptionExpanded = !isDescriptionExpanded;
                            });
                          },
                          child: Text(
                            isDescriptionExpanded ? 'Read less' : 'Read more',
                            style: const TextStyle(
                              color: Color(0xFFB27B2B),
                              fontSize: 14,
                              fontFamily: 'Oxygen',
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border(top: BorderSide(color: Colors.black45, width: 1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Direction Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFB27B2B)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.location_on_outlined, color: Color(0xFFB27B2B), size: 20),
                  SizedBox(width: 6),
                  Text(
                    'Direction',
                    style: TextStyle(
                      color: Color(0xFFB27B2B),
                      fontSize: 14.71,
                      fontFamily: 'Oxygen',
                      fontWeight: FontWeight.w400,
                      height: 1.71,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 30),
            GestureDetector(
              onTap: () {
                Share.share(
                  'Check out Prakash Watch Co!\nOpen: 9am to 10pm\nCall: +9162623589231\nAddress: [Add your shop address or Google Maps link here]',
                  subject: 'Prakash Watch Co Shop Info',
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFB27B2B)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.share_outlined, color: Color(0xFFB27B2B), size: 20),
                    SizedBox(width: 6),
                    Text(
                      'Share',
                      style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 14.71,
                        fontFamily: 'Oxygen',
                        fontWeight: FontWeight.w400,
                        height: 1.71,
                      ),
                    ),
                    SizedBox(width: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCompletion() {
    final horizontalPadding = MediaQuery.of(context).size.width * 0.05; // 5% of screen width as padding

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Completion (${(profileCompletion * 100).toInt()}%)',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            decoration: ShapeDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      width: constraints.maxWidth,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    Container(
                      width: constraints.maxWidth * profileCompletion,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment(0.00, 0.50),
                          end: Alignment(1.00, 0.50),
                          colors: [
                            Color(0xFFB27B2B),
                            Color(0xFFFFEC8A),
                            Color(0xFFB37C2C),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildImageCarousel() {
    if (galleryImages.isEmpty) {
      // Fallback if no images fetched from API
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: Colors.transparent, // You can change this to a specific background if needed
          border: Border.all(
            color: Color(0xFFB27B2B), // Border color
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(16), // Border radius
        ),
        child: const Center(
          child: Text(
            'No images Uploaded Yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

    }

    return CarouselSlider(
      items: galleryImages.map((url) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Center(child: Icon(Icons.broken_image, size: 50)),
            );
          },
        ),
      )).toList(),
      options: CarouselOptions(
        autoPlay: true,
        height: 220,
        enlargeCenterPage: true,
        viewportFraction: 0.9,
        onPageChanged: (index, reason) {
          setState(() {
            _currentImage = index;
          });
        },
      ),
    );
  }

  Widget _buildDotIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: galleryImages.asMap().entries.map((entry) {
        return Container(
          width: 8.0,
          height: 8.0,
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentImage == entry.key ? const Color(0xFFB27B2B) : Colors.grey,
          ),
        );
      }).toList(),
    );
  }
}
