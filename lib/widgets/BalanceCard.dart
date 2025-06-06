import 'package:flutter/material.dart';

import 'coloors.dart';

class BalanceCard extends StatelessWidget {
  final String title;
  final String balance;
  final Widget? refundedIcon;
  final Widget? withdrawIcon;
  final String refundedLabel;
  final String withdrawLabel;

  const BalanceCard({
    Key? key,
    this.title = 'Total earned',
    this.balance = '',
    this.refundedIcon,
    this.withdrawIcon,
    this.refundedLabel = 'Total\nrefunded',
    this.withdrawLabel = 'Eligible\nwithdraw',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250,
      padding: const EdgeInsets.only(
        top: 24.07,
        left: 32.09,
        right: 32.09,
        bottom: 15,
      ),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            Color(0xFF7C7E7E),
            AppColors.charcoalDark,
          ],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 0.5,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(16.05),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x5BD4AD55),
            blurRadius: 4,
            offset: Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section: Total earned
          Column(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                balance,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFE6E6E6),
                  fontSize: 35,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Bottom section: Refunded & Withdraw
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _BalanceItem(
                icon: refundedIcon ??
                    const Text(
                      'REF',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                label: refundedLabel,
              ),
              _BalanceItem(
                icon: withdrawIcon ??
                    const Text(
                      'WD',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                label: withdrawLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  final Widget? icon;
  final String label;

  const _BalanceItem({
    Key? key,
    this.icon,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        icon ??
            const Text(
              '-',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFE6E6E6),
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
