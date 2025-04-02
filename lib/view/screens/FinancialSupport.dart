import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:savishclub_vendor/view/screens/financial_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FinancialsupportForm extends StatefulWidget {
  @override
  State<FinancialsupportForm> createState() => _FinancialsupportFormState();
}

class _FinancialsupportFormState extends State<FinancialsupportForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _vendorNameController = TextEditingController();
  final TextEditingController _businessAddressController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _amountRequestedController = TextEditingController();
  final TextEditingController _gstNumberController = TextEditingController();
  final TextEditingController _gstFilingDateController = TextEditingController();
  final TextEditingController _panNumberController = TextEditingController();
  final TextEditingController _itrFilingDateController = TextEditingController();
  final TextEditingController _complianceRequirementController = TextEditingController();
  final TextEditingController _emergencyReasonController = TextEditingController();
  final TextEditingController _additionalDetailsController = TextEditingController();

  String? _supportType;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    _vendorNameController.dispose();
    _businessAddressController.dispose();
    _contactController.dispose();
    _amountRequestedController.dispose();
    _gstNumberController.dispose();
    _gstFilingDateController.dispose();
    _panNumberController.dispose();
    _itrFilingDateController.dispose();
    _complianceRequirementController.dispose();
    _emergencyReasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        controller.text = "${picked.year}-${picked.month}-${picked.day}";
      });
    }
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

    setState(() {
      _isSubmitting = true;
    });

    final url = Uri.parse("https://www.savieshclub.com/restapi/vendor/financial-support.php?action=create_query");

    final Map<String, dynamic> requestBody = {
      "vendor_id": vendorId,
      "support_type": _supportType ?? "",
      "business_name": _businessNameController.text,
      "vendor_name": _vendorNameController.text,
      "business_address": _businessAddressController.text,
      "contact": _contactController.text,
      "amount_requested": _amountRequestedController.text,
      "gst_number": _gstNumberController.text,
      "gst_filing_date": _gstFilingDateController.text,
      "pan_number": _panNumberController.text,
      "itr_filing_date": _itrFilingDateController.text,
      "compliance_requirement": _complianceRequirementController.text,
      "emergency_reason": _emergencyReasonController.text,
      "description": _additionalDetailsController.text,


    };

    print("📤 Request Body: ${jsonEncode(requestBody)}"); // Logging request body

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}"); // Logging response body

      setState(() {
        _isSubmitting = false;
      });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ Financial Support Request Submitted Successfully")));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FinancialSupportScreenList()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Error: ${response.body}")));
      }
    } catch (error) {
      print("❌ Network Error: $error"); // Logging network error
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("🚨 Network Error. Please try again.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "24/7 Financial Support",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: Color(0xFFF7871B),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle("Select Type of Financial Support"),
                DropdownButtonFormField<String>(
                  value: _supportType,
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  items: ["GST Filing", "ITR Filing", "Business Compliance", "Emergency Fund", "Other"]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _supportType = val),
                  validator: (val) => val == null ? 'Please select an option' : null,
                ),

                if (_supportType == "GST Filing") _buildGSTSection(),
                if (_supportType == "ITR Filing") _buildITRSection(),
                if (_supportType == "Business Compliance") _buildComplianceSection(),
                if (_supportType == "Emergency Fund") _buildEmergencySection(),

                _buildSectionTitle("Additional Details"),
                _buildTextField("Describe Your Issue", _additionalDetailsController),

                SizedBox(height: 100), // Extra space before bottom bar
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
          ),
          child: _isSubmitting
              ? CircularProgressIndicator(color: Colors.white)
              : Text("Submit", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text, bool isDate = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: isDate,
        onTap: isDate ? () => _selectDate(context, controller) : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
          suffixIcon: isDate ? Icon(Icons.calendar_today) : null,
        ),
        validator: (value) => value!.isEmpty ? 'This field is required' : null,
      ),
    );
  }

  Widget _buildGSTSection() {
    return Column(
      children: [
        SizedBox(height: 16,),
        _buildTextField("GST Number", _gstNumberController),
        _buildTextField("Last GST Filing Date", _gstFilingDateController, isDate: true),
      ],
    );
  }

  Widget _buildITRSection() {
    return Column(
      children: [
        _buildTextField("PAN Number", _panNumberController),
        _buildTextField("Last ITR Filing Date", _itrFilingDateController, isDate: true),
      ],
    );
  }

  Widget _buildComplianceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Business Compliance Details"),
        _buildTextField("Compliance Requirement", _complianceRequirementController),
      ],
    );
  }
  Widget _buildEmergencySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Emergency Fund Request"),
        _buildTextField("Reason for Emergency", _emergencyReasonController),
      ],
    );
  }
}
