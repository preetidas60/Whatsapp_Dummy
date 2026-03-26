import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl = "http://localhost:8080";

  static String? jwtToken;

  /// STEP 1 → INIT AUTH
  static Future<void> initAuth() async {

  final response = await http.post(
    Uri.parse("$baseUrl/api/v1/auth/init"),
    headers: {
      "X-journey-name": "whatsapp-auth"
    },
  );

  print("INIT STATUS: ${response.statusCode}");
  print("INIT BODY: ${response.body}");

  if (response.statusCode != 200) {
    throw Exception("Init API failed");
  }

  final data = jsonDecode(response.body);

  jwtToken = data["data"]["accessToken"];

  print("JWT TOKEN: $jwtToken");
}

  /// STEP 2 → REGISTER DEVICE
  static Future<String> registerDevice(
      String mobile,
      String deviceId,
      String deviceModel
      ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/api/v1/whatsapp/register"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwtToken",
        "User-Agent": "FlutterDummyWhatsApp"
      },
      body: jsonEncode({
        "mobileNumber": mobile,
        "deviceId": deviceId,
        "deviceModel": deviceModel
      }),
    );

    return response.body.replaceAll('"', '');
  }

  /// APPROVE LOGIN
  static Future<void> approveLogin(
      String sessionId,
      String deviceToken,
      bool approved
      ) async {

    await http.post(
      Uri.parse("$baseUrl/api/v1/whatsapp/approve"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwtToken"
      },
      body: jsonEncode({
        "sessionId": sessionId,
        "deviceToken": deviceToken,
        "approved": approved
      }),
    );
  }
}