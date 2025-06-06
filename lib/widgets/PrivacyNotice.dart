import 'package:flutter/material.dart';


class PrivacyNotice extends StatelessWidget {
  final String partyName; // Accept partyName as a parameter

  const PrivacyNotice({required this.partyName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment(0.50, -1.64),
                end: Alignment(0.50, 1.00),
                colors: [
                  Colors.white.withAlpha(153),
                  const Color(0x19676767),
                ],
              ),
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  width: 0.5,
                  color: const Color(0x5BD4AD55),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.privacy_tip, color: Color(0xFFB27B2B), size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Only you and $partyName can see these entries", // Use the passed partyName here
                    style: TextStyle(
                      color: const Color(0xFF999999) /* light-grey */,
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
