import 'package:flutter/material.dart';

import '../view/screens/TravalChat_screen.dart';
import 'ChatWithSupportButton.dart';
import 'coloors.dart';

class TravelBookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onTap;

  const TravelBookingCard({
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Helper to get color based on status
    Color _getStatusColor(String status) {
      switch (status.toLowerCase()) {
        case 'approved':
          return Colors.green;
        case 'pending':
          return Color(0xFFD4AD55); // golden
        case 'rejected':
          return Colors.red;
        default:
          return Colors.green;
      }
    }

    // Normalize status value
    final String statusText = (booking["status"]?.toString().trim().isEmpty ?? true)
        ? "No Status"
        : booking["status"];

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 8),
        padding: EdgeInsets.all(16),
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              const Color(0x19676767),
            ],
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 0.5,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Destination: ${booking['destination']}",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Guests: ${booking['guests']}, Rooms: ${booking['rooms']}",
                        style: TextStyle(
                          color: const Color(0xFFE6E6E6),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              width: 1,
                              color: _getStatusColor(statusText),
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: _getStatusColor(statusText),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Description: ${booking['description']}",
                    style: TextStyle(
                      color: const Color(0xFF999999),
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            Text(
                              "Check In",
                              style: TextStyle(
                                color: const Color(0xFF03B60C),
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${booking['checkin_date']}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              "Check Out",
                              style: TextStyle(
                                color: const Color(0xFFEA0003),
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${booking['checkout_date']}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF999999),
                                fontSize: 14,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  ChatWithSupportButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TravalchatScreen(
                            supportId: booking["id"],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}
