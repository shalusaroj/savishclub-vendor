import 'package:flutter/material.dart';

import '../view/screens/post_screen.dart';
import 'coloors.dart';

class CreatePostCard extends StatelessWidget {
  const CreatePostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 328,
      height: 289,
      padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 29),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.50, -1.64),
          end: const Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            const Color(0x19676767)],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 1,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x3FA39D9D),
            blurRadius: 26,
            offset: Offset(0, 0),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Create new post',
              style: TextStyle(
                color: Color(0xFFFEEB89),
                fontSize: 20,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 71,
              height: 71,
              decoration: const BoxDecoration(
                // You can add an image or icon here
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Opacity(
              opacity: 0.8,
              child: Text(
                'Upload photo and video here',
                style: TextStyle(
                  color: Color(0xFF646464),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PostScreen()), // Replace with your target screen
              );
            },
            child: Container(
              width: double.infinity,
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
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Create Your Post',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF545454),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}
