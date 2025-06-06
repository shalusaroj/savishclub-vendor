import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'Legal_list.dart';

class LegalSupportForm extends StatefulWidget {
  @override
  State<LegalSupportForm> createState() => _LegalSupportFormState();
}

class _LegalSupportFormState extends State<LegalSupportForm> {
  final _formKey = GlobalKey<FormState>();


  final TextEditingController _additionalDetailsController = TextEditingController();
  bool _isSubmitting = false;

  String? _legalIssue;
  String? _supportType;

  @override
  void dispose() {
    _additionalDetailsController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
        );
      }
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final String url = "https://www.savieshclub.com/restapi/vendor/legal-support.php";
    final Map<String, dynamic> requestBody = {
      "action": "create_query",
      "vendor_id": vendorId,
      "legal_issue": _legalIssue,
      "support_type": _supportType,
      "description": _additionalDetailsController.text,
    };

    print("📤 Request body: $requestBody");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      print("📥 Response body: ${response.body}");

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["status"] == "success") {
        if (context.mounted) {
          // Show success dialog
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text(
                'Success',
                style: TextStyle(color: Color(0xFFD4AD55), fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              content: const Text(
                'Legal support request submitted successfully!',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AD55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                  },
                  child: const Text(
                    'OK',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );

          // After dialog is dismissed, navigate to LegalSupportListScreen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LegalSupportListScreen()),
          );
        }
      } else {
        throw Exception("Failed to submit request");
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${error.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 60),
              Row(
                children: [
                  BackButtonWidget(),
                  const SizedBox(width: 30),
                  const Text(
                    'Legal support request',
                    style: TextStyle(
                      color: Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 45),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Select Legal Issue"),
                    _buildGradientDropdown(
                      hint: "Select Legal Issue",
                      value: _legalIssue,
                      items: [
                        "Contract Dispute",
                        "Employment Issue",
                        "Family Law",
                        "Business Regulations",
                        "Property Dispute",
                        "Criminal Defense",
                        "Other"
                      ],
                      onChanged: (val) => setState(() => _legalIssue = val),
                      validator: (val) => val == null ? 'Please select a legal issue' : null,
                    ),
                    _buildSectionTitle("Type of Legal Support"),
                    _buildGradientDropdown(
                      hint: "Select Support Type",
                      value: _supportType,
                      items: [
                        "Legal Advice",
                        "Document Drafting",
                        "Case Representation",
                        "Mediation",
                        "Other"
                      ],
                      onChanged: (val) => setState(() => _supportType = val),
                      validator: (val) => val == null ? 'Please select the type of support needed' : null,
                    ),

                    _buildSectionTitle("Additional Details"),
                    _buildTextField("Describe Your Issue", _additionalDetailsController, maxLines: 4),

                    SizedBox(height: 100), // Space before bottom bar
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

        bottomNavigationBar: Container(
          width: double.infinity,
          height: 112,
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                const Color(0x19676767)
              ],
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, -2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Center(
            child: IgnorePointer(
              ignoring: _isSubmitting,
              child: Opacity(
                opacity: _isSubmitting ? 0.6 : 1.0,
                child: InkWell(
                  onTap: _isSubmitting ? null : _submitForm,
                  child: Container(
                    width: 344,
                    height: 49,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFFB27B2B),
                          Color(0xFFFFEC8A),
                          Color(0xFFB37C2C),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(80),
                    ),
                    alignment: Alignment.center,
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                      "Submit query",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF545454),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          ),
        )
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFD4AD55),
          fontSize: 18,
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              const Color(0x19676767)
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0x5BD4AD55), // Subtle green-ish stroke
            width: 0.5,
          ),
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white), // Input text color
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: InputBorder.none, // Use container’s border
            hintText: label,
            hintStyle: const TextStyle(color: Colors.white70),
          ),
          validator: (value) => value!.isEmpty ? 'This field is required' : null,
        ),
      ),
    );
  }

  Widget _buildGradientDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    required String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFEEB89), // Yellow border
            width: 1.2,
          ),
          gradient: const LinearGradient(
            begin: Alignment(0.5, -1.64),
            end: Alignment(0.5, 1.0),
            colors: [
              Color(0xFF2C2C2C), // dark charcoal
              Color(0x19676767),
            ],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: DropdownSearch<String>(
          selectedItem: value,
          items: items,
          dropdownButtonProps: const DropdownButtonProps(
            color: Colors.grey,
          ),
          onChanged: onChanged,
          validator: validator,
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                hintText: "Search by name",
                hintStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFFEEB89)), // yellow
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFFEEB89)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFFEEB89)),
                ),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            menuProps: MenuProps(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            itemBuilder: (context, item, isSelected) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
              child: Text(
                item,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          dropdownDecoratorProps: DropDownDecoratorProps(
            baseStyle: const TextStyle(color: Colors.white),
            dropdownSearchDecoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white70),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }




}
