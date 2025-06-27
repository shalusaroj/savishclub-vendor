import 'package:flutter/material.dart';

import 'coloors.dart';

class CustomImageWidget extends StatelessWidget {
  final String? imageUrl;
  final VoidCallback? onCancel;

  const CustomImageWidget({
    Key? key,
    this.imageUrl,
    this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final imageWidget = imageUrl != null
        ? Image.network(imageUrl!, fit: BoxFit.contain, width: double.infinity, height: 200)
        :   Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.transparent, // You can change this to a specific background if needed
        border: Border.all(
          color: AppColors.yellowHead, // Border color
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(16), // Border radius
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/pickimg.png',
            width: 30,
            height: 30,
            color: const Color(0xFF999999),
          ),
          SizedBox(height: 4,),
          Text(
            'Upload Your Image',
            style: const TextStyle(
              color: Color(0xFF999999),
              fontSize: 14,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),

          ),
        ],
      ),
    );


    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: imageWidget,
        ),
        if (imageUrl != null)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: onCancel,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(6),
                child: const Icon(
                  Icons.cancel,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
