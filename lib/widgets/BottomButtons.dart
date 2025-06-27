import 'package:flutter/material.dart';

import '../view/screens/add_amount.dart';
import 'coloors.dart';

class BottomButtons extends StatelessWidget {
  final String partyName;
  final String userId; // ✅ Accept userId

  const BottomButtons({required this.partyName, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(12),
        topRight: Radius.circular(12),
      ),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              AppColors.charcoalDark,
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
        ),
        child: Row(
          children: [

            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => _navigateToNextScreen(context, "YOU GOT ₹"),
                child: Text(
                  "YOU GOT ₹",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => _navigateToNextScreen(context, "YOU GAVE ₹"),
                child: Text(
                  "YOU GAVE ₹",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

  }

  void _navigateToNextScreen(BuildContext context, String transactionType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAmountScreen(
          partyName: partyName, // ✅ Send extracted name
          transactionType: transactionType,
          userId: userId, // ✅ Send extracted user ID
        ),
      ),
    );
  }
}
