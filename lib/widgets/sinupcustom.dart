import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'AppFontSizes.dart';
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
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF999999),
                fontSize: 12,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w400,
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
        const SizedBox(height: 8),
        isLoading
            ? Container(
          height: 50,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF999999), width: 1),
            ),
          ),
          child: const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor:
              AlwaysStoppedAnimation<Color>(AppColors.yellowHead),
            ),
          ),
        )
            : DropdownSearch<String>(
          selectedItem: value,
          items: items,
          onChanged: onChanged,
          popupProps: PopupProps.menu(
            showSearchBox: true,
            constraints: const BoxConstraints(maxHeight: 250),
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
            itemBuilder: (context, item, isSelected) => Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                item,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Urbanist',
                  fontSize: AppFontSizes.small,
                ),
              ),
            ),
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF2E2E2E),
                hintText: "Search $label",
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontFamily: 'Urbanist',
                  fontSize: AppFontSizes.small,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                  const BorderSide(color: Color(0xFF555555)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 5),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          dropdownButtonProps: const DropdownButtonProps(
            icon: SizedBox.shrink(),
          ),
          dropdownDecoratorProps: DropDownDecoratorProps(
            baseStyle: const TextStyle(
              fontSize: 13,
              color: Color(0xFF999999),
              fontWeight: FontWeight.w400,
              fontFamily: 'Urbanist',
            ),
            dropdownSearchDecoration: InputDecoration(
              hintText: 'Select $label',
              hintStyle: const TextStyle(
                color: Color(0xFF999999),
                fontSize: 13,
                fontWeight: FontWeight.w400,
                fontFamily: 'Urbanist',
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF999999), width: 1),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFCCCCCC), width: 1),
              ),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF999999)),
              ),
            ),
          ),
          dropdownBuilder: (context, selectedItem) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      selectedItem ?? 'Select $label',
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 13,
                        fontFamily: 'Urbanist',
                      ),
                      softWrap: true,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down,
                      color: Color(0xFF999999)),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
