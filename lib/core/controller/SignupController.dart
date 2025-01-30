import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SignupController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  // Form key for validation
  final formKey = GlobalKey<FormState>();

  // Location properties for latitude and longitude
  double? latitude;
  double? longitude;

  // This method will handle the location update when picked from the map
  void setLocation(double lat, double long) {
    latitude = lat;
    longitude = long;
  }

  // The signup function which sends data to the backend
  Future<void> signup(BuildContext context) async {
    // First, validate the form
    if (formKey.currentState!.validate()) {
      final url = Uri.parse('https://www.savieshclub.com/restapi/vendor/signup.php');

      // Collecting the body data for the request
      final body = {
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
        "phone": phoneController.text.trim(),
        "address": "User Address", // Replace with actual address field if needed
        "city": "City", // Replace with actual city field if needed
        "state": "State", // Replace with actual state field if needed
        "location": "User Location", // Use actual user location if applicable
        "latitude":  "47.60909325908518", // Sending latitude
        "longitude":  "-122.33363673090935", // Sending longitude
        "category": "Category", // Use actual category data
        "subcategory": "Subcategory", // Use actual subcategory data
        "businessname": "Business Name" // Use actual business name data
      };

      try {
        // Sending the POST request with the data
        final response = await http.post(
          url,
          headers: {"Content-Type": "application/json"},
          body: json.encode(body),
        );

        // Printing the response body for debugging
        print("Response Body: ${response.body}");

        // Handling the response from the server
        if (response.statusCode == 200) {
          final responseBody = json.decode(response.body);

          if (responseBody['message'] == 'User already registered and verified') {
            // User is already registered
            _showDialog(
              context,
              title: 'User already registered',
              content: 'Please login.',
              isError: false,
            );
          } else {
            // User successfully registered
            _showDialog(
              context,
              title: 'Successful',
              content: 'OTP sent to your registered email.',
              isError: false,
              onOkay: () {
                // Navigate to OTP screen on success
                Navigator.pushReplacementNamed(context, '/otpScreen', arguments: emailController.text.trim());
              },
            );
          }
        } else {
          // Server error
          throw Exception('Failed with status code: ${response.statusCode}');
        }
      } catch (error) {
        // Catch and display any errors
        _showDialog(
          context,
          title: 'Error',
          content: error.toString(),
          isError: true,
        );
      }
    }
  }

  // Function to display error or success dialog
  void _showDialog(BuildContext context, {required String title, required String content, required bool isError, VoidCallback? onOkay}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (onOkay != null) onOkay(); // Call onOkay if provided
              },
              child: Text(isError ? 'Retry' : 'OK'),
            ),
          ],
        );
      },
    );
  }
}

