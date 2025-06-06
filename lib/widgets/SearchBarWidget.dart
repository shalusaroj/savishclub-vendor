import 'package:flutter/material.dart';

import 'coloors.dart';
class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClear;

  SearchBarWidget({required this.controller, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      decoration: ShapeDecoration(
        color: AppColors.charcoal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(41),
        ),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Search Contact',
          labelStyle: TextStyle(color: Colors.white70),
          prefixIcon: Icon(Icons.search, color: Colors.white70),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.cancel, color: Colors.grey),
            onPressed: () {
              controller.clear();
              onClear();
            },
          )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
        onChanged: (value) => onClear(),
      ),
    );
  }
}
