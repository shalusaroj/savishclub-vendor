import 'package:flutter/material.dart';
import 'coloors.dart';

class TransactionTile extends StatelessWidget {
  final dynamic transaction;
  final double balance;
  final double columnWidth;
  final Function() onTap;
  final String Function(String) formatDateTime;

  const TransactionTile({
    required this.transaction,
    required this.balance,
    required this.columnWidth,
    required this.onTap,
    required this.formatDateTime,
  });

  @override
  Widget build(BuildContext context) {
    final String transactionType = transaction['transaction_type']?.toString() ?? '';
    final bool isPaid = transactionType == 'paid';
    final String amount = transaction['amount']?.toString() ?? '0';
    final String transactionDateTime = transaction['transaction_datetime']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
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
              side: const BorderSide(
                width: 0.50,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Entry Date & Balance
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatDateTime(transactionDateTime),
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFD082),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        "Bal: ₹ $balance",
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w300,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // YOU GAVE (Green)

              !isPaid
                  ? Text(
                    "₹$amount",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  )
                  : const SizedBox(height: 40),


              // YOU GOT (Red)
              SizedBox(
                width: columnWidth,

                child: isPaid
                    ? Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment(0.00, 0.50),
                      end: Alignment(1.00, 0.50),
                      colors: [
                        Color(0xFFB27B2B),
                        Color(0xFFFFEC8A),
                        Color(0xFFB37C2C),
                      ],
                    ),
                  ),

                  child: Text(
                        "₹$amount",
                        style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff8f0529),
                                      ),
                                    ),
                    )
                    : const SizedBox(height: 40),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
