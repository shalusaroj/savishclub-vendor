import 'package:flutter/material.dart';
import '../../widgets/EmployeeTableWidget.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/draft.dart';

class EmployeeanaliysReport extends StatefulWidget {
  const EmployeeanaliysReport({Key? key}) : super(key: key);

  @override
  State<EmployeeanaliysReport> createState() => _AnaylisreportScreenState();
}

class _AnaylisreportScreenState extends State<EmployeeanaliysReport> {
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
                    color: Color(0xFFB27B2B),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Select a time range to export the\nAnalysis data',
                  style: TextStyle(
                    color: const Color(0xFFE6E6E6),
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
                      Navigator.of(context).pop();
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
                            Navigator.of(context).pop();
                          },
                          visualDensity:
                          const VisualDensity(horizontal: -4, vertical: -4),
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

  Widget _buildSalaryCard({
    required String name,
    required String baseSalary,
    required String deduction,
    required String overtimeBonus,
    required String finalSalary,
    required bool overtimeChecked,
  }) {
    double screenWidth = MediaQuery.of(context).size.width;
    double cardWidth = (screenWidth - 56) /
        2; // 👈 Adjust based on padding + spacing

    return Container(
      width: cardWidth, // 👈 Responsive width
      decoration: ShapeDecoration(
        color: const Color(0xFF303030),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: Color(0xFFFEEB89),
                fontSize: 13,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Base Salary: $baseSalary',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '– Absence/Half-Day Deductions:\n$deduction',
              style: const TextStyle(
                color: Color(0xFFB20407),
                fontSize: 10,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Theme(
                  data: Theme.of(context).copyWith(
                    unselectedWidgetColor: Colors.white,
                  ),
                  child: Checkbox(
                    value: overtimeChecked,
                    onChanged: (value) {
                      // handle toggle
                    },
                    activeColor: const Color(0xFF03B60C),
                    checkColor: Colors.white,
                  ),
                ),
                Flexible(
                  child: Text(
                    '+ Overtime Bonus: $overtimeBonus',
                    style: const TextStyle(
                      color: Color(0xFF03B60C),
                      fontSize: 10,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(
              thickness: 1.0,
              color: Color(0xFFB37C2C),
            ),
            Text(
              'Final Salary : $finalSalary',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
                  const BackButtonWidget(),
                  const Text(
                    'Employee work \nanalysis report',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showExportDialog(context),
                    child: const DraftButtonWidget(),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // =================== Overall Attendance Card ===================
              Container(
                width: double.infinity,
                decoration: ShapeDecoration(
                  color: const Color(0xFF303030),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 1,
                      color: Color(0x5BD4AD55),
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Overall Attendance',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Row -> Total Present + 70/78 + Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total present',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Text(
                            '70/78',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            width: 78,
                            height: 23,
                            alignment: Alignment.center,
                            decoration: ShapeDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFFB27B2B),
                                  Color(0xFFD4AF37),
                                  Color(0xFFB27B2B),
                                ],
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: const Text(
                              'View more',
                              style: TextStyle(
                                color: Color(0xFF303030),
                                fontSize: 10,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Gradient Progress Bar
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            double progress = 70 / 78;
                            return Stack(
                              children: [
                                Container(
                                  width: constraints.maxWidth * progress,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFFB27B2B),
                                        Color(0xFFD4AF37),
                                        Color(0xFFB27B2B),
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
                      const SizedBox(height: 10),

                      const Text(
                        'Rate for the shop in August 2025',
                        style: TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 11,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 17),

              // =================== Best Employee Cards ===================
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: ShapeDecoration(
                        color: const Color(0xFF303030),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Best employee',
                                  style: TextStyle(
                                    color: Color(0xFFFEEB89),
                                    fontSize: 12,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Container(
                                  height: 23,
                                  alignment: Alignment.center,
                                  decoration: ShapeDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFFB27B2B),
                                        Color(0xFFD4AF37),
                                        Color(0xFFB27B2B),
                                      ],
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Text(
                                      'Aug 2025',
                                      style: TextStyle(
                                        color: Color(0xFF303030),
                                        fontSize: 10,
                                        fontFamily: 'Urbanist',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: const [
                                Icon(Icons.emoji_events,
                                    color: Color(0xFFB37C2C)),
                                SizedBox(width: 5),
                                Text(
                                  'Meena',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '25/26 present, 0 late',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      decoration: ShapeDecoration(
                        color: const Color(0xFF303030),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Best employee',
                                  style: TextStyle(
                                    color: Color(0xFFFEEB89),
                                    fontSize: 12,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Container(
                                  height: 23,
                                  alignment: Alignment.center,
                                  decoration: ShapeDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFFB27B2B),
                                        Color(0xFFD4AF37),
                                        Color(0xFFB27B2B),
                                      ],
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Text(
                                      'Aug 2025',
                                      style: TextStyle(
                                        color: Color(0xFF303030),
                                        fontSize: 10,
                                        fontFamily: 'Urbanist',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: const [
                                Icon(Icons.emoji_events,
                                    color: Color(0xFFB37C2C)),
                                SizedBox(width: 5),
                                Text(
                                  'Ramesh',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '24/26 present, 1 late',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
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
              const SizedBox(height: 40),

              EmployeeTableWidget(),
              const SizedBox(height: 20),

              const Text(
                'Salary Calculation (Attendance-Based)',
                style: TextStyle(
                  color: Color(0xFFFEEB89),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              // =================== Salary Cards ===================
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildSalaryCard(
                    name: "Harshit Arora",
                    baseSalary: "₹15,000",
                    deduction: "₹1,200",
                    overtimeBonus: "₹500",
                    finalSalary: "₹14,300",
                    overtimeChecked: true,
                  ),
                  _buildSalaryCard(
                    name: "Gaurav Sharma",
                    baseSalary: "₹12,000",
                    deduction: "₹800",
                    overtimeBonus: "₹300",
                    finalSalary: "₹11,500",
                    overtimeChecked: false,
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
