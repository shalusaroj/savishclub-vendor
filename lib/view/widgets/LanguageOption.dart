import 'package:flutter/material.dart';

class LanguageOptionWidget extends StatelessWidget {
  final String languageCode;
  final Map<String, String> languageDetails;
  final bool isSelected;
  final VoidCallback onTap;

  const LanguageOptionWidget({
    Key? key,
    required this.languageCode,
    required this.languageDetails,
    required this.isSelected,
    required this.onTap,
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
            color: isSelected ? Colors.black : Colors.grey,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: languageCode,
              groupValue: isSelected ? languageCode : null,
              onChanged: (_) => onTap(),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageDetails['displayText']!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  languageDetails['language']!,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const Spacer(),
            const Icon(Icons.language),
          ],
        ),
      ),
    );
  }
}
