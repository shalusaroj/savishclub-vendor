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
      width: 200,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: const StadiumBorder(),
        shadows: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: widget.onSearch,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Search by name',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: const Icon(Icons.close, size: 18),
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
