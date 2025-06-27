import 'package:flutter/material.dart';

class UserTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onChanged;

  const UserTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final horizontalPadding = mediaQuery.size.width * 0.03;
    final verticalPadding = mediaQuery.size.height * 0.007;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: FormField<String>(
        validator: (value) {
          if (selectedType.isEmpty) {
            return 'Please select a user type';
          }
          return null;
        },
        builder: (formState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  text: 'Who are they',
                  style: TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Radio<String>(
                    value: "CUSTOMER",
                    groupValue: selectedType,
                    onChanged: (value) {
                      if (value != null) {
                        onChanged(value);
                        formState.didChange(value); // Important!
                      }
                    },
                    activeColor: Color(0xFFB27B2B),
                    fillColor: MaterialStateProperty.all(Color(0xFFB27B2B)),
                  ),
                  Text(
                    "Customer",
                    style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Radio<String>(
                    value: "SUPPLIER",
                    groupValue: selectedType,
                    onChanged: (value) {
                      if (value != null) {
                        onChanged(value);
                        formState.didChange(value); // Important!
                      }
                    },
                    activeColor: Color(0xFFB27B2B),
                    fillColor: MaterialStateProperty.all(Color(0xFFB27B2B)),
                  ),
                  Text(
                    "Supplier",
                    style: TextStyle(
                      color: Color(0xFFE6E6E6),
                      fontSize: 14,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (formState.hasError)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: Text(
                    formState.errorText!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
