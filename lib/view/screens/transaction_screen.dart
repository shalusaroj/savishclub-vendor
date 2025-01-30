import 'package:flutter/material.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({Key? key}) : super(key: key);

  @override
  State<TransactionScreen> createState
      () => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 26,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Transactions",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        centerTitle: true, // This centers the title
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 25.0),
        child: ListView.builder(
          padding: const EdgeInsets.all(18.0),
          itemCount: 5, // Display 5 items
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 20.0), // Space between items
              child: Row(
                children: [
                  // CircleAvatar with background color and image
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: const Color(0xFFEDEAEA),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/master.png',
                        fit: BoxFit.fill,
                        width: 58,
                        height: 45,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16), // Space between avatar and text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First row with text
                        Text(
                          "Transaction ${index + 1}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Second text under the title
                        const Text(
                          "Dec 12 2021 at 10:00 pm",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Text in red color
                  const Text(
                    "₹500",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
