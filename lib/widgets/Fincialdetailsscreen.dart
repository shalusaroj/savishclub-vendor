import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// Assuming these are local files, keep the imports as they are.
import '../../widgets/backbutton.dart';
import '../../widgets/filetr.dart';

class Fincialdetailsscreen extends StatefulWidget {
  const Fincialdetailsscreen({Key? key}) : super(key: key);

  @override
  State<Fincialdetailsscreen> createState() => _FincialdetailsscreenState();
}

class _FincialdetailsscreenState extends State<Fincialdetailsscreen> {
  // isLoading is kept but not used in this snippet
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
    // You should use the selected export option here to filter data if needed,
    // but for this example, the data remains constant.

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
                  const BackButtonWidget(),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildGradientCard(
                    title: 'Inventory status',
                    isUp: true,
                    subtitle1: '220',
                  ),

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
                  redData: brandingData, // This is passed correctly as redData
                  labels: labels,
                  selectedOption: _selectedExportOption, // Pass the selected option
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
  final List<int> greenData; // Recovery values
  final List<int> redData; // Landings values (previously referred to as brandingData)
  final List<String> labels;
  final String selectedOption;

  const _ChartView({
    required this.greenData,
    required this.redData,
    required this.labels,
    required this.selectedOption,
  });

  // Calculate chart metrics once
  ({List<double> adjustedGreen, int maxValue, double chartMaxY}) _calculateChartMetrics() {
    List<double> adjustedGreen = List.generate(greenData.length, (i) {
      // Ensure green bar is slightly taller if less than or equal to red bar for visual separation
      if (greenData[i] <= redData[i]) {
        return redData[i].toDouble() + 2;
      }
      return greenData[i].toDouble();
    });

    int maxValue = [
      ...adjustedGreen,
      ...redData.map((e) => e.toDouble())
    ].reduce((a, b) => a > b ? a : b).toInt();

    // Calculate the maximum Y value for the chart's scale, giving some padding (10)
    final double chartMaxY = (maxValue + 10).toDouble();

    return (adjustedGreen: adjustedGreen, maxValue: maxValue, chartMaxY: chartMaxY);
  }


  @override
  Widget build(BuildContext context) {
    final metrics = _calculateChartMetrics();
    final adjustedGreen = metrics.adjustedGreen;
    final chartMaxY = metrics.chartMaxY;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),

        // Legend and Selected Option
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Use selected option here to indicate range
              Text(
                'Data for $selectedOption',
                style: const TextStyle(color: Color(0xFFB27B2B), fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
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

        // Values Row (Non-overflowing alternative to displaying values inside bars)
        Padding(
          padding:  const EdgeInsets.only(left: 16, right: 16, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(greenData.length, (i) {
              // FIX: Use redData parameter instead of undefined brandingData.
              // FIX: Explicitly cast the entire calculation result to int to resolve the 'double' to 'int' assignment error.
              final int total = (greenData[i] + redData[i]) * 100;

              return SizedBox(
                width: 34, // Width of two stacked bars (17+17)
                child: Text(
                  '₹${total}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              );
            }),
          ),
        ),

        // Chart Area
        SizedBox(
          height: 150, // Reduced height for better fit with external values
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: chartMaxY,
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

                // Use BarTouchData to show values on interaction (tap/hover)
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: const Color(0xFFB27B2B).withOpacity(0.9),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      // Display the actual value for the rod when touched (scaled * 100)
                      // The rod.toY value is already a double, but converting to int here is fine since data is int-based.
                      final value = rod.toY.toInt() * 100;
                      String rodLabel = rodIndex == 0 ? 'Recovery' : 'Landings';

                      return BarTooltipItem(
                        '${labels[groupIndex]} - ${rodLabel}\n',
                        const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10),
                        children: [
                          TextSpan(
                            text: '₹${value}',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                barGroups: List.generate(greenData.length, (i) {
                  const barWidth = 17.0;
                  return BarChartGroupData(
                    x: i,
                    barsSpace: 0,
                    barRods: [
                      // Recovery (Green) Rod
                      BarChartRodData(
                        toY: adjustedGreen[i],
                        width: barWidth,
                        color: const Color(0xFF0B8A06),
                        borderRadius: BorderRadius.zero,
                      ),
                      // Landings (Red) Rod
                      BarChartRodData(
                        toY: redData[i].toDouble(),
                        width: barWidth,
                        color: const Color(0xFFC32A0B),
                        borderRadius: BorderRadius.zero,
                      ),
                    ],
                  );
                }),
              ),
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

// The problematic _barValue function has been removed.
}


// --- Utility Widgets (Unchanged) ---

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