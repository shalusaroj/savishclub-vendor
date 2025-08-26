import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_draggable_gridview/constants/colors.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/CustomDropdown.dart';
import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import 'financial_list.dart';
import 'helper/hasInternetConnection.dart';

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
  bool _isPressed = false; // <-- Add this in your _FinancialsupportFormState class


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
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () {
                Navigator.pop(context); // Close NoInternetScreen
                _submitForm();           // Retry form submission
              },
            ),
          ),
        );
      }
      return;
    }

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
          _showDialog(
            context,
            title: 'Success',
            content: 'Financial support request submitted successfully!',
            onOkay: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => FinancialSupportScreenList()),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🚨 Network Error. Please try again.")),
      );
    }
  }


  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent tap outside to dismiss
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 265,
              padding: const EdgeInsets.all(20),
              decoration: ShapeDecoration(
                color: const Color(0xFF101010),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 0.5, color: Color(0xFFFEEB89)),
                  borderRadius: BorderRadius.circular(22),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Color(0xFFFEEB89),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onOkay != null) onOkay();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: const Color(0xFFFEEB89),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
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
                    _buildSectionTitle("Select Type of Financial Support", isRequired: true),
                    CustomDropdown<String>(
                      hint: "Select Financial Support Type",
                      value: _supportType,
                      items: ["GST Filing", "ITR Filing", "Business Compliance", "Emergency Fund", "Other"],
                      onChanged: (val) => setState(() => _supportType = val),
                      validator: (val) => val == null ? 'Please Select Financial Support Type' : null,
                    ),

                    if (_supportType == "GST Filing") _buildGSTSection(),
                    if (_supportType == "ITR Filing") _buildITRSection(),
                    if (_supportType == "Business Compliance") _buildComplianceSection(),
                    if (_supportType == "Emergency Fund") _buildEmergencySection(),

                    _buildSectionTitle("Additional Details", isRequired: true),
                    _buildTextField("Describe Your Issue", _additionalDetailsController, maxLines: 4),
                    const SizedBox(height: 100),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTapDown: (_) {
                    if (!_isSubmitting) {
                      setState(() => _isPressed = true);
                    }
                  },
                  onTapUp: (_) async {
                    if (!_isSubmitting) {
                      setState(() => _isPressed = false);
                      await _submitForm();
                    }
                  },
                  onTapCancel: () {
                    if (!_isSubmitting) {
                      setState(() => _isPressed = false);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    width: 344,
                    height: 49,
                    decoration: BoxDecoration(
                      gradient: _isPressed
                          ? const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFF9A6823), // Darker pressed color
                          Color(0xFFE5D37A),
                          Color(0xFF9B6924),
                        ],
                      )
                          : const LinearGradient(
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
                        ?  CircularProgressIndicator(color: Color(0xFFFEEB89))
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
              const SizedBox(height: 80),

            ],
          ),
        ),
      ),

    );
  }

  Widget _buildSectionTitle(String title,{bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFD4AD55),
              fontSize: 18,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isRequired)
            const Text(
              ' *',
              style: TextStyle(
                color: Colors.red,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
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
        SizedBox(height: 16,),
        _buildTextField(
          "PAN Number",
          _panNumberController,
          keyboardType: TextInputType.text, // Use normal keyboard
          customValidator: (value) {
            if (value == null || value.isEmpty) return 'This field is required';
            if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(value.toUpperCase()))
              return 'Enter a valid PAN (e.g. ABCDE1234F)';
            return null;
          },
          inputFormatters: [
            LengthLimitingTextInputFormatter(10),
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')), // Allow alphanumeric only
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
