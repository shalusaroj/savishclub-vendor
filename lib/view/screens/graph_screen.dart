import 'package:flutter/material.dart';

class GraphContainer extends StatelessWidget {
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
            color: Colors.grey[200], // Graph background color
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row( // Use Row to position text and graph side by side
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Left section with text
              Container(
                padding: const EdgeInsets.all(8.0),
                width: 120,  // Adjust width for text
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Graph Title", // Text for graph
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 10),

                  ],
                ),
              ),
              // Right section with the graph (CustomPaint)
              Expanded(
                child: CustomPaint(
                  painter: GraphPainter(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // X-axis labels for months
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

class GraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw gradient background
    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint backgroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xFFF6F4F3),
          Color(0xFFF8E3CE), // Light orange
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    // Define data points with alternating upper and lower Y-values
    final List<Offset> points = [
      Offset(0, size.height * 0.2),  // Jan (upper)
      Offset(size.width * 0.2, size.height * 0.6),  // Feb (down)
      Offset(size.width * 0.4, size.height * 0.3),  // Mar (up)
      Offset(size.width * 0.6, size.height * 0.7),  // Apr (down)
      Offset(size.width * 0.8, size.height * 0.4),  // May (up)
      Offset(size.width, size.height * 0.8),  // Jun (down)
      Offset(size.width, size.height * 0.2),  // Last point (upper, similar to Jan)
    ];

    // Draw smooth graph line
    final paint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      final prevPoint = points[i - 1];
      final currentPoint = points[i];

      // Add a curve between the previous point and the current point
      final controlPoint = Offset(
        (prevPoint.dx + currentPoint.dx) / 2,
        (prevPoint.dy + currentPoint.dy) / 2,
      );
      path.quadraticBezierTo(
        prevPoint.dx,
        prevPoint.dy,
        controlPoint.dx,
        controlPoint.dy,
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
