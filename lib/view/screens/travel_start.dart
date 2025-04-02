import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/TravelPortal.dart';

class ATravalStartScreen extends StatefulWidget {
  @override
  _ATravalStartScreenState createState() => _ATravalStartScreenState();
}

class _ATravalStartScreenState extends State<ATravalStartScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/turistplacep.jpg', // Ensure this image is added to pubspec.yaml
            fit: BoxFit.cover,
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 90), // Moves text up by 80 pixels
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [

                Text(
                  "Get ready for",
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                Text(
                  "Explore the World",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Text(
                  "Discover new places,hotels,\n restaurants,and more",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => TravelPortalScreen()),
                    );
                  },
                  child: Text("Start Exploring",
                    style: TextStyle(fontSize: 16, color:Color(0xFF31859D),),),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
