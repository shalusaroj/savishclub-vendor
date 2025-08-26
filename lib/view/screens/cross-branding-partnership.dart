import 'package:flutter/material.dart';
import '../../widgets/backbutton.dart';
import 'package:fl_chart/fl_chart.dart';


class CrossBrandingPartnership extends StatefulWidget {
  const CrossBrandingPartnership({Key? key}) : super(key: key);

  @override
  State<CrossBrandingPartnership> createState() => _CrossBrandingPartnershipState();
}

class _CrossBrandingPartnershipState extends State<CrossBrandingPartnership> {
  bool isLoading = true;

  final List<int> usersData = [10, 5, 8, 8, 15, 12, 14];
  final List<int> brandingData = [4, 6, 10, 12, 18, 8, 11];
  final List<String> labels = ['1', '2', '3', '4', '5'];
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
                    'Partnership Sales Details',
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

              Text(
                'cross branding performance',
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
                child:_GradientBarChart(
                  barData: [10, 20, 15, 30, 25],
                  labels: ["1", "2", "3", "4", "5"],
                ),


              ),

              const SizedBox(height: 16),


              Text(
                'Active partnership(5)',
                style: TextStyle(
                  color: Color(0xFFFEEB89),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),

              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  RatingRow(
                    title: "Excellent product",
                    description: "The quality and service exceeded my expectations.\nHighly recommended.",
                  ),

                  Divider(thickness: 2.5,color: Color(0x5BD4AD55),),

                  RatingRow(
                    title: "Very Good product",
                    description: "Really satisfied with the purchase. Great value for money.",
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


class _GradientBarChart extends StatelessWidget {
  final List<double> barData;
  final List<String> labels;

  const _GradientBarChart({
    required this.barData,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    double maxValue = barData.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 240,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxValue + 8,
                minY: 0,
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
                barGroups: List.generate(barData.length, (i) {
                  double mainValue = barData[i];
                  return BarChartGroupData(
                    x: i,
                    barsSpace: 0, // gap between gradient and red bar
                    barRods: [
                      // Main gradient bar (left)
                      BarChartRodData(
                        toY: mainValue,
                        width: 24,
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFFB27B2B),
                            Color(0xFFFFEC8A),
                            Color(0xFFB37C2C),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      // Red bar (right, shorter)
                      BarChartRodData(
                        toY: mainValue * 0.8, // always shorter
                        width: 24,
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ],
                  );
                }),
              ),
            ),

            // Common base line exactly above bottom labels
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Container(
                height: 1.5,
                color: Color(0xFF999999),
              ),
            ),

            Positioned(
              top: 27,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(barData.length, (i) {
                  return Text(
                    "Partner ${i + 1}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }),
              ),
            ),
          ],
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

class RatingRow extends StatelessWidget {
  final String title;
  final String description;

  const RatingRow({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row with +25%
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const Text(
                '+25%',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFFB27B2B),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Description
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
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


