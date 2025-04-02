import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/traval_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  String address = ""; // Address field

  final Color primaryColor = Color(0xFFF7871B); // Orange Theme

  Future<void> _selectDateRange(BuildContext context) async {
    DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
      initialDateRange: checkInDate != null && checkOutDate != null
          ? DateTimeRange(start: checkInDate!, end: checkOutDate!)
          : null,
    );

    if (pickedRange != null) {
      setState(() {
        checkInDate = pickedRange.start;
        checkOutDate = pickedRange.end;
        // 🟢 Automatically update TextField value
        _dateController.text =
        "${DateFormat('yyyy-MM-dd').format(checkInDate!)} to ${DateFormat('yyyy-MM-dd').format(checkOutDate!)}";
      });
    }
  }
  void _openGuestSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          insetPadding: EdgeInsets.all(15),
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.7,
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Text("Guests & Rooms", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                    SizedBox(height: 35,),

                    Row(
                      children: [
                        Icon(Icons.nature_people_outlined, size: 40, color: Colors.grey,),
                        SizedBox(width: 30,),
                        Icon(Icons.people, size: 40, color: Colors.grey,),
                      ],
                    ),
                    SizedBox(width: 10,),

                    _buildCounterRow("Adults", adults, (value) {
                      setDialogState(() => adults = value);
                    }),
                    _buildCounterRow("Children", children, (value) {
                      setDialogState(() => children = value);
                    }),
                    _buildCounterRow("Rooms", rooms, (value) {
                      setDialogState(() => rooms = value);
                    }),

                    SizedBox(height: 30,),

                    Divider(),

                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Pet-Friendly", style: TextStyle(fontSize: 16)),
                        Switch(
                          value: isPetFriendly,
                          activeColor: primaryColor,
                          onChanged: (value) {
                            setDialogState(() => isPetFriendly = value);
                          },
                        ),
                      ],
                    ),
                    Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("Cancel", style: TextStyle(color: primaryColor)),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                          onPressed: () {
                            // 🟢 **Update the TextField with selected values**
                            setState(() {
                              _guestController.text = "$adults Adults, $children Children, $rooms Rooms";
                            });
                            Navigator.pop(context);
                          },
                          child: Text("Done", style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCounterRow(String label, int value, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16)),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.remove_circle_outline, color: primaryColor),
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
            ),
            Container(
              width: 40,  // Fixed width for alignment
              height: 40, // Square shape
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 1), // Border
                borderRadius: BorderRadius.circular(8), // Rounded corners
                color: Colors.white, // Background color
              ),
              child: Text(
                value.toString(),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
              ),
            ),
            IconButton(
              icon: Icon(Icons.add_circle_outline, color: primaryColor),
              onPressed: () => onChanged(value + 1),
            ),
          ],
        ),
      ],
    );
  }


  @override
  void dispose() {
    _addressController.dispose(); // Memory leak avoid karne ke liye
    super.dispose();
  }

  Future<void> _submitForm() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      print("Vendor ID not found!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    if (checkInDate == null || checkOutDate == null || address.isEmpty) {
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
      "description": "Need a hotel near ${address}",
    };

    print("Request Body: \${jsonEncode(requestBody)}");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(requestBody),
    );

    print("Response Status Code: \${response.statusCode}");
    print("Response Body: \${response.body}");

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Booking request submitted successfully!")),
      );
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

      appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text("24/7 Travel Assistance & Support",
        style: TextStyle(fontWeight: FontWeight.w600,fontSize: 18,color: Colors.white),), backgroundColor: primaryColor),
      body: SingleChildScrollView(
        child: Padding(
          padding:  EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Center(
                  child: Text(
                    "Saved up to 55% on your next Travel",
                    textAlign: TextAlign.center, // Centers text when it wraps
                    style: TextStyle(
                      fontSize: 21,
                      color: Colors.black45,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),


              SizedBox(height: 25),

              Container(
                padding: EdgeInsets.all(16), // Padding inside the container
                decoration: BoxDecoration(
                  color: Colors.white, // Background color
                  borderRadius: BorderRadius.circular(12), // Rounded corners
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3), // Shadow color with opacity
                      blurRadius: 10, // Blur effect
                      spreadRadius: 2, // Spread of shadow
                      offset: Offset(0, 4), // Shadow position
                    ),
                  ],
                ),
                child: Column(
                  children: [

                    // **Address Field**
                    TextField(
                      controller: _addressController, // 🔹 Now using a controller
                      onChanged: (value) {
                        setState(() {
                          address = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: "Where To",
                        hintText: "Enter your address",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: Icon(Icons.location_on, color: primaryColor),
                      ),
                    ),
                    SizedBox(height: 16),


                    GestureDetector(
                      onTap: () => _selectDateRange(context),
                      child: AbsorbPointer(
                        child: TextField(
                          controller: _dateController, // 🔹 Bind controller to update dynamically
                          decoration: InputDecoration(
                            labelText: "Select Check-in & Check-out",
                            hintText: "Select Check-in & Check-out",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            prefixIcon: Icon(Icons.date_range, color: primaryColor),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Guests Field (Opens Pop-up)
                    GestureDetector(
                      onTap: _openGuestSelectionDialog,
                      child: AbsorbPointer(
                        child: TextField(
                          controller: _guestController,  // 🔹 Now it updates dynamically
                          decoration: InputDecoration(
                            labelText: "Guests & Rooms",
                            hintText: "Select Guests & Rooms",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            prefixIcon: Icon(Icons.people, color: primaryColor),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          textStyle: TextStyle(fontSize: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text("Submit", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 25), // Space between the form and the images

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Ensures equal spacing
                children: [
                  Image.asset('assets/images/hotels.png', width: 80, height: 20, fit: BoxFit.fill),
                  Image.asset('assets/images/agoda.png', width: 60, height: 35, fit: BoxFit.fill),
                  Image.asset('assets/images/booking.png', width: 80, height: 20, fit: BoxFit.fill),
                ],
              ),

              Row(
                children: [
                  Center(
                    child: Image.asset('assets/images/Search.png', width: 75, height: 140, fit: BoxFit.fill),

                  ),
                  SizedBox(width: 12,),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Best Deals",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      Text(
                        "Exclusive Discounts",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),

                  // Space between text and column

                ],
              ),


              Row(
                children: [
                  Center(
                    child: Image.asset('assets/images/Compare.png', width: 75, height: 140, fit: BoxFit.fill),

                  ),
                  SizedBox(width: 12,),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Compare confidently",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      Text(
                        "Compare hotel prices from over\n100 sites at once.",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),

                  // Space between text and column

                ],
              ),


              Row(
                children: [
                  Center(
                    child: Image.asset('assets/images/Save.png', width: 75, height: 140, fit: BoxFit.fill),

                  ),
                  SizedBox(width: 12,),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Save big",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      Text(
                        "Discover a great deal to book on\nour partner sites.",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),

                  // Space between text and column

                ],
              ),


              SizedBox(height: 16),




            ],
          ),
        ),
      ),
    );
  }
}
