import 'package:flutter/material.dart';
import '../../widgets/Fincialdetailsscreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/draft.dart';
import 'package:fl_chart/fl_chart.dart';
import 'SalesDetailsScreen.dart';
import 'creativeimpact.dart';
import 'employeeanaliys_report.dart';
import 'engagementvisibility.dart';

class AnaylisreportScreen extends StatefulWidget {
  const AnaylisreportScreen({Key? key}) : super(key: key);

  @override
  State<AnaylisreportScreen> createState() => _AnaylisreportScreenState();
}

class _AnaylisreportScreenState extends State<AnaylisreportScreen> {
  bool isLoading = true;

  final List<int> usersData = [10, 5, 8, 8, 15, 12, 14];
  final List<int> brandingData = [4, 6, 10, 12, 18, 8, 11];
  final List<String> labels = ['Aug1', 'Aug2', 'Aug3', 'Aug4', 'Aug5', 'Aug6', 'Aug7'];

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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackButtonWidget(),
                  const Text(
                    'Analytics Report',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showExportDialog(context),
                    child: DraftButtonWidget(),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Daily performance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 100,
                decoration: ShapeDecoration(
                  color: const Color(0xFF303030),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total revenue',
                              style: TextStyle(
                                color: const Color(0xFFFEEB89),
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Rs 140000',
                              style: TextStyle(
                                color: const Color(0xFFFEEB89),
                                fontSize: 30,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Color(0xFFB27B2B),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '+12% vs. Last Month',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                color: const Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '345 Orders, 50 New \nCustomers',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                color: const Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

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
                      title: 'Sales \n₹13000',
                      isUp: true,
                      subtitle1: 'Pending order: 5',
                      subtitle2: 'Average order: 15',
                    ),
                  ),

                  SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Fincialdetailsscreen()),
                      );
                    },
                    child: buildBlackCard(
                      title: 'Financial Health',
                      isUp: false,
                      subtitle1: 'Payments Due : ₹ 7,500',
                      subtitle2: 'Low Stock Alerts : 3',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Engagementvisibility()),
                      );
                    },
                    child: buildBlackCard(
                      title: 'Engagement &\nVisibility',
                      isUp: true,
                      subtitle1: 'Customer Rating : 4.7 ⭐',
                      subtitle2: 'News & Offers Views : 1500',
                    ),
                  ),
                  SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Creativeimpact()),
                      );
                    },
                    child: buildGradientCard(
                      title: 'Growth&support',
                      isUp: false,
                      subtitle1: 'New products (16): +%50',
                      subtitle2: 'Creative impact on product:\n15% higher views',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 23),

              DefaultTabController(
                length: 2,
                child: Container(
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
                  child: Column(
                    children: [
                      const TabBar(
                        isScrollable: true,
                        indicatorColor: Color(0xFFB27B2B),
                        labelColor: Color(0xFFB27B2B),
                        unselectedLabelColor: Colors.white,
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(text: 'Users'),
                          Tab(text: 'Cross Branding'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _ChartView(data: usersData, labels: labels),
                            _ChartView(data: brandingData, labels: labels),
                          ],
                        ),
                      ),



                    ],
                  ),
                ),
              ),

              SizedBox(height: 18,),
              Text("Most Searched",
                style: TextStyle(
                  color: const Color(0xFFFEEB89) /* head */,
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),),

              const SizedBox(height: 12),

              DefaultTabController(
                length: 2,
                child: Container(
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
                  child: Column(
                    children: [
                      const TabBar(
                        isScrollable: true,
                        indicatorColor: Color(0xFFB27B2B),
                        labelColor: Color(0xFFB27B2B),
                        unselectedLabelColor: Colors.white,
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(text: 'Product'),
                          Tab(text: 'Service'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _BarChartView(data: [20, 15, 10, 12, 18, 8], labels: ['P1', 'P2', 'P3', 'P4', 'P5', 'P6']),
                            _BarChartView(data: [8, 11, 6, 14, 10, 13], labels: ['S1', 'S2', 'S3', 'S4', 'S5', 'S6']),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 18,),
              Text("Mostly Sold",
                style: TextStyle(
                  color: const Color(0xFFFEEB89) /* head */,
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),),

              const SizedBox(height: 12),

              DefaultTabController(
                length: 2,
                child: Container(
                  height: 320,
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
                  child: Column(
                    children: [
                      const TabBar(
                        isScrollable: true,
                        indicatorColor: Color(0xFFB27B2B),
                        labelColor: Color(0xFFB27B2B),
                        unselectedLabelColor: Colors.white,
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(text: 'Product'),
                          Tab(text: 'Service'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _PieChartView(data: {
                              'Shoes': 30,
                              'Watches': 25,
                              'Laptops': 20,
                              'Phones': 15,
                              'Others': 10,
                            }),
                            _PieChartView(data: {
                              'Cleaning': 28,
                              'Repair': 22,
                              'Delivery': 20,
                              'Consulting': 15,
                              'Others': 15,
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 18,),
              Text("Shop Traffic",
                style: TextStyle(
                  color: const Color(0xFFFEEB89) /* head */,
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),),

              SizedBox(height: 18,),

              Container(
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
                child: _HorizontalBarChart(
                  days: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                  values: [3, 4, 5, 2, 4, 1, 3],
                  labels: ['3/5', '4/5', '5/5', '2/5', '4/5', '1/5', '3/5'],
                ),
              ),
              SizedBox(height: 18,),


              Text(
                'Monthly Employee Work Analysis Report',
                style: TextStyle(
                  color: const Color(0xFFFEEB89) /* head */,
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 10),

          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EmployeeanaliysReport(), // 👈 apna screen class
                ),
              );
            },
            child: Container(
              width: double.infinity,
              decoration: ShapeDecoration(
                color: const Color(0xFF303030), // background black
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    width: 1,
                    color: const Color(0x5BD4AD55), // stroke
                  ),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ Heading
                    Text(
                      'Overall Attendance',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),

                    // ✅ Row -> Total Present + 70/78 + Gradient Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total present',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '70/78',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // ✅ Gradient Button
                        Container(
                          width: 78,
                          height: 23,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                const Color(0xFFB27B2B), // dark golden brown
                                const Color(0xFFD4AF37), // gold
                                const Color(0xFFB27B2B), // dark golden brown
                              ],
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            'View more',
                            style: TextStyle(
                              color: const Color(0xFF303030), // black
                              fontSize: 10,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10),

                    // ✅ Gradient Progress bar (Dynamic filled)
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white24, // empty background
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          double progress = 70 / 78; // 👈 yaha dynamic percentage
                          return Stack(
                            children: [
                              Container(
                                width: constraints.maxWidth * progress,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      const Color(0xFFB27B2B),
                                      const Color(0xFFD4AF37),
                                      const Color(0xFFB27B2B),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 10),

                    Text(
                      'Rate for the shop in August 2025',
                      style: TextStyle(
                        color: const Color(0xFF999999), // light-grey
                        fontSize: 11,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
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

class _BarChartView extends StatelessWidget {
  final List<int> data;
  final List<String> labels;

  const _BarChartView({required this.data, required this.labels});

  @override
  Widget build(BuildContext context) {
    int maxValue = data.reduce((a, b) => a > b ? a : b);
    int maxIndex = data.indexOf(maxValue);
    String maxLabel = labels[maxIndex];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        int index = value.toInt();
                        return Text(
                          index >= 0 && index < labels.length ? labels[index] : '',
                          style: const TextStyle(color: Colors.white70, fontSize: 10),
                        );
                      },
                      interval: 1,
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                barGroups: List.generate(data.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].toDouble(),
                        width: 40,
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFEC8A),
                            Color(0xFFB27B2B),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PieChartView extends StatelessWidget {
  final Map<String, double> data;

  const _PieChartView({required this.data});

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = [
      const Color(0xFFFF8A65),
      const Color(0xFF4DB6AC),
      const Color(0xFFBA68C8),
      const Color(0xFF64B5F6),
      const Color(0xFFFFD54F),
    ];

    // Sort and take top 4 entries
    final topData = Map.fromEntries(
      data.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)),
    ).entries.take(4).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pie chart on the left
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 50,
                borderData: FlBorderData(show: false),
                sections: topData.asMap().entries.map((entry) {
                  final index = entry.key;
                  final value = entry.value.value;
                  return PieChartSectionData(
                    value: value,
                    color: colors[index % colors.length],
                    title: '${value.toInt()}%',
                    radius: 35,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Indicators on the right
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(topData.length, (index) {
              final label = topData[index].key;
              final color = colors[index % colors.length];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _HorizontalBarChart extends StatelessWidget {
  final List<String> days;
  final List<int> values; // bar values
  final List<String> labels; // like "3/5", "2/4", etc.

  const _HorizontalBarChart({
    required this.days,
    required this.values,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = values.reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Top Row with Two Colored Dots
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                // Red Container + Label
                Row(
                  children: [
                    Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(color: const Color(0xFFC8060A)),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Completed',
                      style: TextStyle(
                        color:const Color(0xFFC8060A),
                        fontSize: 13,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                // Gray Container + Label
                Row(
                  children: [
                    Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(color: const Color(0xFF545454)),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Pending',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bar Chart Rows
          ...List.generate(days.length, (index) {
            final day = days[index];
            final value = values[index];
            final label = labels[index];

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  // Day
                  SizedBox(
                    width: 60,
                    child: Text(
                      day,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Urbanist',
                      ),
                    ),
                  ),

                  // Bar (horizontal)
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          height: 23,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A3A3C),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: value / maxValue,
                          child: Container(
                            height: 23,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF5E5E), Color(0xFFD32F2F)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Label (e.g., 3/5)
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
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
  required String subtitle2,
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
          Text(
            subtitle2,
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
  required String subtitle2,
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
          Text(
            subtitle2,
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


