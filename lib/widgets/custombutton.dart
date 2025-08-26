import 'package:flutter/material.dart';
import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class GradientButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final bool isLoading; // ✅ NEW

  const GradientButton({
    Key? key,
    required this.text,
    required this.onTap,
    this.isLoading = false, // ✅ Default is false
  }) : super(key: key);

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  bool _isPressed = false;

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null && !widget.isLoading) {
      setState(() {
        _scale = 0.96;
        _isPressed = true;
      });
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap != null && !widget.isLoading) {
      setState(() {
        _scale = 1.0;
        _isPressed = false;
      });
    }
  }

  void _onTapCancel() {
    if (widget.onTap != null && !widget.isLoading) {
      setState(() {
        _scale = 1.0;
        _isPressed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onTap != null && !widget.isLoading;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: isEnabled ? widget.onTap : null,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Opacity(
          opacity: widget.onTap != null ? 1.0 : 0.5,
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
          child: widget.isLoading
          ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: AppColors.yellowHead,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellowHead),
            ),
          )
              : Text(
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
              if (_isPressed && !widget.isLoading)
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
