import 'package:flutter/material.dart';

class CustomDropdownField<T> extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final List<T> items;
  final T? value;
  final void Function(T?) onChanged;
  final String? Function(T?)? validator;

  const CustomDropdownField({
    Key? key,
    this.labelText,
    this.hintText,
    required this.items,
    required this.value,
    required this.onChanged,
    this.validator,
  }) : super(key: key);

  bool get isRequired => validator != null;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) // label dropdown ke bahar
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: RichText(
              text: TextSpan(
                text: labelText,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontFamily: "Urbanist",
                  fontWeight: FontWeight.w500,
                ),
                children: isRequired
                    ? const [
                  TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ]
                    : [],
              ),
            ),
          ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(0.50, -1.64),
              end: Alignment(0.50, 1.00),
              colors: [
                Color(0x99989191),
                Color(0x19676767),
              ],
            ),
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                width: 1,
                color: Color(0x5BD4AD55),
              ),
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
          child: DropdownButtonFormField<T>(
            value: value,
            validator: validator,
            dropdownColor: const Color(0xFF303030),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding:
              EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            ),
            hint: Text(
              hintText ?? "",
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFEEB89)),
            onChanged: onChanged,
            items: items
                .map(
                  (item) => DropdownMenuItem<T>(
                value: item,
                child: Text(
                  item.toString(),
                  style: const TextStyle(color: Color(0xFF999999)),
                ),
              ),
            )
                .toList(),
          ),
        ),
      ],
    );
  }
}
