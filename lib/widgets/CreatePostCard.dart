import 'package:flutter/material.dart';

import '../view/screens/post_screen.dart';
import 'coloors.dart';

class CreatePostCard extends StatelessWidget {
  const CreatePostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 180,
          width: 180,
          child: Image.asset(
            "assets/images/Financial Strategy.png",
            fit: BoxFit.fill,
          ),
        ),
        SizedBox(height: 3,),
        Text("No Post Added Yet",
          style: TextStyle(
          color: AppColors.yellowHead,
          fontSize: 16,
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w500,
        ),)
      ],
    );
  }
}
