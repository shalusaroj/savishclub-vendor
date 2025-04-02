import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:savishclub_vendor/view/screens/TravalChat_screen.dart';
import 'package:savishclub_vendor/view/screens/TravelPortal.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TravelListScreen extends StatefulWidget {
  @override
  _BookingFormState createState() => _BookingFormState();
}

class _BookingFormState extends State<TravelListScreen> {
  DateTime? checkInDate;
  DateTime? checkOutDate;
  int adults = 1;
  int children = 0;
  int rooms = 1;
  bool isPetFriendly = false;
  String address = "";
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    _fetchTravalBookings();
  }



  Future<void> _fetchTravalBookings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      print("Vendor ID not found!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }
    final url = Uri.parse("https://www.savieshclub.com/restapi/vendor/travel-support.php?action=get_queries&vendor_id=$vendorId");
    final response = await http.get(url);

    print("Response Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final decodedResponse = json.decode(response.body);
      setState(() {
        bookings = List<Map<String, dynamic>>.from(decodedResponse['queries'] ?? []);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch booking data")),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Color(0xFFF7871B),
          leading:  IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text("Travel Assistance & Support List",style: TextStyle(fontSize: 18,color: Colors.white),)),      body: Column(
        children: [
          Expanded(
            child: bookings.isEmpty
                ? Center(child: CircularProgressIndicator())
                :  ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return   InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TravalchatScreen(supportId: booking["id"]),
                      ),
                    );
                  },
                  child: Card(
                    margin: EdgeInsets.all(8),
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      title: Text("Destination: ${booking['destination']}",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 6),
                          Text("Check-in: ${booking['checkin_date']} - Check-out: ${booking['checkout_date']}",
                              style: TextStyle(fontSize: 16)),
                          Text("Guests: ${booking['guests']}, Rooms: ${booking['rooms']}",
                              style: TextStyle(fontSize: 16)),
                          Text("Description: ${booking['description']}",
                              style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
                        ],
                      ),
                      trailing: Chip(
                        label: Text(booking["status"] ?? "Unknown"),
                        backgroundColor:
                        booking["status"] == "Pending" ? Colors.orange : Colors.green,
                        labelStyle: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              spreadRadius: 1,
              offset: Offset(0, -2),
            )
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TravelPortalScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
          ),
          child: Text(
            "Create Query",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),


    );
  }
}
