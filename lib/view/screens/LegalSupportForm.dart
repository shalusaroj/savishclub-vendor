import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LegalSupportForm extends StatefulWidget {
  @override
  State<LegalSupportForm> createState() => _LegalSupportFormState();
}

class _LegalSupportFormState extends State<LegalSupportForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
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
      "vendor_id": vendorId, // You may want to get this dynamically if needed
      "legal_issue": _legalIssue,
      "support_type": _supportType,
      "description": _additionalDetailsController.text,
    };
    print("Request body:${requestBody}");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Legal support request submitted successfully!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Go back after submission
      } else {
        throw Exception("Failed to submit request");
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${error.toString()}"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Legal Support Request",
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
                _buildSectionTitle("Select Legal Issue"),
                DropdownButtonFormField<String>(
                  value: _legalIssue,
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  items: [
                    "Contract Dispute",
                    "Employment Issue",
                    "Family Law",
                    "Business Regulations",
                    "Property Dispute",
                    "Criminal Defense",
                    "Other"
                  ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => setState(() => _legalIssue = val),
                  validator: (val) => val == null ? 'Please select a legal issue' : null,
                ),

                _buildSectionTitle("Type of Legal Support"),
                DropdownButtonFormField<String>(
                  value: _supportType,
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  items: [
                    "Legal Advice",
                    "Document Drafting",
                    "Case Representation",
                    "Mediation",
                    "Other"
                  ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => setState(() => _supportType = val),
                  validator: (val) => val == null ? 'Please select the type of support needed' : null,
                ),

                _buildSectionTitle("Additional Details"),
                _buildTextField("Describe Your Issue", _additionalDetailsController, icon: Icons.description, maxLines: 4),

                SizedBox(height: 100), // Space before bottom bar
              ],
            ),
          ),
        ),
      ),

      // Bottom Submit Button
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

  Widget _buildTextField(String label, TextEditingController controller, {IconData? icon, TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, color: Colors.orange) : null,
          border: OutlineInputBorder(),
        ),
        validator: (value) => value!.isEmpty ? 'This field is required' : null,
      ),
    );
  }
}
