import 'package:flutter/material.dart';
import 'bottom_bar_painter.dart';
import 'tab_item.dart'; // ⬅️ This is the new widget we'll create below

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
    final horizontalPadding = tabWidth * 0.1;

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
                  bumpRadius: height * 0.4,
                ),
              ),
            ),

            // Tab items
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TabItem(
                    key: _tabKeys[0],
                    index: 0,
                    icon: Icons.home,
                    label: 'Home',
                    height: height,
                    isActive: widget.selectedIndex == 0,
                    onTap: widget.onItemTapped,
                  ),
                  TabItem(
                    key: _tabKeys[1],
                    index: 1,
                    icon: Icons.shopping_cart,
                    label: 'Orders',
                    height: height,
                    isActive: widget.selectedIndex == 1,
                    onTap: widget.onItemTapped,
                  ),
                  TabItem(
                    key: _tabKeys[2],
                    index: 2,
                    icon: Icons.newspaper_rounded,
                    label: 'News',
                    height: height,
                    isActive: widget.selectedIndex == 2,
                    onTap: widget.onItemTapped,
                  ),
                  TabItem(
                    key: _tabKeys[3],
                    index: 3,
                    icon: Icons.sticky_note_2_outlined,
                    label: 'Bill',
                    height: height,
                    isActive: widget.selectedIndex == 3,
                    onTap: widget.onItemTapped,
                  ),
                  TabItem(
                    key: _tabKeys[4],
                    index: 4,
                    icon: Icons.person,
                    label: 'Profile',
                    height: height,
                    isActive: widget.selectedIndex == 4,
                    onTap: widget.onItemTapped,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
