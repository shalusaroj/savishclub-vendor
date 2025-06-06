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
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 146,
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 20),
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
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFFE6E6E6),
                            fontSize: 16,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (count != null)
                          Text(
                            '$count items',
                            style: const TextStyle(
                              color: Color(0xFF999999),
                              fontSize: 12.08,
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15,), // spacing before subtitle

              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 13,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),

              // 🆕 Display extraNote if provided
              if (extraNote != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    extraNote!,
                      style: TextStyle(
                        color: const Color(0xFF545454),
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ),

              // 🟢 Show the extra row with percentage and status only if the title is 'Documents'
              if (showExtra)
                Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer Circle with Grey Border
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Color(0xFF999999), // Grey border
                              width: 2,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Circular Progress Indicator with 10% progress
                              SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  value: 0.1, // 10% progress
                                  backgroundColor: Color(0xFF545454),
                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFEEB89)),
                                  strokeWidth: 4,
                                ),
                              ),
                              // Centered Percentage Text
                              Text(
                                percentage!,
                                style: const TextStyle(
                                  color: Color(0xFFFEEB89),
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // No need for additional background circle
                      ],
                    ),
                    const SizedBox(width: 6),
                    // Status Text
                    Text(
                      status!,
                      style: const TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }
}
