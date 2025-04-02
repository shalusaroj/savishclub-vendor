import 'dart:convert';
import 'dart:io'; // For File class
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/dashbord.dart';


class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({Key? key}) : super(key: key);

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: 26,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          "My Orders",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.shopping_cart,
              size: 25,
              color: Colors.black,
            ),
            onPressed: () {
              // Add your cart button action here
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search your order here',
                hintStyle: TextStyle(color: Colors.black54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                prefixIcon: Icon(Icons.search, color: Colors.black54),
              ),
              style: TextStyle(color: Colors.black),
              onChanged: (query) {
                // Implement search functionality here
              },
            ),
          ),
          SizedBox(height: 225,),
          Container(
              height: 160,
              width: 180,
              child: Image.asset("assets/images/ordernot.png",fit: BoxFit.fill,)),
          Text("You have no orders",style: TextStyle(fontSize: 12,color:
          Colors.black,fontWeight: FontWeight.w400),),

          SizedBox(height: 6,),
          Container(
            height: 30,
            width: 135,
            color: Color(0xffaa60dc),
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DashBoardScreen()),
                );
              },
              child: Center(
                child: Text(
                  "Start Shopping",
                  style: TextStyle(color: Colors.white,fontSize: 12),
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
