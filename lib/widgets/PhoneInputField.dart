import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // for input formatter
import 'coloors.dart';

class PhoneInputField extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final InputDecoration? decoration;
  final String? Function(String?)? validator;  // Add validator param

  const PhoneInputField({
    Key? key,
    required this.controller,
    required this.onChanged,
    this.decoration,
    this.validator,  // accept validator
  }) : super(key: key);

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  String? errorText;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        // Validate on focus lost using the validator function if provided
        final value = widget.controller.text;
        if (widget.validator != null) {
          final validationResult = widget.validator!(value);
          setState(() {
            errorText = validationResult;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  BoxDecoration sharedContainerDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment(0.5, -1.64),
        end: Alignment(0.5, 1.0),
        colors: [
          AppColors.charcoal,
          AppColors.charcoalDark,
        ],
      ),
      border: Border.all(
        width: 1,
        color: const Color(0x5BD4AD55),
      ),
      borderRadius: BorderRadius.circular(14),
    );
  }

  void _validateInput(String value) {
    if (widget.validator != null) {
      final validationResult = widget.validator!(value);
      setState(() {
        errorText = validationResult;
      });
    }
    if (errorText == null) {
      widget.onChanged(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Country Code Container same as before...

            Container(
              width: 80,
              height: 55,
              decoration: sharedContainerDecoration(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/india.png', width: 24, height: 16),
                    SizedBox(width: 4),
                    Text(
                      "+91",
                      style: TextStyle(
                        color: const Color(0xFF999999),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(width: 10),

            // Use TextFormField here instead of TextField
            Expanded(
              child: Container(
                decoration: sharedContainerDecoration(),
                child: TextFormField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                  ),
                  decoration: widget.decoration?.copyWith(
                    errorText: errorText,
                    counterText: "",
                  ) ?? InputDecoration(
                    labelText: "Mobile Number",
                    labelStyle: TextStyle(
                      color: const Color(0xFF999999),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                    hintText: "Enter phone number",
                    hintStyle: TextStyle(
                      color: const Color(0xFF999999),
                      fontSize: 14,
                    ),
                    counterText: "",
                    errorText: errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Color(0x5BD4AD55)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Color(0x5BD4AD55)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Color(0x5BD4AD55)),
                    ),
                  ),

                  validator: widget.validator,  // Pass validator here
                  onChanged: _validateInput,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

