import 'package:flutter/material.dart';

import 'coloors.dart';

class ProductServiceTab extends StatefulWidget {
  final void Function(String selectedTab)? onTabChanged;

  const ProductServiceTab({super.key, this.onTabChanged});

  @override
  State<ProductServiceTab> createState() => _ProductServiceTabState();
}

class _ProductServiceTabState extends State<ProductServiceTab> {
  String selectedTab = 'Products';

  void _onSelect(String tab) {
    setState(() {
      selectedTab = tab;
    });
    if (widget.onTabChanged != null) {
      widget.onTabChanged!(tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 55,
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.50, -1.64),
          end: const Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 0.5, color: Color(0x5BD4AD55)),
          borderRadius: BorderRadius.circular(45),
        ),
      ),
      child: Row(
        children: [
          _buildTab('Products'),
          _buildTab('Services'),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    final bool isSelected = selectedTab == label;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onSelect(label),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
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
  }
}
