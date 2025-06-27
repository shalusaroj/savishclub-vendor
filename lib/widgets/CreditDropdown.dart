// File: lib/widgets/credit_dropdown.dart (or wherever you defined it)

import 'package:flutter/material.dart';

class CreditDropdown extends StatefulWidget {
  // THIS IS THE CRUCIAL PART: Define the named parameter here
  final Function(String) onPaymentSelected;

  // Make sure the constructor includes it
  const CreditDropdown({Key? key, required this.onPaymentSelected}) : super(key: key);

  @override
  State<CreditDropdown> createState() => _CreditDropdownState();
}

class _CreditDropdownState extends State<CreditDropdown> {
  String selectedPayment = "Cash";

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 31,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: ShapeDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFB27B2B),
              Color(0xFFFFEC8A),
              Color(0xFFB37C2C),
            ],
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedPayment,
            dropdownColor: Colors.black,
            iconEnabledColor: const Color(0xFF303030),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w600,
            ),
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: "Cash", child: Text("Cash")),
              DropdownMenuItem(value: "Card", child: Text("Card")),
              DropdownMenuItem(value: "UPI", child: Text("UPI")),
              DropdownMenuItem(value: "Bank Transfer", child: Text("Bank Transfer")),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedPayment = value;
                });
                // Call the callback to inform the parent
                widget.onPaymentSelected(value);
              }
            },
          ),
        ),
      ),
    );
  }
}