import 'package:flutter/material.dart';
import '../../widgets/backbutton.dart';
import 'package:fl_chart/fl_chart.dart';

import 'OverallRating.dart';
import 'cross-branding-partnership.dart';


class Engagementvisibility extends StatefulWidget {
  const Engagementvisibility({Key? key}) : super(key: key);

  @override
  State<Engagementvisibility> createState() => _EngagementvisibilityState();
}

class _EngagementvisibilityState extends State<Engagementvisibility> {
  bool isLoading = true;

  final List<int> usersData = [10, 5, 8, 8, 15, 12, 14];
  final List<int> brandingData = [4, 6, 10, 12, 18, 8, 11];
  final List<String> labels = ['Mon', 'Tue', 'Wed', 'Thru', 'Fri', 'Sat', 'Sun'];
  final List<double> gradientList = [10, 20, 15, 30, 25];
  final List<double> yellowList = [5, 15, 10, 20, 18];
  final List<double> greenList = [8, 12, 20, 18, 22];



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
                    'Engagement & visibilit',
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

              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => OverallRating()),
                      );
                    },
                    child: buildGradientCard(
                      title: 'Overall Rating',
                      isUp: true,
                      subtitle1: '220',
                    ),
                  ),

                  SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CrossBrandingPartnership()),
                      );
                    },
                    child: buildBlackCard(
                      title: 'Cross branding\nperformance',
                      isUp: false,
                      subtitle1: '₹13000',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              Text(
                'Social Media & News Engagement',
                style: TextStyle(
                  color: const Color(0xFFFEEB89) /* head */,
                  fontSize: 22,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 16),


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
                child:_ChartView(
                  gradientData: gradientList,
                  yellowData: yellowList,
                  greenData: greenList,
                  labels: labels,
                ),

              ),



            ],
          ),
        ),
      ),
    );
  }
}


class _ChartView extends StatelessWidget {
  final List<double> gradientData;
  final List<double> yellowData;
  final List<double> greenData;
  final List<String> labels;

  const _ChartView({
    required this.gradientData,
    required this.yellowData,
    required this.greenData,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    // Apply small offsets so lines don't overlap exactly
    final adjustedGreen = greenData;
    final adjustedYellow = yellowData.map((v) => v + 2).toList();
    final adjustedGradient = gradientData.map((v) => v + 4).toList();

    double maxValue = [
      ...adjustedGradient,
      ...adjustedYellow,
      ...adjustedGreen,
    ].reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legendBox(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
                ),
                label: "Gradient Line",
              ),
              const SizedBox(height: 4),
              _legendBox(color: const Color(0xFFFFEC8A), label: "Yellow Line"),
              const SizedBox(height: 4),
              _legendBox(color: const Color(0xFF0B8A06), label: "Green Line"),
            ],
          ),
        ),

        // Chart
        SizedBox(
          height: 200,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxValue + 5,
                titlesData: FlTitlesData(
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
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Green
                  LineChartBarData(
                    spots: List.generate(adjustedGreen.length, (i) => FlSpot(i.toDouble(), adjustedGreen[i])),
                    isCurved: true,
                    color: const Color(0xFF0B8A06),
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 3,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: const Color(0xFF0B8A06),
                          ),
                    ),
                    belowBarData: BarAreaData(show: false),
                  ),

                  // Yellow
                  LineChartBarData(
                    spots: List.generate(adjustedYellow.length, (i) => FlSpot(i.toDouble(), adjustedYellow[i])),
                    isCurved: true,
                    color: const Color(0xFFFFEC8A),
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 3,
                            color: Colors.black,
                            strokeWidth: 2,
                            strokeColor: const Color(0xFFFFEC8A),
                          ),
                    ),
                    belowBarData: BarAreaData(show: false),
                  ),

                  // Gradient
                  LineChartBarData(
                    spots: List.generate(adjustedGradient.length, (i) => FlSpot(i.toDouble(), adjustedGradient[i])),
                    isCurved: true,
                    barWidth: 3,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
                    ),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 3,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: const Color(0xFFB37C2C),
                          ),
                    ),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _legendBox({Color? color, LinearGradient? gradient, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: gradient == null ? color : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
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
      height: 118,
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
                width: 25,
                height: 25,
                decoration:  ShapeDecoration(
                  color: Color(0xFF303030), // black
                  shape: OvalBorder(), // perfect circle
                ),
                child: Center(
                  child: Icon(
                    isUp ? Icons.view_comfy_alt_outlined : Icons.currency_rupee,
                    size: 12,
                    color: Color(0xFFFFEC8A),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Column(
                children: [
                  Text(
                    '45.5/5',
                    style: TextStyle(
                      color: const Color(0xFF545454) /* grey */,
                      fontSize: 26,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '(1,580 Reviews)',
                    style: TextStyle(
                      color: const Color(0xFF545454),
                      fontSize: 8,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Text(
                'stars',
                style: TextStyle(
                  color: const Color(0xFF545454),
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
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
                width: 25,
                height: 25,
                decoration: const ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFB27B2B), // left dark
                      Color(0xFFFFEC8A), // light center
                      Color(0xFFB37C2C), // right dark
                    ],
                    stops: [0.0, 0.5, 1.0], // light color exact center me
                  ),
                  shape: OvalBorder(),
                ),
                child: Center(
                  child: Icon(
                    isUp ? Icons.percent : Icons.percent,
                    size: 13, // circle me fit
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            subtitle1,
            style: TextStyle(
              color: Color(0xFFB27B2B),
              fontSize: 28,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 6),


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


