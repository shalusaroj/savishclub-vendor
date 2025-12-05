import 'package:flutter/material.dart';

import 'coloors.dart';

class BalanceOverviewCard extends StatelessWidget {
  final Future<List<double>> balanceFuture;

  const BalanceOverviewCard({required this.balanceFuture});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,          ],
        ),
        shape: RoundedRectangleBorder(
          side: BorderSide(
            width: 0.50,
            color: const Color(0x5BD4AD55) /* stroke */,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 15.0,right: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FutureBuilder<List<double>>(
              future: balanceFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return  CircularProgressIndicator(color: AppColors.yellowHead,);
                double totalBalance = snapshot.data![0];
                return Text(
                  totalBalance < 0 ? "You Will Get" : "You Will Give",
                  style: const TextStyle(
                    color: const Color(0xFF999999) /* light-grey */,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                );
              },
            ),
            FutureBuilder<List<double>>(
              future: balanceFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return  CircularProgressIndicator(color: AppColors.yellowHead);
                double totalBalance = snapshot.data![0];
                return Text(
                  "₹${totalBalance.abs()}",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: totalBalance < 0 ? Colors.green : Colors.red,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
