import 'package:flutter/material.dart';
import 'coloors.dart';

class MorebuttonWidget extends StatelessWidget {
  final void Function(String)? onSelected;

  const MorebuttonWidget({super.key, this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        cardColor: Colors.black, // Black background for popup menu
        iconTheme: const IconThemeData(color: Colors.white),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white), // Ensures white text
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: Colors.black, // Apply here too for newer Flutter versions
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      child: PopupMenuButton<String>(
        onSelected: onSelected,
        offset: const Offset(0, 50),
        tooltip: 'More Options',
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: 'share_qr',
            child: Text(
              'Share QR & Catalog',
              style: TextStyle(color: Colors.white), // White text
            ),
          ),
          PopupMenuItem(
            value: 'export',
            child: Text(
              'Export to PDF',
              style: TextStyle(color: Colors.white), // White text
            ),
          ),
        ],
        icon: Container(
          width: 48,
          height: 48,
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [
                Colors.white.withAlpha(153),
                const Color(0x19676767),
              ],
            ),
            shape: const OvalBorder(
              side: BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55),
              ),
            ),
          ),
          child: Icon(
            Icons.more_vert,
            color: AppColors.yellowHead,
            size: 20,
          ),
        ),
      ),
    );
  }
}
