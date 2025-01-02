import 'dart:convert';
import 'package:http/http.dart' as http;

class SignupService {
  Future<Map<String, dynamic>> signup(String name, String email, String password) async {
    final url = Uri.parse('https://www.savieshclub.com/restapi/signup.php');
    final body = {
      "name": name.trim(),
      "email": email.trim(),
      "password": password.trim(),
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {"error": "Error: ${response.statusCode}"};
      }
    } catch (error) {
      return {"error": "An error occurred: $error"};
    }
  }
}
