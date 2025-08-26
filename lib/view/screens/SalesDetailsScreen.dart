import 'package:flutter/material.dart';
import '../../widgets/backbutton.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../widgets/filetr.dart';

class Salesdetailsscreen extends StatefulWidget {
  const Salesdetailsscreen({Key? key}) : super(key: key);

  @override
  State<Salesdetailsscreen> createState() => _SalesdetailsscreenState();
}

class _SalesdetailsscreenState extends State<Salesdetailsscreen> {
  bool isLoading = true;

  final List<int> usersData = [10, 5, 8, 8, 15, 12, 14];
  final List<int> brandingData = [4, 6, 10, 12, 18, 8, 11];
  final List<String> labels = ['Mon', 'Tue', 'Wed', 'Thru', 'Fri', 'Sat', 'Sun'];

  String _selectedExportOption = 'Last 7 Days';

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 268,
          height: 310,
          decoration: ShapeDecoration(
            color: const Color(0xFF303030),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 1.53, color: Color(0xFFB27B2B)),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Export data',
                  style: TextStyle(
                    color: const Color(0xFFB27B2B),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Select a time range to export the\nAnalysis data',
                  style: TextStyle(
                    color: const Color(0xFFE6E6E6) /* white */,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 15),


                ...[
                  'Last 7 Days',
                  'Last Month',
                  'Last 30 Days',
                  'All',
                ].map((option) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedExportOption = option;
                      });
                      Navigator.of(context).pop(); // Close dialog
                    },
                    child: Row(
                      children: [
                        Radio<String>(
                          value: option,
                          groupValue: _selectedExportOption,
                          onChanged: (value) {
                            setState(() {
                              _selectedExportOption = value!;
                            });
                            Navigator.of(context).pop(); // Close dialog
                          },
                          visualDensity: VisualDensity(horizontal: -4, vertical: -4),
                          activeColor: const Color(0xFFB27B2B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          option,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
                    'Sales',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 70),
              Container(
                height: 280,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2C2C2E), Color(0xFF1C1C1E)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0x5BD4AD55),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child:  Padding(
                  padding: EdgeInsets.all(12.0),
                  child: _ChartView(
                    data: usersData, // or brandingData if you prefer that one
                    labels: labels,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Salesdetailsscreen()),
                      );
                    },
                    child: buildGradientCard(
                      title: 'Total order',
                      isUp: true,
                      subtitle1: '220',
                    ),
                  ),

                  SizedBox(width: 12),
                  buildBlackCard(
                    title: 'Total sale',
                    isUp: false,
                    subtitle1: '₹13000',
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  buildBlackCard(
                    title: 'Pending  order',
                    isUp: true,
                    subtitle1: '10',
                  ),
                  SizedBox(width: 12),
                  buildGradientCard(
                    title: 'Average Order\nValue',
                    isUp: false,
                    subtitle1: '₹220',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _ChartView extends StatelessWidget {
  final List<int> data;
  final List<String> labels;

  const _ChartView({required this.data, required this.labels});

  @override
  Widget build(BuildContext context) {
    int maxValue = data.reduce((a, b) => a > b ? a : b);
    int maxIndex = data.indexOf(maxValue);
    String maxLabel = labels[maxIndex];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                margin: const EdgeInsets.only(bottom: 12, right: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C2C2E),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFB27B2B), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bar_chart_rounded, color: Color(0xFFFFEC8A), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      '$maxLabel: ₹$maxValue',
                      style: const TextStyle(
                        color: Color(0xFFFFEC8A),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Urbanist',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: LineChart(
              LineChartData(
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 35)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        return Text(
                          index >= 0 && index < labels.length ? labels[index] : '',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        );
                      },
                      interval: 1,
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: true, horizontalInterval: 5),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      data.length,
                          (i) => FlSpot(i.toDouble(), data[i].toDouble()),
                    ),
                    isCurved: true,
                    color: const Color(0xFFFFEC8A),
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return const GradientDotPainter();
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFFEC8A).withOpacity(0.4),
                          const Color(0xFFB27B2B).withOpacity(0.2)
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GradientDotPainter extends FlDotPainter {
  const GradientDotPainter();

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) {
    final double radius = 4.0;
    final Rect rect = Rect.fromCircle(center: offsetInCanvas, radius: radius);
    final Gradient gradient = LinearGradient(
      colors: [
        Color(0xFFB27B2B),
        Color(0xFFFFEC8A),
        Color(0xFFB37C2C),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final Paint paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawCircle(offsetInCanvas, radius, paint);
  }

  @override
  Size getSize(FlSpot spot) => const Size(8, 8);

  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) {
    return this;
  }

  @override
  Color get mainColor => const Color(0xFFFFEC8A);

  @override
  List<Object?> get props => [];
}

Widget buildGradientCard({
  required String title,
  required bool isUp,
  required String subtitle1,
}) {
  return Container(
    width: 166,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: ShapeDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFFB27B2B),
          const Color(0xFFFFEC8A),
          const Color(0xFFB27B2B),
        ],
        stops: [0.0, 0.5, 1.0],
      ),
      shape: RoundedRectangleBorder(
        side: BorderSide(width: 0.50, color: Color(0xFFB27B2B)),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    child: SizedBox(
      height: 115,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Color(0xFF303030),
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                width: 35,
                height: 17,
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.42, -1.91),
                    end: Alignment(0.51, 1.16),
                    colors: [Color(0x99D9D9D9), Color(0x19737373)],
                  ),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(width: 0.50, color: Color(0xFF303030)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Center(
                  child: Icon(
                    isUp ? Icons.trending_up : Icons.trending_down_outlined,
                    size: 17,
                    color: Color(0xFFFFEC8A),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            subtitle1,
            style: TextStyle(
              color: Color(0xFF545454),
              fontSize: 11,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'View details',
                style: TextStyle(
                  color: Color(0xFF101010),
                  fontSize: 12,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(Icons.arrow_forward_ios_outlined, size: 12, color: Color(0xFF101010))
            ],
          ),
        ],
      ),
    ),
  );
}

Widget buildBlackCard({
  required String title,
  required bool isUp,
  required String subtitle1,
}) {
  return Container(
    width: 166,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: ShapeDecoration(
      color: const Color(0xFF303030),
      shape: RoundedRectangleBorder(
        side: BorderSide(width: 0.50, color: Color(0xFFB27B2B)),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    child: SizedBox(
      height: 115,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                width: 35,
                height: 17,
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.42, -1.91),
                    end: Alignment(0.51, 1.16),
                    colors: [Color(0x99D9D9D9), Color(0x19737373)],
                  ),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(width: 0.50, color: Color(0xFFB37C2C)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Center(
                  child: Icon(
                    isUp ? Icons.trending_up : Icons.trending_down_outlined,
                    size: 17,
                    color: Color(0xFFFFEC8A),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            subtitle1,
            style: TextStyle(
              color: Color(0xFF999999),
              fontSize: 11,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'View details',
                style: TextStyle(
                  color: Color(0xFFB27B2B),
                  fontSize: 12,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(Icons.arrow_forward_ios_outlined, size: 12, color: Color(0xFFB27B2B))
            ],
          ),
        ],
      ),
    ),
  );
}


