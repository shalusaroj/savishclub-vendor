import 'package:flutter/material.dart';
import 'coloors.dart';

class FilterButtonWidget extends StatelessWidget {
  final VoidCallback? onPressed; // ❌ Not required anymore

  const FilterButtonWidget({Key? key, this.onPressed}) : super(key: key); // ✅ Removed required

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            Colors.white.withAlpha(153),
            const Color(0x19676767),
          ],
        ),
        shape: const OvalBorder(
          side: BorderSide(
            width: 0.40,
            color: Color(0x5BD4AD55),
          ),
        ),
      ),
      child: Center(
        child: Icon(
          Icons.filter_list_outlined,
          color: AppColors.yellowHead,
          size: 24,
        ),
      ),
    );
  }
}
