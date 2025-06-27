import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'coloors.dart';

class StateCitySelector extends StatelessWidget {
  final List<Map<String, dynamic>> states;
  final List<Map<String, dynamic>> cities;
  final int? selectedStateId;
  final String? selectedCity;
  final int? selectedCityId;
  final bool isStatesLoading;
  final bool isCitiesLoading;
  final void Function(int?, String?) onStateChanged;
  final void Function(int?, String?) onCityChanged;

  const StateCitySelector({
    Key? key,
    required this.states,
    required this.cities,
    required this.selectedStateId,
    required this.selectedCityId,
    required this.selectedCity,
    required this.onStateChanged,
    required this.onCityChanged,
    required this.isStatesLoading,
    required this.isCitiesLoading,
  }) : super(key: key);

  static const TextStyle dropdownTextStyle = TextStyle(
    color: Color(0xFF999999),
    fontSize: 14,
    fontFamily: 'Urbanist',
    fontWeight: FontWeight.w500,
  );

  static const TextStyle asteriskStyle = TextStyle(
    color: Colors.red,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) {
    final selectedState = states.firstWhere(
          (s) => s['id'] == selectedStateId,
      orElse: () => {'name': null},
    )['name'];

    final selectedCityName = cities.firstWhere(
          (c) => c['id'] == selectedCityId,
      orElse: () => {'name': null},
    )['name'];

    return Column(
      children: [
        isStatesLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.yellowHead)) // ✅ Yellow Loader
            : FormField<String>(
          validator: (value) {
            if (selectedStateId == null) {
              return 'Please select a state';
            }
            return null;
          },
          builder: (formState) => _buildSearchableDropdown(
            context: context,
            labelWidget: RichText(
              text: const TextSpan(
                text: 'Select your State',
                style: dropdownTextStyle,
                children: [
                  TextSpan(text: ' *', style: asteriskStyle),
                ],
              ),
            ),
            labelText: 'Select your State',
            items: states.map((s) => s['name'] as String).toList(),
            selectedItem: selectedState?.toString().isNotEmpty == true ? selectedState as String : null,
            onChanged: (name) {
              final state = states.firstWhere((s) => s['name'] == name, orElse: () => {'id': null});
              onStateChanged(state['id'], state['name']);
              formState.didChange(name);
            },
            errorText: formState.errorText,
          ),
        ),
        const SizedBox(height: 10),
        isCitiesLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.yellowHead)) // ✅ Yellow Loader
            : FormField<String>(
          validator: (value) {
            if (selectedCityId == null) {
              return 'Please select a city';
            }
            return null;
          },
          builder: (formState) => _buildSearchableDropdown(
            context: context,
            labelWidget: RichText(
              text: const TextSpan(
                text: 'Select your City',
                style: dropdownTextStyle,
                children: [
                  TextSpan(text: ' *', style: asteriskStyle),
                ],
              ),
            ),
            labelText: 'Select your City',
            items: cities.map((c) => c['name'] as String).toList(),
            selectedItem: selectedCityName?.toString().isNotEmpty == true ? selectedCityName as String : null,
            onChanged: (name) {
              final city = cities.firstWhere((c) => c['name'] == name, orElse: () => {'id': null});
              onCityChanged(city['id'], city['name']);
              formState.didChange(name);
            },
            errorText: formState.errorText,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchableDropdown({
    required BuildContext context,
    required Widget labelWidget,
    required String labelText,
    required List<String> items,
    required String? selectedItem,
    required Function(String?) onChanged,
    String? errorText,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.5, -1.64),
          end: Alignment(0.5, 1.0),
          colors: [AppColors.charcoal, AppColors.charcoalDark],
        ),
        border: Border.all(width: 1, color: const Color(0x5BD4AD55)),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DropdownSearch<String>(
        items: items,
        selectedItem: selectedItem,
        onChanged: onChanged,
        popupProps: PopupProps.menu(
          showSearchBox: true,
          searchFieldProps: TextFieldProps(
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.charcoalDark, // ✅ Match dropdown theme
              hintText: 'Search $labelText',
              hintStyle: const TextStyle(color: Colors.white54),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.yellowHead), // ✅ Yellow border
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.yellowHead),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.yellowHead, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            style: const TextStyle(color: Colors.white),
          ),
          menuProps: MenuProps(
            backgroundColor: AppColors.charcoalDark,
          ),
          itemBuilder: (context, item, isSelected) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(item, style: dropdownTextStyle),
          ),
          emptyBuilder: (context, searchEntry) => Center(
            child: Text(
              'No data found',
              style: TextStyle(
                color: AppColors.yellowHead,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        dropdownDecoratorProps: DropDownDecoratorProps(
          baseStyle: dropdownTextStyle,
          dropdownSearchDecoration: InputDecoration(
            label: labelWidget,
            hintStyle: dropdownTextStyle.copyWith(color: Colors.white38),
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            errorText: errorText,
            errorStyle: const TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        dropdownButtonProps: const DropdownButtonProps(
          icon: Icon(Icons.arrow_drop_down, color: Color(0xFF999999)),
        ),
      ),
    );
  }
}
