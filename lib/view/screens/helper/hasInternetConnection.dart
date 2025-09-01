import 'package:http/http.dart' as http;

Future<bool> hasInternetConnection() async {
  final Uri apiUrl = Uri.parse('https://1.1.1.1');

  try {
    final response = await http.get(apiUrl);

    print('➡️ API Request Status: ${response.statusCode}');

    if (response.statusCode == 200) {
      print("✅ Internet available: true");
      return true;
    } else {
      print("❌ Internet available: false (Status Code: ${response.statusCode})");
      return false;
    }
  } catch (e) {
    print("❌ Internet available: false (Error: $e)");
    return false;
  }
}