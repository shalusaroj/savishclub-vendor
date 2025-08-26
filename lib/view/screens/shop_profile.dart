import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import 'Edit_shop_profile.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_html/flutter_html.dart';

import 'dashbord.dart';
import 'helper/hasInternetConnection.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({Key? key}) : super(key: key);

  @override
  State<ShopProfileScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<ShopProfileScreen> {
  double profileCompletion = 0.0;
  int _currentImage = 0;
  bool isExpanded = false;
  Map<String, dynamic> vendorData = {};
  bool isDescriptionExpanded = false;
  List<String> galleryImages = [];
  bool isLoading = false;
  bool _isSharing = false; // Add this in your StatefulWidget



  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchVendorDetails();
    });
  }

  Future<void> fetchVendorDetails() async {

    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                fetchVendorDetails();             // Retry fetching data
              },
            ),
          ),
        );
      }
      return;
    }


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
      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ API Response: $data');

        final vendor = data['vendor'] ?? {};
        final gallery = data['gallery'] ?? [];

        galleryImages = gallery
            .where((item) => item['image'] != null)
            .map<String>((item) => item['image'].toString())
            .toList();

        int totalFields = 31;
        int filledFields = 0;

        void count(dynamic value) {
          if (value != null && value.toString().trim().isNotEmpty) filledFields++;
        }

        count(vendor['name']);
        count(vendor['address']);
        count(vendor['city']);
        count(vendor['pincode']);
        count(vendor['country']);
        count(vendor['phone']);
        count(vendor['state']);
        count(vendor['email']);
        count(vendor['businessname']);
        count(vendor['businessphone']);
        count(vendor['tagline']);
        count(vendor['personalinfo']);
        count(vendor['map']);
        count(vendor['opentime']);
        count(vendor['closetime']);
        count(vendor['holiday']);
        count(vendor['services']);
        count(vendor['facilities']);
        count(vendor['gst']);
        count(vendor['discount']);
        count(vendor['content1']);
        count(vendor['content2']);
        count(vendor['category']);
        count(vendor['subcategory']);
        if (vendor['providesDelivery']?.toString() == "1") filledFields++;
        count(vendor['deliveryCharge']);
        count(vendor['minimumPurchaseValue']);
        count(vendor['image']);
        count(vendor['logo']);
        count(vendor['facebook']);
        count(vendor['instagram']);
        count(vendor['linkedin']);
        count(vendor['pinterest']);

        double completion = (filledFields / totalFields).clamp(0.0, 1.0);

        setState(() {
          vendorData = vendor;
          profileCompletion = completion;
        });
      } else {
        print('❌ Failed to load vendor details. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ Error fetching vendor details: $e');
    } finally {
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

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashBoardScreen(initialIndex: 4),
          ),
        );
        return false; // Prevent default back behavior
      },
      child: Scaffold(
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
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => DashBoardScreen(initialIndex: 4),),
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
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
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
                SizedBox(height: 4,),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.watch_later_outlined, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final openTime = getVendorField('opentime', '');
                            final closeTime = getVendorField('closetime', '');

                            if (openTime.isEmpty || closeTime.isEmpty) {
                              return const Text(
                                'Please update your shop open/close time.',
                                style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 14,
                                  fontFamily: 'Oxygen',
                                  fontWeight: FontWeight.w600,
                                  height: 1.71,
                                ),
                              );
                            }

                            return RichText(
                              text: TextSpan(
                                children: [
                                  const TextSpan(
                                    text: 'Open Time & Close Time :',
                                    style: TextStyle(
                                      color: Color(0xFF16A34A),
                                      fontSize: 14,
                                      fontFamily: 'Oxygen',
                                      fontWeight: FontWeight.w700,
                                      height: 1.71,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '  $openTime to $closeTime',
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
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 4,),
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

                      final defaultStyle = TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 14,
                        fontFamily: 'Oxygen',
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      );

                      // This is a rough estimation of 2 lines height based on font size & height.
                      final maxLinesToShow = 2;
                      final textPainter = TextPainter(
                        text: TextSpan(text: description, style: defaultStyle),
                        textDirection: TextDirection.ltr,
                        maxLines: maxLinesToShow,
                      )..layout(maxWidth: constraints.maxWidth);

                      final isOverflowing = textPainter.didExceedMaxLines;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (description.isNotEmpty) ...[
                          Text(
                            'Shop Details',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.20,
                            ),
                          ),
                          const SizedBox(height: 5),

                          // Description Text with Read More on same line
                          isDescriptionExpanded || !isOverflowing
                              ? Html(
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
                          )
                              : Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  description,
                                  maxLines: maxLinesToShow,
                                  overflow: TextOverflow.ellipsis,
                                  style: defaultStyle,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    isDescriptionExpanded = true;
                                  });
                                },
                                child: Text(
                                  'Read more',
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
                          ),

                          if (isDescriptionExpanded && isOverflowing)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isDescriptionExpanded = false;
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Read less',
                                  style: const TextStyle(
                                    color: Color(0xFFB27B2B),
                                    fontSize: 14,
                                    fontFamily: 'Oxygen',
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],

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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Direction Button
          GestureDetector(
            onTap: () async {
              final latitude = double.tryParse(vendorData['latitude'].toString()) ?? 0.0;
              final longitude = double.tryParse(vendorData['longitude'].toString()) ?? 0.0;

              if (latitude == 0.0 || longitude == 0.0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Invalid location data")),
                );
                return;
              }

              final Uri mapUrl = Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude");

              if (await canLaunchUrl(mapUrl)) {
                await launchUrl(mapUrl, mode: LaunchMode.externalApplication);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Could not launch Maps")),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.yellowHead),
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
          ),
          const SizedBox(width: 30),

          // Share Button
          GestureDetector(
            onTap: _isSharing
                ? null
                : () async {
              setState(() => _isSharing = true);

              try {
                final businessName = getVendorField('businessname');
                final openTime = getVendorField('opentime');
                final closeTime = getVendorField('closetime');
                final phone = getVendorField('phone');
                final address = getVendorField('address');
                final city = getVendorField('city');
                final pincode = getVendorField('pincode');
                final mapLink = vendorData['latitude'] != null && vendorData['longitude'] != null
                    ? 'https://www.google.com/maps/search/?api=1&query=${vendorData['latitude']},${vendorData['longitude']}'
                    : '';
                final shareMessage = '''
                 Check out $businessName!
                 Open: $openTime to $closeTime
                     Call: $phone
                   Address: $address, $city, $pincode
                    Map: $mapLink
                       ''';

                await Share.share(shareMessage.trim(), subject: '$businessName Info');
              } catch (e) {
                debugPrint("Share error: $e");
              } finally {
                setState(() => _isSharing = false);
              }
            },

            child: Opacity(
              opacity: _isSharing ? 0.5 : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.yellowHead),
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
          ),
        ],
      ),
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
      return Container(
        width: double.infinity,
        height: 220,
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(
            color: AppColors.yellowHead,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/pickimg.png"),
            const SizedBox(height: 2),
            const Text(
              'No images Uploaded Yet',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return CarouselSlider(
      items: galleryImages.map((url) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: Colors.black,
          child: SizedBox(
            height: 220,
            width: double.infinity,
            child: Image.network(
              url,
              fit: BoxFit.contain, // Ensures image scales without crop or rotation
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Center(child: Icon(Icons.broken_image, size: 50)),
                );
              },
            ),
          ),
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
