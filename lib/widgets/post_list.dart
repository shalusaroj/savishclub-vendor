import 'package:flutter/material.dart';

class PostList extends StatelessWidget {
  final String username;
  final String description;
  final String imageUrl;

  const PostList({
    super.key,
    required this.username,
    required this.description,
    required this.imageUrl,
  });

  Widget _buildDot() {
    return Container(
      width: 5,
      height: 5,
      decoration: const ShapeDecoration(
        color: Color(0xFFE6E6E6),
        shape: OvalBorder(),
      ),
    );
  }

  Widget _buildGoldCircle() {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFB27B2B), Color(0xFFFFEC8A), Color(0xFFB37C2C)],
        ),
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top blurred container
        Container(
          width: 343,
          height: 291,
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [Colors.white.withAlpha(153), const Color(0x19676767)],
            ),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 1, color: Color(0x5BD4AD55)),
              borderRadius: BorderRadius.circular(23),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Profile circle
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFFD9D9D9),
        ),

        const SizedBox(height: 8),

        // Username
        Text(
          username,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        // 3 vertical dots
        SizedBox(
          width: 5,
          height: 19,
          child: Column(
            children: [
              _buildDot(),
              const SizedBox(height: 2),
              _buildDot(),
              const SizedBox(height: 2),
              _buildDot(),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Gold circle icons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildGoldCircle(),
            const SizedBox(width: 8),
            _buildGoldCircle(),
          ],
        ),

        const SizedBox(height: 12),

        // Description
        SizedBox(
          width: 341,
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Description: ',
                  style: TextStyle(
                    color: Color(0xFFE6E6E6),
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: description,
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Image
        Container(
          width: 343,
          height: 291,
          decoration: ShapeDecoration(
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
      ],
    );
  }
}
