import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';

import 'AppFontSizes.dart';
import 'AppFontWeights.dart';
import 'coloors.dart';

class Sinupcustom extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final Function(String?) onChanged;
  final bool isLoading;
  final IconData? prefixIcon;
  final bool isRequired;

  const Sinupcustom({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isLoading = false,
    this.prefixIcon,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // Label with optional required marker
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: const Color(0xFFBFBFBF),
                fontSize: 14,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: AppFontSizes.heading2,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),

        const SizedBox(height: 4),

        isLoading
            ? const Center(child: CircularProgressIndicator())
            : DropdownSearch<String>(
          selectedItem: value,
          items: items,
          popupProps: PopupProps.menu(
            showSearchBox: true,
            emptyBuilder: (context, searchEntry) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'No data found',
                  style: TextStyle(
                    color: Colors.yellow,
                    fontSize: AppFontSizes.small,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            menuProps: MenuProps(
              backgroundColor: AppColors.charcoalDark,
            ),
            itemBuilder: (context, item, isSelected) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Text(
                  item,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Urbanist',
                    fontSize: AppFontSizes.small,
                  ),
                ),
              );
            },
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF2E2E2E), // Dark grey box background
                hintText: "Search $label",
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontFamily: 'Urbanist',
                  fontSize: AppFontSizes.small,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF555555)), // Subtle border
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          dropdownButtonProps: const DropdownButtonProps(
            icon: Icon(Icons.arrow_drop_down, color: Color(0xFF999999)),
          ),
          dropdownDecoratorProps: DropDownDecoratorProps(
            baseStyle: TextStyle(
              fontSize: AppFontSizes.small,
              color: AppColors.greyLight,
              fontWeight: AppFontWeights.buttonBold,
              fontFamily: 'Urbanist',
            ),
            dropdownSearchDecoration: InputDecoration(
              hintText: 'Select $label',
              hintStyle: TextStyle(
                color: const Color(0xFF999999),
                fontSize: AppFontSizes.heading2,
                fontWeight: AppFontWeights.buttonBold,
                fontFamily: 'Urbanist',
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          onChanged: onChanged,
        ),

        const SizedBox(height: 4),
        const Divider(color: Colors.white, thickness: 1),
      ],
    );
  }
}
