import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/LegalSupportForm.dart';
import 'package:savishclub_vendor/view/screens/legalChat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LegalSupportListScreen extends StatefulWidget {
  @override
  _LegalSupportQueriesScreenState createState() => _LegalSupportQueriesScreenState();
}

class _LegalSupportQueriesScreenState extends State<LegalSupportListScreen> {
  List<dynamic> queries = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchLegalQueries();
  }

  Future<void> fetchLegalQueries() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      return;
    }

    final String url = "https://www.savieshclub.com/restapi/vendor/legal-support.php?action=get_queries&vendor_id=$vendorId";

    try {
      final response = await http.get(Uri.parse(url));

      // 📌 Print the response body for debugging
      print("📥 API Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["status"] == "success") {
          setState(() {
            queries = data["queries"];
            isLoading = false;
          });
        } else {
          throw Exception("Failed to fetch queries");
        }
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
      print("❌ API Error: $e"); // Log error details
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading:  IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text("Legal Support List",style: TextStyle(fontSize: 18,color: Colors.white),),
        backgroundColor: Colors.orange,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text("Error: $error", style: TextStyle(color: Colors.red)))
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
                    builder: (context) => LegalChatScreen(supportId: query["id"]),
                  ),
                );
              },
              child: Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    query["legal_issue"] ?? "No Title",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Support Type: ${query["support_type"] ?? "N/A"}"),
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
              MaterialPageRoute(builder: (context) => LegalSupportForm()),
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
