import 'package:flutter/material.dart';
import 'bottom_bar_painter.dart';
import 'tab_item.dart';

class CustomBottomBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  const CustomBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar> {
  final List<GlobalKey> _tabKeys = List.generate(5, (_) => GlobalKey());
  double _bumpCenterX = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateBumpPosition());
  }

  @override
  void didUpdateWidget(covariant CustomBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateBumpPosition());
  }
  // TODO IMP
  void _updateBumpPosition() {
    if (widget.selectedIndex < 0 || widget.selectedIndex >= _tabKeys.length) return;

    final key = _tabKeys[widget.selectedIndex];
    final context = key.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox;
      final offset = box.localToGlobal(Offset.zero);
      setState(() {
        _bumpCenterX = offset.dx + box.size.width / 2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final tabCount = 5;
    final tabWidth = screenWidth / tabCount;
    // Removed horizontalPadding as we're wrapping with GestureDetector for tap area
    // final horizontalPadding = tabWidth * 0.1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;

        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Bottom curve
            Positioned.fill(
              child: CustomPaint(
                painter: BottomBarPainter(
                  bumpCenterX: _bumpCenterX,
                  bumpRadius: height * 0.5 -10,
                ),
              ),
            ),

            // Tab items
            // Apply padding directly to the Row or use Expanded within GestureDetector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround, // Changed to spaceAround for more even distribution
              children: [
                _buildTabItemWithIncreasedTapArea(
                  key: _tabKeys[0],
                  index: 0,
                  icon: Icons.home,
                  label: 'Home',
                  height: height,
                  isActive: widget.selectedIndex == 0,
                ),
                _buildTabItemWithIncreasedTapArea(
                  key: _tabKeys[1],
                  index: 1,
                  icon: Icons.shopping_cart,
                  label: 'Orders',
                  height: height,
                  isActive: widget.selectedIndex == 1,
                ),
                _buildTabItemWithIncreasedTapArea(
                  key: _tabKeys[2],
                  index: 2,
                  icon: Icons.newspaper_rounded,
                  label: 'News',
                  height: height,
                  isActive: widget.selectedIndex == 2,
                ),
                _buildTabItemWithIncreasedTapArea(
                  key: _tabKeys[3],
                  index: 3,
                  icon: Icons.sticky_note_2_outlined,
                  label: 'Bill',
                  height: height,
                  isActive: widget.selectedIndex == 3,
                ),
                _buildTabItemWithIncreasedTapArea(
                  key: _tabKeys[4],
                  index: 4,
                  icon: Icons.person,
                  label: 'Profile',
                  height: height,
                  isActive: widget.selectedIndex == 4,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabItemWithIncreasedTapArea({
    required Key key,
    required int index,
    required IconData icon,
    required String label,
    required double height,
    required bool isActive,
  }) {
    return Expanded( // Use Expanded to give each tab item equal width
      child: GestureDetector(
        key: key,
        onTap: () => widget.onItemTapped(index),
        child: Container(
          color: Colors.transparent, // Make it transparent so it doesn't block content
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0), // Adjust padding as needed
          alignment: Alignment.center, // Center the TabItem within the expanded area
          child: TabItem(
            index: index,
            icon: icon,
            label: label,
            height: height,
            isActive: isActive,
            onTap: widget.onItemTapped,
          ),
        ),
      ),
    );
  }
}