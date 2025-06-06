import 'package:flutter/material.dart';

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
        ? Image.network(imageUrl!, fit: BoxFit.cover, width: double.infinity, height: 200)
        : const Image(
      image: AssetImage("assets/images/auth_wel.png"),
      fit: BoxFit.cover,
      width: double.infinity,
      height: 200,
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
