import 'package:flutter/material.dart';
import 'coloors.dart';

class ListTab extends StatelessWidget {
  final TabController tabController;
  final List<String> tabs;
  final ValueChanged<String>? onTabChanged; // <--- NEW

  const ListTab({
    super.key,
    required this.tabController,
    required this.tabs,
    this.onTabChanged, // <--- NEW
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tabController,
      builder: (context, _) {
        return Container(
          width: double.infinity,
          height: 55,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          padding: const EdgeInsets.all(4),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [AppColors.charcoal, AppColors.charcoalDark],
            ),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 0.5, color: Color(0x5BD4AD55)),
              borderRadius: BorderRadius.circular(45),
            ),
          ),
          child: Row(
            children: List.generate(tabs.length, (index) {
              final bool isSelected = tabController.index == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    tabController.animateTo(index);
                    if (onTabChanged != null) {
                      onTabChanged!(tabs[index]); // Notify parent of tab change
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tabs[index],
                        style: TextStyle(
                          color: isSelected ? const Color(0xFFB27B2B) : Colors.grey,
                          fontSize: 16,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 3,
                        width: isSelected ? 80 : 0,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB27B2B),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
