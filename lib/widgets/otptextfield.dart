import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpTextFieldRow extends StatefulWidget {
  final VoidCallback? onChanged;

  const OtpTextFieldRow({super.key, this.onChanged});

  @override
  OtpTextFieldRowState createState() => OtpTextFieldRowState();
}

class OtpTextFieldRowState extends State<OtpTextFieldRow> {
  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  String getOtp() {
    return _controllers.map((controller) => controller.text).join();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.isNotEmpty && index < _controllers.length - 1) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    }
    widget.onChanged?.call(); // ✅ Call parent's onChanged when user types
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(4, (index) {
        return SizedBox(
          width: 47,
          height: 47,
          child: Focus(
            onKey: (FocusNode node, RawKeyEvent event) {
              if (event is RawKeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace &&
                  _controllers[index].text.isEmpty &&
                  index > 0) {
                FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
              }
              return KeyEventResult.ignored;
            },
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              textAlign: TextAlign.center,
              maxLength: 1,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFE6E6E6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4.16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => _onChanged(value, index), // triggers on typing
            ),
          ),
        );
      }),
    );
  }
}
