// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class LoginService {
//   Future<Map<String, dynamic>> login(String email, String password) async {
//     final response = await http.post(
//       Uri.parse('https://www.savieshclub.com/restapi/login.php'),
//       headers: {'Content-Type': 'application/json'},
//       body: json.encode({
//         'email': email,
//         'password': password,
//       }),
//     );
//
//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       return data;
//     } else {
//       throw Exception('Failed to login');
//     }
//   }
//
//   Future<void> saveCredentials(String email, String password) async {
//     final prefs = await SharedPreferences.getInstance();
//     prefs.setString('email', email);
//     prefs.setString('password', password);
//   }
//
//   Future<Map<String, String>> loadCredentials() async {
//     final prefs = await SharedPreferences.getInstance();
//     return {
//       'email': prefs.getString('email') ?? '',
//       'password': prefs.getString('password') ?? '',
//     };
//   }
// }
