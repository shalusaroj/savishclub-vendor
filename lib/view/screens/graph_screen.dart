import 'package:flutter/material.dart';
import 'dart:ui' as ui;

import 'package:savishclub_vendor/view/screens/anaylisreport.dart';

class GraphContainer extends StatelessWidget {
  final List<int> monthlyOrders;
  final List<int> monthlyOrdersBlue;

  // Constructor now accepts both datasets
  GraphContainer({required this.monthlyOrders, required this.monthlyOrdersBlue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Graph Example")),
      body: Center(
        child: Container(
          width: double.infinity,
          height: 300,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                width: 120,
                child: Column(
                  children: [
                    Text("Graph Title"),
                    // Add any other text here
                  ],
                ),
              ),
              Expanded(
                child: CustomPaint(
                  // Pass both monthlyOrders and monthlyOrdersBlue
                  painter: GraphPainter(
                      monthlyOrders: monthlyOrders,
                      monthlyOrdersBlue: monthlyOrdersBlue),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text("Jan", style: TextStyle(fontSize: 14)),
                          Text("Feb", style: TextStyle(fontSize: 14)),
                          Text("Mar", style: TextStyle(fontSize: 14)),
                          Text("Apr", style: TextStyle(fontSize: 14)),
                          Text("May", style: TextStyle(fontSize: 14)),
                          Text("Jun", style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}