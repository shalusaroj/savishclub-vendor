import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final double totalReceive;
  final double totalDue;

  SummaryCard({required this.totalReceive, required this.totalDue});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 8, right: 8, top: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          BalanceColumn(
            title: 'You Will Give',
            amount: '₹ ${totalDue.toStringAsFixed(2)}',
            amountColor: Colors.red,
          ),
          Container(height: 45, width: 2, color:Color(0xFFFEEB89) ),
          BalanceColumn(
            title: 'You Will Get',
              amount: '₹ ${totalReceive.toStringAsFixed(2)}',
              amountColor: Colors.green,
          ),
        ],
      ),
    );
  }
}


class BalanceColumn extends StatelessWidget {
  final String title;
  final String amount;
  final Color amountColor;

  BalanceColumn({required this.title, required this.amount, required this.amountColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: TextStyle(
          color: const Color(0xFFE6E6E6) /* white */,
          fontSize: 16,
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w600,
        ),),
        SizedBox(height: 5),
        Text(amount, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: amountColor)),
      ],
    );
  }
}
