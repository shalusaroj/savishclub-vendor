import 'package:flutter/material.dart';


class AnaylisreportScreen extends StatefulWidget {

  const AnaylisreportScreen({Key? key}) : super(key: key);

  @override
  State<AnaylisreportScreen> createState() => _AnaylisreportScreenState();
}

class _AnaylisreportScreenState extends State<AnaylisreportScreen> {
  bool isLoading = true;

  final List<Color> containerColors = [
    Color(0xFF31859D),
    Color(0xFF7757FA),
    Color(0xFF2C74AF),
    Color(0xFFFE7549),
  ];

  final List<Color> smallContainerColors = [
    Color(0xFF459BB4),
    Color(0xFF8E73FE),
    Color(0xFF408DC2),
    Color(0xFFFE906A),
  ];

  //List<int> monthlyOrders = List.filled(6, 0); // Sales count for the last 6 months

  List<String> lastSixMonthLabels = [];// Default to 6 months (Jan to Jun)

  //List<int> monthlyOrdersBlue = List.filled(6, 0); // Sales count for the last 6 months

  List<int> monthlyOrders = [40, 60, 80, 50, 90, 70];  // Example data for the orange line
  List<int> monthlyOrdersBlue = [30, 50, 60, 40, 70, 60];





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),        title: Text(
          "Analytics Report",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Overview',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w400),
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
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600,color: Colors.black),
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
                              color: Color(0xFFFE906A),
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
                              color: Color(0xFF2C74AF),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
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
                              monthlyOrdersBlue: monthlyOrdersBlue),
                          child: Container(),
                        )
                            : Center(child: CircularProgressIndicator()), // Show loader if data isn't ready
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: lastSixMonthLabels.isNotEmpty
                            ? lastSixMonthLabels.map((month) {
                          return Text(month, style: const TextStyle(color: Colors.grey));
                        }).toList()
                            : [Text("No Data")], // Prevents crash if labels are empty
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
          Color(0xFFF6F4F3),
          Color(0xFFF8E3CE),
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