import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/NoInternetScreen.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';
import 'Legal_list.dart';
import 'helper/hasInternetConnection.dart';

class LegalSupportForm extends StatefulWidget {
  @override
  State<LegalSupportForm> createState() => _LegalSupportFormState();
}

class _LegalSupportFormState extends State<LegalSupportForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _additionalDetailsController = TextEditingController();
  bool _isSubmitting = false;
  bool _isPressed = false; // Add this in your _FinancialsupportFormState


  String? _legalIssue;
  String? _supportType;

  @override
  void dispose() {
    _additionalDetailsController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    // ✅ Check for internet first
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

    setState(() => _isSubmitting = true);

    final String url = "https://www.savieshclub.com/restapi/vendor/legal-support.php";
    final Map<String, dynamic> requestBody = {
      "action": "create_query",
      "vendor_id": vendorId,
      "legal_issue": _legalIssue,
      "support_type": _supportType,
      "description": _additionalDetailsController.text,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["status"] == "success") {
        if (context.mounted) {
          _showDialog(
            context,
            title: 'Success',
            content: 'Legal support request submitted successfully!',
            onOkay: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LegalSupportListScreen()),
              );
            },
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
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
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
                              _buildSectionTitle("Select Legal Issue", isRequired: true),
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
                              _buildSectionTitle("Type of Legal Support", isRequired: true),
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
                              _buildSectionTitle("Additional Details", isRequired: true),
                              _buildTextField("Describe Your Issue", _additionalDetailsController, maxLines: 4),
                              const SizedBox(height: 32),
                              IgnorePointer(
                                ignoring: _isSubmitting,
                                child: Opacity(
                                  opacity: _isSubmitting ? 0.6 : 1.0,
                                  child: GestureDetector(
                                    onTapDown: (_) {
                                      if (!_isSubmitting) setState(() => _isPressed = true);
                                    },
                                    onTapUp: (_) async {
                                      if (!_isSubmitting) {
                                        setState(() => _isPressed = false);

                                        // ✅ Internet check with retry dialog
                                        if (!await hasInternetConnection()) {
                                          if (context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => NoInternetScreen(
                                                  onRetry: () {
                                                    Navigator.pop(context); // Close no-internet screen
                                                    _submitForm();          // Retry submission
                                                  },
                                                ),
                                              ),
                                            );
                                          }
                                          return;
                                        }

                                        await _submitForm(); // ✅ Proceed with safe submit
                                      }
                                    },
                                    onTapCancel: () {
                                      if (!_isSubmitting) setState(() => _isPressed = false);
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 100),
                                      width: double.infinity,
                                      height: 49,
                                      decoration: BoxDecoration(
                                        gradient: _isPressed
                                            ? const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Color(0xFF9A6823), // Pressed state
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
                                          ? const CircularProgressIndicator(color: Color(0xFFFEEB89))
                                          : const Text(
                                        "Submit query",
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
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool isRequired = false}) {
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

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [AppColors.charcoal, const Color(0x19676767)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x5BD4AD55), width: 0.5),
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: InputBorder.none,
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
          border: Border.all(color: const Color(0xFFFEEB89), width: 1.2),
          gradient: const LinearGradient(
            begin: Alignment(0.5, -1.64),
            end: Alignment(0.5, 1.0),
            colors: [Color(0xFF2C2C2C), Color(0x19676767)],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: DropdownSearch<String>(
          selectedItem: value,
          items: items,
          dropdownButtonProps: const DropdownButtonProps(color: Colors.grey),
          onChanged: onChanged,
          validator: validator,
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                hintText: "Search by name",
                hintStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFFEEB89)),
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
              child: Text(item, style: const TextStyle(color: Colors.white)),
            ),
            emptyBuilder: (context, searchEntry) => Center(
              child: Text(
                'No data found',
                style: TextStyle(color: AppColors.yellowHead, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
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
