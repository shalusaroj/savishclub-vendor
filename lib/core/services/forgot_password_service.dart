import 'dart:convert';
import 'package:http/http.dart' as http;

class ForgotPasswordService {
  static const String _baseUrl = 'https://www.savieshclub.com/restapi/';

  Future<Map<String, dynamic>> sendOtp(String email) async {
    final url = Uri.parse('${_baseUrl}forgot_password.php');
    final body = json.encode({"email": email});

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'message': 'Server error: ${response.statusCode}'};
      }
    } catch (error) {
      return {'message': 'An error occurred: $error'};
    }
  }
}
