import 'package:flutter/material.dart';

class SettingsCardList extends StatelessWidget {
  final List<SettingsItem> items;

  const SettingsCardList({Key? key, required this.items}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF303030),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left image or fallback
                      item.leading ??
                          Image.asset(
                            'assets/images/default_icon.png',
                            width: 24,
                            height: 24,
                            fit: BoxFit.cover,
                          ),

                      const SizedBox(width: 16),

                      // Title
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 16,
                            fontFamily: 'Urbanist',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // Right arrow icon
                       Transform.rotate(
                        angle: 3.14,
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (index != items.length - 1)
                const Divider(
                  color: Color(0x5BD4AD55),
                  thickness: 0.8,
                  indent: 16,
                  endIndent: 16,
                ),
            ],
          );
        }),
      ),
    );
  }
}

class SettingsItem {
  final String title;
  final VoidCallback onTap;
  final Widget? leading; // Can be an image

  SettingsItem({
    required this.title,
    required this.onTap,
    this.leading,
  });
}
