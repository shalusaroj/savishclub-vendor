import 'package:flutter/material.dart';

import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';


class AnaylisreportScreen extends StatefulWidget {

  const AnaylisreportScreen({Key? key}) : super(key: key);

  @override
  State<AnaylisreportScreen> createState() => _AnaylisreportScreenState();
}

class _AnaylisreportScreenState extends State<AnaylisreportScreen> {
  bool isLoading = true;

  final List<Color> containerColors = [
    Color(0xFF384447),
    Color(0xFF3D3851),
    Color(0xFF293843),
    Color(0xFF473833),
  ];

  final List<Color> smallContainerColors = [
    Color(0xFF345059),
    Color(0xFF3C3461),
    Color(0xFF405667),
    Color(0xFF61392D),
  ];

  //List<int> monthlyOrders = List.filled(6, 0); // Sales count for the last 6 months

  List<String> lastSixMonthLabels = [];// Default to 6 months (Jan to Jun)

  //List<int> monthlyOrdersBlue = List.filled(6, 0); // Sales count for the last 6 months

  List<int> monthlyOrders = [40, 60, 80, 50, 90, 70];  // Example data for the orange line
  List<int> monthlyOrdersBlue = [30, 50, 60, 40, 70, 60];





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 60),
              Row(
                children: [
                  BackButtonWidget(),
                  const SizedBox(width: 40),
                  const Text(
                    'Analytics Report',
                    textAlign: TextAlign.center,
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
                 padding: const EdgeInsets.only(left: 8.0,right: 8),
                 child: Text(
                  'Overview',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 21,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                               ),
               ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 13,
                  childAspectRatio: 1.2,
                ),
                itemCount: 4,
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: containerColors[index % containerColors.length],
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 15,),
                        Container(
                          width: 35,
                          height: 30,
                          decoration: BoxDecoration(
                            color: smallContainerColors[index % smallContainerColors.length],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '57,985% ${index + 1}',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(
                          'Impressions${index + 1}',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.white70),
                        ),

                        Text(
                          '+30% ${index + 1}',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white70),
                        ),

                        SizedBox(height: 11,),

                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 23),


              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sales Report',
                    style: TextStyle(
                      color: const Color(0xFF999999) /* light-grey */,
                      fontSize: 17,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5.0,bottom: 5,left: 8,right: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color:     Color(0xFF61392D),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          SizedBox(width: 6,),
                          Text(
                            'Engagement',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,color: Colors.black),
                          ),

                        ],
                      ),
                    ),

                  ),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5.0,bottom: 5,left: 8,right: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color:  Color(0xFF405667),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          SizedBox(width: 6,),
                          Text(
                            'Impretion',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,color: Colors.black),
                          ),

                        ],
                      ),
                    ),

                  ),


                ],
              ),

              const SizedBox(height: 23),


              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.charcoal,      // Replace with Color(0xFF2C2C2E) if not defined
                      AppColors.charcoalDark,  // Replace with Color(0xFF1C1C1E) if not defined
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Expanded(
                        child: monthlyOrders.isNotEmpty && monthlyOrdersBlue.isNotEmpty
                            ? CustomPaint(
                          painter: GraphPainter(
                            monthlyOrders: monthlyOrders,
                            monthlyOrdersBlue: monthlyOrdersBlue,
                          ),
                          child: Container(),
                        )
                            : Center(child: CircularProgressIndicator()),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: lastSixMonthLabels.isNotEmpty
                            ? lastSixMonthLabels.map((month) {
                          return Text(
                            month,
                            style: const TextStyle(color: Colors.white70), // Adjusted for dark background
                          );
                        }).toList()
                            : [Text("No Data", style: TextStyle(color: Colors.white70))],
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

class GraphPainter extends CustomPainter {
  final List<int> monthlyOrders;
  final List<int> monthlyOrdersBlue;

  GraphPainter({required this.monthlyOrders, required this.monthlyOrdersBlue});



  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint backgroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0x198A8989),
          Color(0xFF784D0E),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    final List<Offset> pointsOrange = [];
    final List<Offset> pointsBlue = [];

    double xInterval = size.width / 6; // Divide the width by the number of months (6 months)

    // Calculate the points for both datasets (Orange and Blue)
    for (int i = 0; i < 6; i++) {
      double yPosOrange = size.height * (1 - (monthlyOrders[i] / 100.0)); // Adjust scaling based on data for orange
      double yPosBlue = size.height * (1 - (monthlyOrdersBlue[i] / 100.0)); // Adjust scaling based on data for blue

      pointsOrange.add(Offset(i * xInterval, yPosOrange));
      pointsBlue.add(Offset(i * xInterval, yPosBlue));
    }

    // Paints for the lines
    final paintOrange = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final paintBlue = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Paths for both lines
    final pathOrange = Path();
    pathOrange.moveTo(pointsOrange[0].dx, pointsOrange[0].dy);
    for (int i = 1; i < pointsOrange.length; i++) {
      final prevPoint = pointsOrange[i - 1];
      final currentPoint = pointsOrange[i];
      final controlPoint = Offset(
        (prevPoint.dx + currentPoint.dx) / 2,
        (prevPoint.dy + currentPoint.dy) / 2,
      );
      pathOrange.quadraticBezierTo(
        prevPoint.dx,
        prevPoint.dy,
        controlPoint.dx,
        controlPoint.dy,
      );
    }

    final pathBlue = Path();
    pathBlue.moveTo(pointsBlue[0].dx, pointsBlue[0].dy);
    for (int i = 1; i < pointsBlue.length; i++) {
      final prevPoint = pointsBlue[i - 1];
      final currentPoint = pointsBlue[i];
      final controlPoint = Offset(
        (prevPoint.dx + currentPoint.dx) / 2,
        (prevPoint.dy + currentPoint.dy) / 2,
      );
      pathBlue.quadraticBezierTo(
        prevPoint.dx,
        prevPoint.dy,
        controlPoint.dx,
        controlPoint.dy,
      );
    }

    // Draw the paths
    canvas.drawPath(pathOrange, paintOrange);
    canvas.drawPath(pathBlue, paintBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}