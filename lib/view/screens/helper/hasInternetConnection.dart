import 'dart:io';

Future<bool> hasInternetConnection() async {
  try {
    final result = await InternetAddress.lookup('google.com');

    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      print("✅ Internet available: true");
      return true;
    }

    print("❌ Internet NOT available: DNS lookup failed");
    return false;

  } on SocketException catch (e) {
    print("❌ Internet NOT available (Socket Exception: $e)");
    return false;

  } catch (e) {
    print("❌ Internet NOT available (Error: $e)");
    return false;
  }
}
