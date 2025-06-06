import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/LegalSupportForm.dart';

import 'coloors.dart';

class LegalSupportBottomBar extends StatelessWidget {
  const LegalSupportBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 18),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.50, -1.64),
          end: const Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x3F000000),
            blurRadius: 4,
            offset: Offset(0, -2),
            spreadRadius: 0,
          )
        ],
      ),
      child: Center(
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LegalSupportForm()),
            );
          },
          child: Container(
            width: 344,
            height: 49,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
              ),
              borderRadius: BorderRadius.circular(80),
            ),
            alignment: Alignment.center,
            child: Text(
              'Create query',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF545454),
                fontSize: 16,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

}
