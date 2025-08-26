import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class StaffDetailScreen extends StatefulWidget {
  final Map<String, String> staff;

  const StaffDetailScreen({Key? key, required this.staff}) : super(key: key);

  @override
  State<StaffDetailScreen> createState() => _StaffDetailScreenState();
}

class _StaffDetailScreenState extends State<StaffDetailScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, String> attendance = {};

  /// ✅ Attendance color mapping
  Color _getAttendanceColor(DateTime date) {
    final today = DateTime.now();
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedToday = DateTime(today.year, today.month, today.day);

    // Agar manually mark kiya hai
    String? status = attendance[normalizedDate];
    if (status != null) {
      switch (status) {
        case "Present":
          return const Color(0xFF03B60C);
        case "Absent":
          return const Color(0xFFEA0003);
        case "Half Day":
          return const Color(0xFFFFCC00);
        case "Late":
          return Colors.orangeAccent;
      }
    }

    // Default Logic
    if (normalizedDate.isBefore(normalizedToday) ||
        normalizedDate.isAtSameMomentAs(normalizedToday)) {
      return const Color(0xFF03B60C); // Past aur Today = Green by default
    }

    return Colors.transparent; // Future = Blank
  }

  /// ✅ Attendance mark karna
  void _markAttendance(DateTime date) async {
    final today = DateTime.now();
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedToday = DateTime(today.year, today.month, today.day);

    // Future dates pe attendance mark na ho
    if (normalizedDate.isAfter(normalizedToday)) {
      return;
    }

    String? selected = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFB27B2B), width: 1.5),
        ),
        title: Text(
          "Update Attendance\nfor ${date.day} ${_monthName(date.month)}",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFFEEB89),
            fontSize: 20,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _attendanceOption(
              label: "Present",
              color: const Color(0xFF03B60C),
              onTap: () => Navigator.pop(context, "Present"),
            ),
            const SizedBox(height: 10),
            _attendanceOption(
              label: "Absent",
              color: const Color(0xFFEA0003),
              onTap: () => Navigator.pop(context, "Absent"),
            ),
            const SizedBox(height: 10),
            _attendanceOption(
              label: "Half Day",
              color: const Color(0xFFFFCC00),
              textColor: Colors.white,
              onTap: () => Navigator.pop(context, "Half Day"),
            ),
            const SizedBox(height: 10),
            _attendanceOption(
              label: "Late",
              color: Colors.orangeAccent,
              onTap: () => Navigator.pop(context, "Late"),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        attendance[normalizedDate] = selected;
      });
    }
  }

  /// ✅ Reusable option container
  Widget _attendanceOption({
    required String label,
    required Color color,
    required VoidCallback onTap,
    Color textColor = Colors.white,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: double.infinity,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// ✅ Month helper
  String _monthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final staff = widget.staff;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          staff["name"]!,
          style: const TextStyle(color: Color(0xFFFEEB89)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFFEEB89)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),

              /// ✅ Profile
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundImage:
                      AssetImage("assets/images/travelportal.png"),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      staff["name"]!,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      staff["email"]!,
                      style:
                      const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      staff["role"]!,
                      style: const TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Divider(thickness: 3, color: Color(0x5BA57100)),
              const SizedBox(height: 10),

              const Center(
                child: Text(
                  "Attendance Record",
                  style: TextStyle(
                    color: Color(0xFFFEEB89),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// ✅ Calendar
              Container(
                width: double.infinity,
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(0.54, -3.73),
                    end: const Alignment(0.50, 1.00),
                    colors: [
                      Colors.white.withOpacity(0.60),
                      const Color(0x19676767),
                    ],
                  ),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 0.50,
                      color: Color(0x5BD4AD55),
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => false,
                    calendarFormat: _calendarFormat,
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                      _markAttendance(selectedDay);
                    },
                    onFormatChanged: (format) {
                      setState(() {
                        _calendarFormat = format;
                      });
                    },
                    onPageChanged: (focusedDay) {
                      _focusedDay = focusedDay;
                    },

                    /// ✅ Calendar Styles
                    calendarStyle: const CalendarStyle(
                      outsideDaysVisible: false,
                      selectedDecoration:
                      BoxDecoration(color: Colors.transparent),
                      selectedTextStyle: TextStyle(color: Colors.white),
                      defaultTextStyle:
                      TextStyle(color: Colors.white, fontSize: 14),
                      weekendTextStyle:
                      TextStyle(color: Colors.white, fontSize: 14),
                      outsideTextStyle:
                      TextStyle(color: Colors.white54, fontSize: 14),
                    ),
                    daysOfWeekStyle: const DaysOfWeekStyle(
                      weekdayStyle:
                      TextStyle(color: Colors.white, fontSize: 14),
                      weekendStyle:
                      TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    headerStyle: const HeaderStyle(
                      titleTextStyle:
                      TextStyle(color: Colors.white, fontSize: 18),
                      formatButtonTextStyle:
                      TextStyle(color: Colors.white),
                      formatButtonDecoration:
                      BoxDecoration(color: Colors.transparent),
                      leftChevronIcon:
                      Icon(Icons.chevron_left, color: Colors.white),
                      rightChevronIcon:
                      Icon(Icons.chevron_right, color: Colors.white),
                      titleCentered: true,
                    ),

                    /// ✅ Calendar cell builders
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, date, _) {
                        Color color = _getAttendanceColor(date);
                        return Container(
                          width: 43.35,
                          height: 24.50,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3.77),
                          ),
                          child: Center(
                            child: Text(
                              "${date.day}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      },
                      todayBuilder: (context, date, _) {
                        Color color = _getAttendanceColor(date);
                        return Container(
                          width: 43.35,
                          height: 24.50,
                          decoration: BoxDecoration(
                            color: color,
                            border: Border.all(
                              color: Colors.yellow,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(3.77),
                          ),
                          child: Center(
                            child: Text(
                              "${date.day}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      },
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
