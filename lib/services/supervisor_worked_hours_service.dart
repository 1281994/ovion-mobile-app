import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supervisor_worked_hours_model.dart';

class SupervisorWorkedHoursService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Supervisor/Hours';

  static Future<WorkedHoursResponse?> getByEmployee({
    required String token,
    required String hireId,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final uri = Uri.parse('$_baseUrl/GetByEmployee').replace(
      queryParameters: {
        'hireId': hireId.trim(),
        'pageNumber': pageNumber.toString(),
        'pageSize': pageSize.toString(),
      },
    );

    // print('Fetching worked hours from: $uri');
    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // print('Response status: ${response.statusCode}');
      // print('Response body: ${response.body}'); // Uncomment if body is huge, but we need to see it now.
      // print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final decoded = json.decode(response.body);
          // print('Decoded JSON successfully.');
          return WorkedHoursResponse.fromJson(decoded);
        } catch (e) {
          // print('Error parsing JSON: $e');
          return null;
        }
      } else {
        // print('Error fetching worked hours: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      // print('Error fetching worked hours (Exception): $e');
      return null;
    }
  }

  static Future<String?> deleteHours({
    required String token,
    required List<String> hoursIds,
  }) async {
    final uri = Uri.parse('$_baseUrl/DeleteGroup');

    try {
      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({"hoursId": hoursIds}),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        return 'Failed to delete hours: ${response.statusCode}';
      }
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  static Future<String?> updateIndividual({
    required String token,
    required String hourId,
    required String startTime,
    required String endTime,
    required bool isDriving,
  }) async {
    final uri = Uri.parse('$_baseUrl/UpdateIndividual');

    try {
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          "hourId": hourId,
          "startTime": startTime,
          "endTime": endTime,
          "type": isDriving ? 3 : 1,
        }),
      );

      // print('Update response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        try {
          final body = json.decode(response.body);
          if (body is Map && body.containsKey('description')) {
            return body['description'];
          }
        } catch (_) {}
        return 'Failed to update: ${response.statusCode}';
      }
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }
}
