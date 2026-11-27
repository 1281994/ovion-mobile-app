import 'dart:convert';
import 'package:http/http.dart' as http;

class SupervisorHoursService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Supervisor';

  static Future<String?> addGroupDay({
    required String token,
    required List<String> hiresId,
    required DateTime workingDate,
    required String startTime,
    required String endTime,
    required bool isDriving,
  }) async {
    final uri = Uri.parse('$_baseUrl/Hours/AddGroupDay');

    final body = {
      "hiresId": hiresId,
      "workingDate": workingDate.toIso8601String(),
      "startTime": startTime,
      "endTime": endTime,
      "isDriving": isDriving,
    };

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json-patch+json',
          'Authorization': 'Bearer $token',
          'accept': '*/*',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        // print('Error adding group day: ${response.statusCode} - ${response.body}');
        try {
          final decoded = json.decode(response.body);
          if (decoded['description'] != null) {
            return decoded['description'];
          }
          if (decoded['title'] != null) {
            // Validation errors sometimes have title
            if (decoded['errors'] != null) {
              return "${decoded['title']}: ${decoded['errors'].toString()}";
            }
            return decoded['title'];
          }
        } catch (_) {}
        return 'Error ${response.statusCode}: Failed to save hours.';
      }
    } catch (e) {
      // print('Error adding group day: $e');
      return 'Connection error: $e';
    }
  }
}
