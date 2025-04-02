import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/Finacial_Chat_screen.dart';
import 'package:savishclub_vendor/view/screens/FinancialSupport.dart';
import 'package:shared_preferences/shared_preferences.dart';




class FinancialSupportScreenList extends StatefulWidget {
  @override
  _FinancialSupportScreenState createState() => _FinancialSupportScreenState();
}

class _FinancialSupportScreenState extends State<FinancialSupportScreenList> {
  List<dynamic> queries = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchQueries();
  }

  Future<void> fetchQueries() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      setState(() {
        isLoading = false;
      });
      return;
    }

    String url = "https://www.savieshclub.com/restapi/vendor/financial-support.php?action=get_queries&vendor_id=$vendorId";
    try {
      final response = await http.get(Uri.parse(url));
      print("Response Body: ${response.body}"); // Logging response body
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "success") {
          setState(() {
            queries = data["queries"];
            isLoading = false;
          });
        } else {
          throw Exception("Failed to fetch queries");
        }
      } else {
        throw Exception("Error: \${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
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
          title: Text("Financial Support List",style: TextStyle(fontSize: 18,color: Colors.white),)),
          body: isLoading
          ? Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text("Error: $error"))
          : queries.isEmpty
          ? Center(child: Text("No queries found."))
          : ListView.builder(
              itemCount: queries.length,
              itemBuilder: (context, index) {
                final query = queries[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FinacialChatScreen(supportId: query["id"]),
                      ),
                    );
                  },
                  child: Card(
                    margin: EdgeInsets.all(8),
                    child: ListTile(
                      title: Text(
                        query["support_type"] ?? "No Title",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Description: ${query["description"] ?? "No Description"}"),
                          Text("Created At: ${query["created_at"] ?? "N/A"}",
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                      trailing: Chip(
                        label: Text(query["status"] ?? "Unknown"),
                        backgroundColor: query["status"] == "Pending" ? Colors.orange : Colors.green,
                        labelStyle: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                );
              }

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
              MaterialPageRoute(builder: (context) => FinancialsupportForm()),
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
