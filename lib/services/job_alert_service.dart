import 'dart:convert';
import 'package:http/http.dart' as http;

class JobAlertService {
  static const String _baseUrl = 'ovion-rest.azurewebsites.net';

  static Future<Map<String, dynamic>?> getNotification({
    required String token,
    required String userId,
  }) async {
    final url = Uri.https(_baseUrl, '/api/Applicants/GetDefaultNotification', {
      'id': userId,
    });
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else if (response.statusCode == 404) {
        // Puede que no tenga notificacion crada aun
        return null;
      } else {
        throw Exception('${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      // print('GetNotification Error: $e');
      rethrow;
    }
  }

  static Future<bool> updateNotification({
    required String token,
    required String id,
    required String keyWord,
    required String location,
    required int workAvailability,
    required int jobCategory,
    required String state,
    required int frequency,
    required int status,
  }) async {
    final url = Uri.https(_baseUrl, '/api/Applicants/UpdateNotification');

    final body = json.encode({
      "id": id,
      "keyWord": keyWord,
      "location": location,
      "workAvailability": workAvailability,
      "jobCategory": jobCategory,
      "frequency": frequency,
      "state": state, // Envía el código del estado
      "status": status,
    });

    // print('Sending UpdateNotification Body: $body');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Asegura el token en los headers
        },
        body: body,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        final errorMsg =
            '${response.statusCode}: ${response.reasonPhrase}\n${response.body}';
        // print('UpdateNotification Error: $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      // print('UpdateNotification Exception: $e');
      rethrow;
    }
  }

  static Future<bool> createNotification({
    required String token,
    required String
    applicantId, // Se pide pero probaremos si se envía en el body o no
    required String keyWord,
    required String location,
    required int workAvailability,
    required int jobCategory,
    required String state,
    required int frequency,
    required int status,
  }) async {
    final url = Uri.https(_baseUrl, '/api/Applicants/CreateNotification');

    final body = json.encode({
      "applicantId": applicantId, // Probable nombre del campo para vincularlo
      "keyWord": keyWord,
      "location": location,
      "workAvailability": workAvailability,
      "jobCategory": jobCategory,
      "frequency": frequency,
      "state": state,
      "status": status,
    });

    // print('Sending CreateNotification Body: $body');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final errorMsg =
            '${response.statusCode}: ${response.reasonPhrase}\n${response.body}';
        // print('CreateNotification Error: $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      // print('CreateNotification Exception: $e');
      rethrow;
    }
  }
}
