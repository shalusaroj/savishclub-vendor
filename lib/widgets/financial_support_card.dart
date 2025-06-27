import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/Finacial_Chat_screen.dart';
import 'ChatWithSupportButton.dart';
import 'coloors.dart';

class FinancialSupportCard extends StatelessWidget {
  final dynamic query;

  const FinancialSupportCard({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    Color _getStatusColor(String status) {
      switch (status.toLowerCase()) {
        case 'approved':
          return Colors.green;
        case 'rejected':
          return Colors.red;
        case 'in progress':
          return Colors.blue;
        case 'pending':
          return const Color(0xFFD4AD55);
        default:
          return Colors.grey; // fallback color for unknown/missing status
      }
    }

    // Safely get status
    final rawStatus = query["status"];
    final status = (rawStatus == null || rawStatus.toString().trim().isEmpty)
        ? "No Status"
        : rawStatus.toString();
    final statusColor = _getStatusColor(status);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                query["support_type"] ?? "No Title",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 1,
                          color: statusColor,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    "${query["created_at"] ?? "N/A"}",
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 12,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: "Description: ",
                      style: TextStyle(
                        color: Color(0xFFE6E6E6),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: query["description"] ?? "No Description",
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ChatWithSupportButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          FinacialChatScreen(supportId: query["id"]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
