import 'package:flutter/material.dart';
import '../../widgets/backbutton.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../widgets/filetr.dart';

class Fincialdetailsscreen extends StatefulWidget {
  const Fincialdetailsscreen({Key? key}) : super(key: key);

  @override
  State<Fincialdetailsscreen> createState() => _FincialdetailsscreenState();
}

class _FincialdetailsscreenState extends State<Fincialdetailsscreen> {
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
                    'Financial health',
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
                  buildGradientCard(
                    title: 'Inventory status',
                    isUp: true,
                    subtitle1: '220',
                  ),

                  SizedBox(width: 12),
                  buildBlackCard(
                    title: 'Pending payment',
                    isUp: false,
                    subtitle1: '₹13000',
                  ),
                ],
              ),
              const SizedBox(height: 28),

              Text(
                'Payment status',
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
                child: _ChartView(
                  greenData: usersData,
                  redData: brandingData,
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
  final List<int> greenData; // green values
  final List<int> redData; // red values
  final List<String> labels;

  const _ChartView({
    required this.greenData,
    required this.redData,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    // Adjust green so it's always taller
    List<double> adjustedGreen = List.generate(greenData.length, (i) {
      if (greenData[i] <= redData[i]) {
        return redData[i].toDouble() + 2;
      }
      return greenData[i].toDouble();
    });

    int maxValue = [
      ...adjustedGreen,
      ...redData.map((e) => e.toDouble())
    ].reduce((a, b) => a > b ? a : b).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 25),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Spacer(), // ye right side push karega
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _legendBox(const Color(0xFF0B8A06)),
                      const SizedBox(width: 6),
                      const Text(
                        "Recovery",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _legendBox(const Color(0xFFC32A0B)),
                      const SizedBox(width: 6),
                      const Text(
                        "Landings",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        // Chart
        SizedBox(
          height: 200, // yaha apna desired height set karo
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barWidth = 17.0;

                return Stack(
                  children: [
                    BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: maxValue + 10,
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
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
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(greenData.length, (i) {
                          return BarChartGroupData(
                            x: i,
                            barsSpace: 0,
                            barRods: [
                              BarChartRodData(
                                toY: adjustedGreen[i],
                                width: barWidth,
                                color: const Color(0xFF0B8A06),
                                borderRadius: BorderRadius.zero,
                              ),
                              BarChartRodData(
                                toY: redData[i].toDouble(),
                                width: barWidth,
                                color: const Color(0xFFC32A0B),
                                borderRadius: BorderRadius.zero,
                              ),
                            ],
                          );
                        }),
                        barTouchData: BarTouchData(enabled: false),
                      ),
                    ),

                    // Amount text inside bars
                    Positioned.fill(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(greenData.length, (i) {
                          final greenY = adjustedGreen[i];
                          final redY = redData[i].toDouble();

                          return Row(
                            children: [
                              _barValue(
                                value: greenY,
                                maxValue: maxValue,
                                barWidth: barWidth,
                                constraints: constraints,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 0),
                              _barValue(
                                value: redY,
                                maxValue: maxValue,
                                barWidth: barWidth,
                                constraints: constraints,
                                color: Colors.white,
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _legendBox(Color color) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _barValue({
    required double value,
    required int maxValue,
    required double barWidth,
    required BoxConstraints constraints,
    required Color color,
  }) {
    double barHeight = (value / (maxValue + 5)) * constraints.maxHeight;

    return SizedBox(
      width: barWidth,
      height: constraints.maxHeight,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: barHeight,
          width: barWidth,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: '₹${value.toInt() * 100}'.split('').map((char) {
              return Text(
                char,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
        ),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Text(
                    '12',
                    style: TextStyle(
                      color: const Color(0xFF545454) /* grey */,
                      fontSize: 26,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Low stock item',
                    style: TextStyle(
                      color: const Color(0xFF545454),
                      fontSize: 9,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    '5',
                    style: TextStyle(
                      color: const Color(0xFF545454) /* grey */,
                      fontSize: 26,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Low stock item',
                    style: TextStyle(
                      color: const Color(0xFF545454),
                      fontSize: 9,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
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
                    isUp ? Icons.currency_rupee : Icons.currency_rupee,
                    size: 13, // circle me fit
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            subtitle1,
            style: TextStyle(
              color: Color(0xFFB27B2B),
              fontSize: 30,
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


