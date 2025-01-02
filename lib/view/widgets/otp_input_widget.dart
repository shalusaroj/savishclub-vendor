import 'package:flutter/material.dart';

class OtpInputWidget extends StatelessWidget {
  final List<TextEditingController> otpControllers;
  final List<FocusNode> focusNodes;
  final void Function(String, int) onOtpChanged;

  const OtpInputWidget({
    Key? key,
    required this.otpControllers,
    required this.focusNodes,
    required this.onOtpChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 6; i++)
          Container(
            width: 50.0,
            height: 50.0,
            margin: const EdgeInsets.symmetric(horizontal: 8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.orange, // Box border color
                width: 2,
              ),
            ),
            child: TextField(
              controller: otpControllers[i],
              focusNode: focusNodes[i],
              maxLength: 1,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18.0, color: Colors.black),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
              ),
              onChanged: (value) => onOtpChanged(value, i),
            ),
          ),
      ],
    );
  }
}
