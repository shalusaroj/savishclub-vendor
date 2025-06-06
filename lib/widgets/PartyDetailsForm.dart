import 'package:flutter/material.dart';

import 'PhoneInputField.dart';
import 'UserTypeSelector.dart';

class PartyDetailsForm extends StatelessWidget {
  final TextEditingController partyNameController;
  final TextEditingController phoneController;
  final Function(String) onPhoneChanged;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;

  const PartyDetailsForm({
    required this.partyNameController,
    required this.phoneController,
    required this.onPhoneChanged,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: partyNameController,
          decoration: InputDecoration(
            labelText: "Party Name *",
            border: OutlineInputBorder(),
          ),
        ),
        SizedBox(height: 16),
        PhoneInputField(
          controller: phoneController,
          onChanged: onPhoneChanged,
        ),
        SizedBox(height: 16),
        UserTypeSelector(
          selectedType: selectedType,
          onChanged: onTypeChanged,
        ),
      ],
    );
  }
}
