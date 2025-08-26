import 'package:flutter/material.dart';
import 'coloors.dart';

class InfoCardSupport extends StatelessWidget {
  final String title;
  final int? count;
  final String imagePath;
  final String? percentage;
  final String? status;
  final String? subtitle;
  final String? extraNote;
  final VoidCallback onTap;

  const InfoCardSupport({
    Key? key,
    required this.title,
    this.count,
    required this.imagePath,
    this.percentage,
    this.status,
    this.subtitle,
    this.extraNote,
    required this.onTap,
  }) : super(key: key);

  bool get showExtra =>
      title == 'Documents' && percentage != null && status != null;

  @override
  Widget build(BuildContext context) {
    // 👇 Dynamic progress and border color logic
    double _progressValue = 0.0;
    Color _borderColor = Colors.grey;

    if (percentage != null) {
      String cleaned = percentage!.replaceAll('%', '');
      double parsed = double.tryParse(cleaned) ?? 0;
      _progressValue = parsed / 100;

      if (parsed <= 30) {
        _borderColor = Colors.red;
      } else if (parsed <= 70) {
        _borderColor = Colors.orange;
      } else {
        _borderColor = const Color(0xFFFEEB89); // Light yellow/green
      }
    }

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 65,
          margin: const EdgeInsets.all(6),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // 🔹 Clip content so child never flows outside
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                // Title aligned left
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title.replaceAll(" ", "\n"),
                      style: const TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),

                Align(
                  alignment: Alignment.bottomRight, // 👈 ab neeche chipkega
                  child: ClipPath(
                    clipper: BottomLeftQuarterClipper(), // 👈 bottom left ke liye naya clipper
                    child: Container(
                      width: 58,
                      height: 65,
                      decoration: const BoxDecoration(
                        color: Color(0x5BD4AD55),
                        border: Border(
                          right: BorderSide(width: 0.4, color: Color(0xFFB27B2B)),
                          top: BorderSide(width: 0.4, color: Color(0xFFB27B2B)), // 👈 bottom→top border
                        ),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        )
      ),
    );
  }
}

class BottomLeftQuarterClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    // Start from bottom-right
    path.moveTo(size.width, size.height);

    // Line to bottom-left
    path.lineTo(0, size.height);

    // Quarter circle from bottom-left → top-right
    path.arcToPoint(
      Offset(size.width, 0),
      radius: Radius.circular(size.width),
      clockwise: true,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}



