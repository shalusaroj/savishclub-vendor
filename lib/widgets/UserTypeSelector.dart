import 'package:flutter/material.dart';

class UserTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onChanged;

  const UserTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final horizontalPadding = mediaQuery.size.width * 0.03; // 3% of screen width
    final verticalPadding = mediaQuery.size.height * 0.007; // 0.7% of screen height

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Who are they?",
            style: TextStyle(
              color: const Color(0xFFE6E6E6), // white
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              Radio<String>(
                value: "CUSTOMER",
                groupValue: selectedType,
                onChanged: (value) {
                  if (value != null) onChanged(value);
                },
                activeColor: Color(0xFFB27B2B), // Gold
                fillColor: MaterialStateProperty.all(Color(0xFFB27B2B)),
              ),
              Text(
                "Customer",
                style: TextStyle(
                  color: const Color(0xFFE6E6E6),
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
              Radio<String>(
                value: "SUPPLIER",
                groupValue: selectedType,
                onChanged: (value) {
                  if (value != null) onChanged(value);
                },
                activeColor: Color(0xFFB27B2B), // Gold
                fillColor: MaterialStateProperty.all(Color(0xFFB27B2B)),
              ),
              Text(
                "Supplier",
                style: TextStyle(
                  color: const Color(0xFFE6E6E6),
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
