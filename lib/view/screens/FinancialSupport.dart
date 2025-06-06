import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/CustomDropdown.dart';
import '../../widgets/backbutton.dart';
import 'financial_list.dart';

class ThemedInputContainer extends StatelessWidget {
  final Widget child;
  final double height;

  const ThemedInputContainer({super.key, required this.child, this.height = 49});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.centerLeft,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            Colors.white.withAlpha(153),
            const Color(0x19676767),
          ],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 0.5,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: child,
    );
  }
}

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
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            primaryColor: const Color(0xFFD4AD55),
            hintColor: const Color(0xFFD4AD55),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFD4AD55),
              surface: Colors.black,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: Colors.black,
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFD4AD55),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        controller.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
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

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      setState(() {
        _isSubmitting = false;
      });

      if (response.statusCode == 200) {
        if (context.mounted) {
          await showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                backgroundColor: Colors.black,
                title: const Text(
                  "Success",
                  style: TextStyle(color: Color(0xFFD4AD55)),
                ),
                content: const Text(
                  "✅ Financial Support Request Submitted Successfully",
                  style: TextStyle(color: Colors.white),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close dialog
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => FinancialSupportScreenList()),
                      );
                    },
                    child: const Text(
                      "OK",
                      style: TextStyle(color: Color(0xFFD4AD55)),
                    ),
                  ),
                ],
              );
            },
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Error: ${response.body}")));
      }
    } catch (error) {
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("🚨 Network Error. Please try again.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 60),
              Row(
                children: [
                  BackButtonWidget(),
                  const SizedBox(width: 30),
                  const Text(
                    'Financial support request',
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
                    _buildSectionTitle("Select Type of Financial Support"),
                    CustomDropdown<String>(
                      hint: "Select Financial Support Type",
                      value: _supportType,
                      items: ["GST Filing", "ITR Filing", "Business Compliance", "Emergency Fund", "Other"],
                      onChanged: (val) => setState(() => _supportType = val),
                      validator: (val) => val == null ? 'Please select an option' : null,
                    ),

                    if (_supportType == "GST Filing") _buildGSTSection(),
                    if (_supportType == "ITR Filing") _buildITRSection(),
                    if (_supportType == "Business Compliance") _buildComplianceSection(),
                    if (_supportType == "Emergency Fund") _buildEmergencySection(),

                    _buildSectionTitle("Additional Details"),
                    _buildTextField("Describe Your Issue", _additionalDetailsController, maxLines: 4),
                    const SizedBox(height: 100),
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
                Colors.white.withAlpha(153),
                const Color(0x19676767),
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
                    color:Color(0xFF545454),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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
        bool isDate = false,
        String? Function(String?)? customValidator,
        List<TextInputFormatter>? inputFormatters,
        int maxLines = 1, // <-- Add this
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: ThemedInputContainer(
        height: maxLines > 1 ? 100 : 55, // Adjust height for multiline
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: isDate,
          onTap: isDate ? () => _selectDate(context, controller) : null,
          inputFormatters: inputFormatters,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(color: Colors.grey),
            border: InputBorder.none,
            suffixIcon: isDate ? const Icon(Icons.calendar_today, color: Colors.grey) : null,
          ),
          maxLines: maxLines, // <-- Support multiple lines
          validator: customValidator ?? (value) => value!.isEmpty ? 'This field is required' : null,
        ),
      ),
    );
  }

  Widget _buildITRSection() {
    return Column(
      children: [
        _buildTextField(
          "PAN Number",
          _panNumberController,
          keyboardType: TextInputType.number,
          customValidator: (value) {
            if (value == null || value.isEmpty) return 'This field is required';
            if (!RegExp(r'^\d{6}$').hasMatch(value)) return 'PAN must be exactly 6 digits';
            return null;
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
        ),
        _buildTextField("Last ITR Filing Date", _itrFilingDateController, isDate: true),
      ],
    );
  }

  Widget _buildGSTSection() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildTextField("GST Number", _gstNumberController),
        _buildTextField("Last GST Filing Date", _gstFilingDateController, isDate: true),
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
