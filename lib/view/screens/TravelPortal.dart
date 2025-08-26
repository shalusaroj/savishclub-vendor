import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_draggable_gridview/constants/colors.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import 'helper/hasInternetConnection.dart';
import 'traval_list.dart';

class TravelPortalScreen extends StatefulWidget {
  @override
  _TravelPortalScreenState createState() => _TravelPortalScreenState();
}

class _TravelPortalScreenState extends State<TravelPortalScreen> {
  TextEditingController _dateController = TextEditingController();
  TextEditingController _guestController = TextEditingController();
  TextEditingController _addressController = TextEditingController();

  DateTime? checkInDate;
  DateTime? checkOutDate;
  int adults = 1;
  int children = 0;
  int rooms = 1;
  bool isPetFriendly = false;
  String address = "";

  final Color primaryColor = Color(0xFFF7871B);

  bool _addressError = false;
  bool _dateError = false;
  bool _guestError = false;

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTime today = DateTime.now();

    DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(Duration(days: 365)),
      initialDateRange: DateTimeRange(start: today, end: today),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Color(0xFFF7871B),
              onPrimary: Colors.black,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: Colors.grey[850],
            textTheme: const TextTheme(bodyMedium: TextStyle(color: Colors.white)),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      setState(() {
        checkInDate = pickedRange.start;
        checkOutDate = pickedRange.end;
        _dateController.text =
        "${DateFormat('yyyy-MM-dd').format(checkInDate!)} to ${DateFormat('yyyy-MM-dd').format(checkOutDate!)}";
        _dateError = false;
      });
    }
  }

  void _openGuestSelectionDialog() {
    String? guestErrorMessage;
    bool isSaving = false; // for visual feedback on Done

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.all(15),
          child: FrostedContainer(
            padding: EdgeInsets.all(20),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Guests & Rooms",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 30),
                    _buildCounterRow("Adults", adults, (value) {
                      setDialogState(() {
                        adults = value;
                        guestErrorMessage = null;
                      });
                    }),
                    _buildCounterRow("Children", children, (value) {
                      setDialogState(() {
                        children = value;
                        guestErrorMessage = null;
                      });
                    }),
                    _buildCounterRow("Rooms", rooms, (value) {
                      setDialogState(() {
                        rooms = value;
                        guestErrorMessage = null;
                      });
                    }),
                    if (guestErrorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          "⚠ $guestErrorMessage",
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    SizedBox(height: 30),
                    Divider(color: Colors.white24),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Pet-Friendly", style: TextStyle(fontSize: 16, color: Colors.white)),
                        Switch(
                          value: isPetFriendly,
                          activeColor: Color(0xFFFFEC8A),
                          onChanged: (value) {
                            setDialogState(() => isPetFriendly = value);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("Cancel", style: TextStyle(color: Color(0xFFD4AD55))),
                        ),
                        Container(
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(27),
                            ),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(27),
                              ),
                            ),
                            onPressed: isSaving
                                ? null
                                : () async {
                              if (rooms == 0) {
                                setDialogState(() => guestErrorMessage = "Please select at least one guest and one room");
                                return;
                              }

                              if ((adults + children) == 0) {
                                setDialogState(() => guestErrorMessage = "Please select at least one guest");
                                return;
                              }

                              if (children > 0 && adults == 0) {
                                setDialogState(() => guestErrorMessage = "Please select at least one adult with children");
                                return;
                              }

                              setDialogState(() => isSaving = true);

                              await Future.delayed(Duration(seconds: 1)); // simulate processing

                              setState(() {
                                _guestController.text = "$adults Adults, $children Children, $rooms Rooms";
                                _guestError = false;
                              });
                              Navigator.pop(context);
                              },
                            child: isSaving
                                ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFFEEB89),
                              ),
                            )
                                : Text(
                              "Done",
                              style: TextStyle(
                                color: Color(0xFF545454),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCounterRow(String label, int value, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.grey)),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.remove_circle_outline, color: Color(0xFFD4AD55)),
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
            ),
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Text(
                value.toString(),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AD55)),
              ),
            ),
            IconButton(
              icon: Icon(Icons.add_circle_outline, color: Color(0xFFD4AD55)),
              onPressed: () => onChanged(value + 1),
            ),
          ],
        ),
      ],
    );
  }


  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submitForm({bool showErrorScreen = true}) async {
    if (!await hasInternetConnection()) {
      if (context.mounted && showErrorScreen) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close error screen
                _submitForm();           // Retry
              },
            ),
          ),
        );
      }
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    setState(() {
      _addressError = address.isEmpty;
      _dateError = checkInDate == null || checkOutDate == null;
      _guestError = _guestController.text.isEmpty;
    });

    if (_addressError || _dateError || _guestError) return;

    final url = Uri.parse("https://www.savieshclub.com/restapi/vendor/travel-support.php");
    final requestBody = {
      "action": "create_query",
      "vendor_id": vendorId,
      "checkin_date": DateFormat('yyyy-MM-dd').format(checkInDate!),
      "checkout_date": DateFormat('yyyy-MM-dd').format(checkOutDate!),
      "guests": adults + children,
      "adults": adults,
      "children": children,
      "rooms": rooms,
      "pet_friendly": isPetFriendly ? 1 : 0,
      "destination": address,
      "description": "Need a hotel near $address",
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        _showDialog(
          context,
          title: 'Success',
          content: 'Booking request submitted successfully!',
          onOkay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => TravelListScreen()),
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit booking request")),
        );
      }
    } catch (e) {
      print("❌ Error during submission: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred. Please try again.")),
      );
    }
  }



  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent tap outside to dismiss
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 265,
              padding: const EdgeInsets.all(20),
              decoration: ShapeDecoration(
                color: const Color(0xFF101010),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 0.5, color: Color(0xFFFEEB89)),
                  borderRadius: BorderRadius.circular(22),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Color(0xFFFEEB89),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onOkay != null) onOkay();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: const Color(0xFFFEEB89),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Row(
                children: [
                  BackButtonWidget(),
                  const SizedBox(width: 30),
                  const Text('24/7 Travel & Support', style: TextStyle(color: Color(0xFFFEEB89), fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 30),
              Center(
                child: Text(
                  "Saved up to 55% on your next Travel",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: const Color(0xFF999999), fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              SizedBox(height: 25),

              FrostedContainer(
                child: Column(
                  children: [
                    FrostedContainer(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _addressController,
                            onChanged: (value) => setState(() => address = value),
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              label: RichText(
                                text: TextSpan(
                                  text: 'Where To ',
                                  style: TextStyle(color: Colors.white),
                                  children: [
                                    TextSpan(
                                      text: '*',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                              hintText: "Enter your address",
                              hintStyle: TextStyle(color: Colors.white60),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.location_on, color: Color(0xFFD4AD55)),
                            ),
                          ),
                          if (_addressError)
                            Text("This field is required", style: TextStyle(color: Colors.red, fontSize: 12)),
                        ],
                      ),
                    ),

                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => _selectDateRange(context),
                      child: AbsorbPointer(
                        child: FrostedContainer(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _dateController,
                                style: TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  label: RichText(
                                    text: TextSpan(
                                      text: 'Select Check-in & Check-out ',
                                      style: TextStyle(color: Colors.white),
                                      children: [
                                        TextSpan(
                                          text: '*',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ],
                                    ),
                                  ),
                                  hintText: "Select Check-in & Check-out",
                                  hintStyle: TextStyle(color: Colors.white60),
                                  border: InputBorder.none,
                                  prefixIcon: Icon(Icons.date_range, color: Color(0xFFD4AD55)),
                                ),
                              ),
                              if (_dateError)
                                Text("This field is required", style: TextStyle(color: Colors.red, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: _openGuestSelectionDialog,
                      child: AbsorbPointer(
                        child: FrostedContainer(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _guestController,
                                style: TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  label: RichText(
                                    text: TextSpan(
                                      text: 'Guests & Rooms ',
                                      style: TextStyle(color: Colors.white),
                                      children: [
                                        TextSpan(
                                          text: '*',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ],
                                    ),
                                  ),
                                  hintText: "Select Guests & Rooms",
                                  hintStyle: TextStyle(color: Colors.white60),
                                  border: InputBorder.none,
                                  prefixIcon: Icon(Icons.people, color: Color(0xFFD4AD55)),
                                ),
                              ),
                              if (_guestError)
                                Text("This field is required", style: TextStyle(color: Colors.red, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          FocusScope.of(context).unfocus(); // Dismiss keyboard
                          _submitForm(); // Will internally handle internet check and retry
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text(
                          "Submit",
                          style: TextStyle(
                            color: Color(0xFF545454),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/images/hotels.png', width: 80, height: 20, fit: BoxFit.fill),
                  Image.asset('assets/images/agoda.png', width: 60, height: 35, fit: BoxFit.fill),
                  Image.asset('assets/images/booking.png', width: 80, height: 20, fit: BoxFit.fill),
                ],
              ),
              _infoRow('assets/images/Search.png', 'Best Deals', 'Exclusive Discounts'),
              _infoRow('assets/images/Compare.png', 'Compare confidently', 'Compare hotel prices from over\n100 sites at once.'),
              _infoRow('assets/images/Save.png', 'Save big', 'Discover a great deal to book on\nour partner sites.'),
              SizedBox(height: 16),
            ],








          ),
        ),
      ),
    );
  }
  Widget _infoRow(String imagePath, String title, String subtitle) {
    return Row(
      children: [
        Image.asset(imagePath, width: 75, height: 140, fit: BoxFit.fill),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}


class FrostedContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const FrostedContainer({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.4), const Color(0x19676767)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: const Color(0x5BD4AD55), width: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}
