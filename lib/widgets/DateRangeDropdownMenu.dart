import 'package:flutter/material.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';

class DateRangeDropdownMenu extends StatefulWidget {
  final Function(String) onDateRangeChanged;

  const DateRangeDropdownMenu({Key? key, required this.onDateRangeChanged}) : super(key: key);

  @override
  _DateRangeDropdownMenuState createState() => _DateRangeDropdownMenuState();
}

class _DateRangeDropdownMenuState extends State<DateRangeDropdownMenu> {
  final List<String> dateRanges = [
    "Last 7 Days",
    "Last 30 Days",
    "Last 2 Months",
  ];

  final LayerLink _layerLink = LayerLink();
  final GlobalKey _key = GlobalKey();
  OverlayEntry? _overlayEntry;

  String _selectedRange = "Last 7 Days";

  void _toggleDropdown() {
    if (_overlayEntry == null) {
      _showDropdown();
    } else {
      _removeDropdown();
    }
  }

  void _showDropdown() {
    final renderBox = _key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;
    final overlay = Overlay.of(context);

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          width: size.width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0, size.height + 5),
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF303030),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: dateRanges.map((range) {
                    return ListTile(
                      title: Text(
                        range,
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedRange = range;
                        });
                        widget.onDateRangeChanged(range);
                        _removeDropdown();
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_overlayEntry!);
  }

  void _removeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeDropdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        key: _key,
        onTap: _toggleDropdown,
        child: Container(
          height: 45,
          padding: const EdgeInsets.symmetric(horizontal: 19),
          decoration: BoxDecoration(
            color:  Color(0xFF303030),
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color: AppColors.yellowHead,width: 0.7),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedRange,
                style: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: Color(0xFF999999)),
            ],
          ),
        ),
      ),
    );
  }
}
