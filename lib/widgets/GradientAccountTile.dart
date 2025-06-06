import 'package:flutter/material.dart';

class GradientAccountTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const GradientAccountTile({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2C2C2E), // charcoal
              Color(0xFF1C1C1E), // charcoalDark
            ],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const SizedBox(width: 20),
                Icon(icon, size: 28, color: Color(0xFF999999),),
                const SizedBox(width: 22),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF999999),
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(right: 20),
              child: Icon(
                Icons.arrow_forward_ios_outlined,
                size: 20,
                color: Color(0xFF999999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}