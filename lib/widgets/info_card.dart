import 'package:flutter/material.dart';
import 'coloors.dart';

class InfoCard extends StatelessWidget {
  final String title;
  final int? count;
  final String imagePath;
  final String? percentage;
  final String? status;
  final String? subtitle;
  final String? extraNote;
  final VoidCallback onTap;

  const InfoCard({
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

  bool get showExtra => title == 'Documents' && percentage != null && status != null;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 6.0,right: 6,top: 5,bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,

                        children: [
                          Text(
                            title,
                            style:  TextStyle(
                              color: Color(0xFFFEEB89),
                              fontSize: 14,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (count != null)
                            Text(
                              '$count items',
                              style: const TextStyle(
                                color: Color(0xFF999999),
                                fontSize: 12,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),

              // Modified section: subtitle and extraNote are now in a Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: Row(
                  children: [
                    if (subtitle != null)
                      Flexible(
                        child: Text(
                          subtitle!,
                          style: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 10,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (subtitle != null && extraNote != null)
                      const SizedBox(width: 8), // Spacer between the two if both exist
                    if (extraNote != null)
                      Flexible(
                        child: Text(
                          extraNote!,
                          style:  TextStyle(
                            color: AppColors.yellowHead,
                            fontSize: 13,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              if (showExtra)
                Padding(
                  padding: const EdgeInsets.only(left: 3.0,right: 3),
                  child: Row(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 35,
                            height: 25,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _borderColor,
                                width: 1,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 25,
                                  height: 25,
                                  child: CircularProgressIndicator(
                                    value: _progressValue,
                                    backgroundColor: const Color(0xFF545454),
                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFEEB89)),
                                    strokeWidth: 2,
                                  ),
                                ),
                                Text(
                                  percentage!,
                                  style: const TextStyle(
                                    color: Color(0xFFFEEB89),
                                    fontSize: 10,
                                    fontFamily: 'Urbanist',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status!,
                        style: const TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 12,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 45,
                    height: 25,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.fill,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}