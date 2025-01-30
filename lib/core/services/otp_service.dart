import 'dart:convert';
import 'package:http/http.dart' as http;

class OtpService {
  static const String _baseUrl = 'https://www.savieshclub.com/restapi/';

  // API call to verify OTP
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final url = Uri.parse('${_baseUrl}verify_otp.php');
    final body = json.encode({
      'email': email,
      'otp': otp,
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'message': 'Error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'message': 'An error occurred: $e'};
    }
  }
}
