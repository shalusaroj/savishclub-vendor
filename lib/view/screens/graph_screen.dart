import 'package:flutter/material.dart';

class GraphScreen extends StatelessWidget {
  final List<int> monthlyOrders = [20, 10, 12, 13, 20, 15, 18];
  final List<int> monthlyOrdersBlue = [5, 7, 6, 9, 12, 10, 11];

  final List<String> lastSevenDays = [
    'Aug1', 'Aug2', 'Aug3', 'Aug4', 'Aug5', 'Aug6', 'Aug7'
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E1E), Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color(0x5BD4AD55),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              indicatorColor: Color(0xFFB27B2B),
              labelColor: Color(0xFFB27B2B),
              unselectedLabelColor: Colors.white,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Users'),
                Tab(text: 'Cross branding'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ChartView(data: monthlyOrders, lastSevenDays: lastSevenDays),
                  _ChartView(data: monthlyOrdersBlue, lastSevenDays: lastSevenDays),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartView extends StatelessWidget {
  final List<int> data;
  final List<String> lastSevenDays;

  const _ChartView({
    required this.data,
    required this.lastSevenDays,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: GraphPainter(monthlyOrders: data),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: lastSevenDays
                .map((label) => Text(
              label,
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class GraphPainter extends CustomPainter {
  final List<int> monthlyOrders;

  GraphPainter({required this.monthlyOrders});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Gradient background
    final backgroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [Color(0x198A8989), Color(0xFF784D0E)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    // X-axis line only
    final axisPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      axisPaint,
    );

    final points = <Offset>[];
    double xInterval = size.width / 6;
    double xOffset = 30; // Padding from left

    for (int i = 0; i < 7; i++) {
      double x = xOffset + i * xInterval;
      double y = i < monthlyOrders.length
          ? size.height * (1 - (monthlyOrders[i] / 25.0)) // Scaled
          : size.height;
      points.add(Offset(x, y));
    }

    // Zig-zag curve
    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
      path.quadraticBezierTo(p1.dx, p1.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);

    final linePaint = Paint()
      ..color = Color(0xFFFCC447)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, linePaint);

    // Data points
    final pointPaint = Paint()
      ..color = Color(0xFFFCC447)
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 5, pointPaint);
    }

    // Tooltip (hardcoded demo style)
    final tooltipIndex = 4;
    if (tooltipIndex < points.length) {
      final tooltipPoint = points[tooltipIndex];

      final tooltipTextStyle = TextStyle(color: Colors.black, fontSize: 10);
      final tp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(text: '1/8/2025 , Fri\n', style: tooltipTextStyle),
            TextSpan(text: 'Revenue : ₹18000', style: tooltipTextStyle),
          ],
        ),
        textAlign: TextAlign.left,
        textDirection: TextDirection.ltr,
      );
      tp.layout();

      final tooltipPadding = 6.0;
      final tooltipWidth = tp.width + tooltipPadding * 2;
      final tooltipHeight = tp.height + tooltipPadding * 2;

      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          tooltipPoint.dx - tooltipWidth / 2,
          tooltipPoint.dy - tooltipHeight - 10,
          tooltipWidth,
          tooltipHeight,
        ),
        Radius.circular(6),
      );

      final tooltipPaint = Paint()..color = Colors.white;
      canvas.drawRRect(tooltipRect, tooltipPaint);
      tp.paint(
        canvas,
        Offset(
          tooltipRect.left + tooltipPadding,
          tooltipRect.top + tooltipPadding,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
