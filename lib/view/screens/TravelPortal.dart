import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/traval_list.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/backbutton.dart';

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

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTime today = DateTime.now();

    DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(Duration(days: 365)),
      initialDateRange: DateTimeRange(start: today, end: today), // Default to today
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
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.white),
            ),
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
      });
    }
  }

  void _openGuestSelectionDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black, // make dialog transparent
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
                      setDialogState(() => adults = value);
                    }),
                    _buildCounterRow("Children", children, (value) {
                      setDialogState(() => children = value);
                    }),
                    _buildCounterRow("Rooms", rooms, (value) {
                      setDialogState(() => rooms = value);
                    }),
                    SizedBox(height: 30),
                    Divider(color: Colors.white24),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Pet-Friendly", style: TextStyle(fontSize: 16, color: Colors.white)),
                        Switch(
                          value: isPetFriendly,
                          activeColor: primaryColor,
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
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFD4AD55),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            setState(() {
                              _guestController.text = "$adults Adults, $children Children, $rooms Rooms";
                            });
                            Navigator.pop(context);
                          },
                          child: Text("Done", style: TextStyle(color: Color(0xFF999999))),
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
        Text(label, style: TextStyle(fontSize: 16,color: Colors.grey)),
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

  Future<void> _submitForm() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    if (checkInDate == null || checkOutDate == null || address.isEmpty || _guestController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all the required fields")),
      );
      return;
    }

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

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text(
              "Success 🎉",
              style: TextStyle(color: Color(0xFFFEEB89), fontWeight: FontWeight.bold),
            ),
            content: Text(
              "Booking request submitted successfully!",
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                },
                child: Text("OK", style: TextStyle(color: Color(0xFFFEEB89))),
              ),
            ],
          );
        },
      );

      // Navigate only after dialog is closed
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => TravelListScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to submit booking request")),
      );
    }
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
                  const Text(
                    '24/7 Travel & Support',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Center(
                  child: Text(
                    "Saved up to 55% on your next Travel",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF999999),
                      fontSize: 16,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 25),

              /// Frosted Booking Form
              FrostedContainer(
                child: Column(
                  children: [
                    FrostedContainer(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: TextField(
                        controller: _addressController,
                        onChanged: (value) => setState(() => address = value),
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Where To",
                          labelStyle: TextStyle(color: Colors.white),
                          hintText: "Enter your address",
                          hintStyle: TextStyle(color: Colors.white60),
                          border: InputBorder.none,
                          prefixIcon: Icon(Icons.location_on, color: Color(0xFFD4AD55),),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => _selectDateRange(context),
                      child: AbsorbPointer(
                        child: FrostedContainer(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: TextField(
                            controller: _dateController,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: "Select Check-in & Check-out",
                              labelStyle: TextStyle(color: Colors.white),
                              hintText: "Select Check-in & Check-out",
                              hintStyle: TextStyle(color: Colors.white60),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.date_range, color: Color(0xFFD4AD55),),
                            ),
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
                          child: TextField(
                            controller: _guestController,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: "Guests & Rooms",
                              labelStyle: TextStyle(color: Colors.white),
                              hintText: "Select Guests & Rooms",
                              hintStyle: TextStyle(color: Colors.white60),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.people, color: Color(0xFFD4AD55),),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFFB27B2B),
                            Color(0xFFFFEC8A),
                            Color(0xFFB37C2C),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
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

              /// Info Rows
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

/// Frosted Glass Style Container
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
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            Colors.white.withOpacity(0.4),
            const Color(0x19676767),
          ],
        ),
        border: Border.all(
          color: const Color(0x5BD4AD55),
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}
