import 'package:flutter/material.dart';

class EmployeeTableWidget extends StatelessWidget {
  const EmployeeTableWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF303030),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Horizontal Scrollable Table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(const Color(0xFF303030)),
              dataRowColor: MaterialStateProperty.all(const Color(0xFF3A3A3A)),
              dividerThickness: 0.6,
              headingTextStyle: const TextStyle(
                color: Color(0xFFFEEB89),
                fontWeight: FontWeight.w600,
                fontSize: 12,
                fontFamily: 'Urbanist',
              ),
              dataTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'Urbanist',
              ),
              columns: const [
                DataColumn(label: Text('Employee Name')),
                DataColumn(label: Text('Total working days')),
                DataColumn(label: Text('Present days')),
                DataColumn(label: Text('Absent days')),
                DataColumn(label: Text('Late arrival')),
                DataColumn(label: Text('Half days')),      // 🔹 Added
                DataColumn(label: Text('Overtime (hrs)')), // 🔹 Added
              ],
              rows: const [
                DataRow(cells: [
                  DataCell(Text('Harshit arora')),
                  DataCell(Text('26')),
                  DataCell(Text('25')),
                  DataCell(Text('1')),
                  DataCell(Text('1')),
                  DataCell(Text('0')),  // Half days
                  DataCell(Text('5')),  // Overtime
                ]),
                DataRow(cells: [
                  DataCell(Text('Gaurav Sharma')),
                  DataCell(Text('26')),
                  DataCell(Text('17')),
                  DataCell(Text('9')),
                  DataCell(Text('2')),
                  DataCell(Text('1')),  // Half days
                  DataCell(Text('2')),  // Overtime
                ]),
                DataRow(cells: [
                  DataCell(Text('Abhinav sharma')),
                  DataCell(Text('26')),
                  DataCell(Text('20')),
                  DataCell(Text('6')),
                  DataCell(Text('3')),
                  DataCell(Text('2')),  // Half days
                  DataCell(Text('0')),  // Overtime
                ]),
              ],
            ),
          ),

          // Show more button
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 6, bottom: 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  // Navigate or load more logic
                },
                child: const Text(
                  "Show more",
                  style: TextStyle(
                    color: Color(0xFFD4AF37), // golden
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Urbanist',
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
