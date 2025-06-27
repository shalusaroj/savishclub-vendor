import 'package:flutter/material.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';

class EmptyStateWidget extends StatelessWidget {
  final String imagePath;
  final String message;

  EmptyStateWidget({required this.imagePath, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(imagePath, height: 170, width: 180),
          SizedBox(height: 4,),
          Center(
              child: Text(message, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color:AppColors.yellowHead))),
        ],
      ),
    );
  }
}
