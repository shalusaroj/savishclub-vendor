import 'package:flutter/material.dart';
import 'coloors.dart';

class SearchButtonWidget extends StatefulWidget {
  final Function(String) onSearch;

  const SearchButtonWidget({super.key, required this.onSearch});

  @override
  State<SearchButtonWidget> createState() => _SearchButtonWidgetState();
}

class _SearchButtonWidgetState extends State<SearchButtonWidget> {
  bool _isSearching = false;
  final TextEditingController _controller = TextEditingController();

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _controller.clear();
        widget.onSearch(''); // Clear filter
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isSearching
        ? Container(
      width: 250,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 1,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: widget.onSearch,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white, // 👈 for better contrast
              ),
              decoration: const InputDecoration(
                hintText: 'Search by name',
                hintStyle: TextStyle(color: Colors.white54),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: const Icon(Icons.close, size: 18, color: Colors.white),
          )
        ],
      ),
    )

        : GestureDetector(
      onTap: _toggleSearch,
      child: Container(
        width: 48,
        height: 48,
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: const Alignment(0.50, -1.64),
            end: const Alignment(0.50, 1.00),
            colors: [
              Colors.white.withAlpha(153),
              const Color(0x19676767),
            ],
          ),
          shape: const OvalBorder(
            side: BorderSide(
              width: 0.5,
              color: Color(0x5BD4AD55),
            ),
          ),
        ),
        child: Icon(
          Icons.search_rounded,
          color: AppColors.yellowHead,
          size: 20,
        ),
      ),
    );
  }
}
