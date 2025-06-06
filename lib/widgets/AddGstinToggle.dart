import 'package:flutter/material.dart';

class AddGstinToggle extends StatelessWidget {
  final bool showGstin;
  final VoidCallback onToggle;

  const AddGstinToggle({
    required this.showGstin,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Row(
        children: [
          Icon(showGstin ? Icons.remove : Icons.add, color: Color(0xfc369bec)),
          SizedBox(width: 8),
          Text(
            "ADD GSTIN ADDRESS (OPTIONAL)",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xfc369bec)),
          ),
        ],
      ),
    );
  }
}
