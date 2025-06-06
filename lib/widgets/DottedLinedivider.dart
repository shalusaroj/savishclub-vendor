import 'package:flutter/material.dart';

class DottedLine extends StatelessWidget {
  final double height;
  final Color color;
  final double dotSpacing;
  final double dotRadius;

  const DottedLine({
    super.key,
    this.height = 1,
    this.color = const Color(0xFFFEEB89),
    this.dotSpacing = 4,
    this.dotRadius = 2,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final count = (boxWidth / (dotSpacing + dotRadius * 2)).floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(count, (_) {
            return Container(
              width: dotRadius * 2,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(dotRadius),
              ),
            );
          }),
        );
      },
    );
  }
}
