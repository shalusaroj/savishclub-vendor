import 'dart:io';
import 'package:flutter/material.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({Key? key}) : super(key: key);

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  File? _selectedImage;

  // List of benefits for each plan (can be dynamic based on the plan)
  List<List<String>> benefits = [
    ['Benefit 1', 'Benefit 2', 'Benefit 3'],
    ['Benefit A', 'Benefit B', 'Benefit C'],
    ['Benefit X', 'Benefit Y', 'Benefit Z'],
    ['Benefit 1', 'Benefit 2', 'Benefit 3'],
  ];

  // List to track the expanded state of each plan
  List<bool> isExpanded = [false, false, false, false];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(  // Wrap the entire body in a scroll view
        child: Container(
          width: double.infinity,
          // Remove the height: MediaQuery.of(context).size.height to prevent overflow
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Colors.white], // Gradient colors
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 75),
                InkWell(
                  onTap: () {
                    // Code to go back to the previous screen
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 28,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 32),
                Center(child: Image.asset("assets/images/Group 5138862.png")),
                const SizedBox(height: 15),
                Center(
                  child: const Text(
                    'Choose your plan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Column(
                  children: List.generate(4, (index) {
                    bool isRecommended = index == 1; // Example: making the second card recommended

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (isRecommended)
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFFF00C0C), Color(0xFFEC9E56)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.all(3), // Thickness for the gradient border
                              child: _buildCardContent(index, isRecommended: true),
                            )
                          else
                            _buildCardContent(index, isRecommended: false),
                        ],
                      ),
                    );
                  }),
                ),
                SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardContent(int index, {required bool isRecommended}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: Offset(4, 4),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
      height: isExpanded[index] ? 200 : 110, // Adjust height when expanded
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left part: plan name and additional info
                Expanded(
                  flex: 6,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRecommended ? 'Recommended Plan' : 'Premium ${index + 1}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Additional Info ${index + 1}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10.0), // Add top padding here
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '999',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                TextSpan(
                                  text: '/yearly',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          isExpanded[index] = !isExpanded[index]; // Toggle expanded state
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(top: 0),
                        child: Icon(
                          isExpanded[index]
                              ? Icons.arrow_drop_up_sharp // Change to up when expanded
                              : Icons.arrow_drop_down_sharp,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isRecommended)
            Positioned(
              right: 0,
              top: 8, // Adjust the vertical position as needed
              child: Container(
                height: 30,
                width: 110,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red, Colors.orange],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: Center(
                  child: Text(
                    'RECOMMENDED',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
          // List of benefits (only shows when expanded)
          if (isExpanded[index])
            Positioned(
              bottom: 0,
              left: 14,
              right: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: benefits[index]
                    .map((benefit) => Text(
                  benefit,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
