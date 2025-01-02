import 'package:flutter/material.dart';
class LanguageOption extends StatelessWidget {
  final String language;
  final Locale locale;
  final VoidCallback onTap;

  const LanguageOption({
    required this.language,
    required this.locale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5, // Add shadow for better appearance
      child: ListTile(
        title: Text(
          language,
          style: TextStyle(fontSize: 18),
        ),
        trailing: Icon(Icons.arrow_forward), // Optional arrow icon
        onTap: onTap,
      ),
    );
  }
}