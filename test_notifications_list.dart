import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main() async {
  const email = 'kevinjair2003@gmail.com';
  const password = 'Kevin.123';
  const baseUrl = 'ovion-rest.azurewebsites.net';

  // print('1. Logging in...');
  final loginUri = Uri.https(baseUrl, '/api/Auth/Login');
  final loginResp = await http.post(
    loginUri,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password}),
  );

  if (loginResp.statusCode != 200) {
    // print('Login failed: ${loginResp.statusCode} ${loginResp.body}');
    return;
  }

  final loginData = jsonDecode(loginResp.body);
  final token = loginData['token'];

  // A simple way to extract userId (sub) from JWT without a library
  final parts = token.split('.');
  final payload = jsonDecode(
    utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
  );
  final userId = payload['sub'] ?? payload['nameid'];
  // print('Logged in. UserId: $userId');

  // print('2. Fetching Notifications List...');
  // The Swagger image shows /api/Applicants/GetNotifications
  // It probably takes 'id' as a query param just like GetDefaultNotification
  final notifUri = Uri.https(baseUrl, '/api/Applicants/GetNotifications', {
    'id': userId,
  });

  await http.get(
    notifUri,
    headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
  );

  // print('Response Status: ${notifResp.statusCode}');
  // print('Response Body: ${notifResp.body}');
}
