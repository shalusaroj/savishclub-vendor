import 'package:flutter/material.dart';

import 'coloors.dart';

class StepProgressBar extends StatelessWidget {
  final int currentStep; // from 0 to 4

  const StepProgressBar({Key? key, required this.currentStep})
      : assert(currentStep >= 0 && currentStep <= 4),
        super(key: key);

  @override
  Widget build(BuildContext context) {


    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        if (index % 2 == 0) {
          int dotIndex = index ~/ 2;
          bool isActive = dotIndex < currentStep;

          return Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isActive ? AppColors.progressgradient : null,
              color: isActive ? null : Color(0xFF999999),
            ),
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color:Color(0xFF999999),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        } else {
          int lineIndex = (index - 1) ~/ 2;
          bool isLineActive = lineIndex < currentStep - 1;

          return Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: isLineActive ? AppColors.progressgradient : null,
                color: isLineActive ? null : Color(0xFF999999),
              ),
            ),
          );
        }
      }),
    );
  }
}
