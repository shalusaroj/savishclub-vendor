import 'package:flutter/material.dart';

class LanguageOptionWidget extends StatelessWidget {
  final String languageCode;
  final Map<String, String> languageDetails;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;

  const LanguageOptionWidget({
    Key? key,
    required this.languageCode,
    required this.languageDetails,
    required this.isSelected,
    required this.onTap,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFFEC8A)
                : const Color(0xFF3A3A3C),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: languageCode,
              groupValue: isSelected ? languageCode : null,
              onChanged: (_) => onTap(),
              activeColor: const Color(0xFFFFEC8A),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageDetails['displayText']!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  languageDetails['language']!,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const Spacer(),
            Icon(icon, color: Color(0xFFFFEC8A)), // Orange color
          ],
        ),
      ),
    );
  }
}
