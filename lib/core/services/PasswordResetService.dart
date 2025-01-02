
import 'dart:convert';
import 'package:http/http.dart' as http;

class PasswordResetService {
  static Future<Map<String, dynamic>> resetPassword(String email, String otp, String newPassword) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/reset_password.php');

    final body = jsonEncode({
      "email": email,
      "otp": otp,
      "new_password": newPassword,
    });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      return jsonDecode(response.body);
    } catch (error) {
      return {'success': false, 'message': 'An error occurred: $error'};
    }
  }
}
