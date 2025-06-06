import 'package:flutter/material.dart';
import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class GradientButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;

  const GradientButton({
    Key? key,
    required this.text,
    required this.onTap,
  }) : super(key: key);

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  bool _isPressed = false;

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null) {
      setState(() {
        _scale = 0.96;
        _isPressed = true;
      });
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap != null) {
      setState(() {
        _scale = 1.0;
        _isPressed = false;
      });
    }
  }

  void _onTapCancel() {
    if (widget.onTap != null) {
      setState(() {
        _scale = 1.0;
        _isPressed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onTap != null;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Opacity(
          opacity: isEnabled ? 1.0 : 0.5,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(27),
                ),
                child: Center(
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      color: const Color(0xFF545454),
                      fontSize: AppFontSizes.heading2,
                      fontWeight: AppFontWeights.heading2,
                      fontFamily: 'Urbanist',
                    ),
                  ),
                ),
              ),

              // Dark overlay for pressed effect
              if (_isPressed)
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
