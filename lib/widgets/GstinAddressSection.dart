import 'package:flutter/material.dart';
class GstinAddressSection extends StatelessWidget {
  final TextEditingController gstinController;
  final TextEditingController address1Controller;
  final TextEditingController address2Controller;
  final TextEditingController pincodeController;
  final Widget stateDropdown;
  final Widget cityDropdown;
  final bool isShippingSame;
  final ValueChanged<bool?> onShippingChange;

  const GstinAddressSection({
    required this.gstinController,
    required this.address1Controller,
    required this.address2Controller,
    required this.pincodeController,
    required this.stateDropdown,
    required this.cityDropdown,
    required this.isShippingSame,
    required this.onShippingChange,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 12),
        TextField(
          controller: gstinController,
          decoration: InputDecoration(labelText: "GSTIN", border: OutlineInputBorder()),
        ),
        SizedBox(height: 12),
        Text("Billing address", style: TextStyle(color: Colors.black45)),
        SizedBox(height: 12),
        TextField(
          controller: address1Controller,
          decoration: InputDecoration(labelText: "Flat / Building Number", border: OutlineInputBorder()),
        ),
        SizedBox(height: 12),
        TextField(
          controller: address2Controller,
          decoration: InputDecoration(labelText: "Area / Locality", border: OutlineInputBorder()),
        ),
        SizedBox(height: 12),
        TextField(
          controller: pincodeController,
          decoration: InputDecoration(labelText: "Pincode", border: OutlineInputBorder()),
        ),
        SizedBox(height: 12),
        stateDropdown,
        SizedBox(height: 12),
        cityDropdown,
        SizedBox(height: 12),
        CheckboxListTile(
          title: Text("Shipping address same as billing address?", style: TextStyle(fontSize: 13, color: Color(0xfc369bec))),
          value: isShippingSame,
          onChanged: onShippingChange,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ],
    );
  }
}
