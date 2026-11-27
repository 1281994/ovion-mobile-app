import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/supervisor_per_diem_model.dart';

class SupervisorPerDiemsService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Supervisor/PerDiems';

  static Future<PerDiemResponse?> getByEmployee({
    required String token,
    required String hireId,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final uri = Uri.parse('$_baseUrl/GetByEmployee').replace(
      queryParameters: {
        'hireId': hireId,
        'pageNumber': pageNumber.toString(),
        'pageSize': pageSize.toString(),
      },
    );

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        return PerDiemResponse.fromJson(decoded);
      } else {
        // print('Error fetching per diems: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      // print('Error fetching per diems: $e');
      return null;
    }
  }

  static Future<String?> createPerDiems({
    required String token,
    required List<String> hiresId,
    required String? startDate,
    required String? endDate,
    required double totalAmount,
    required String comment,
  }) async {
    final uri = Uri.parse('$_baseUrl/Create');

    final Map<String, dynamic> body = {
      "hiresId": hiresId,
      "startDate": startDate,
      "endDate": endDate,
      "totalAmount": totalAmount,
      "comment": comment,
    };

    return _submitRequest(uri, token, body);
  }

  static Future<String?> updatePerDiem({
    required String token,
    required String perDiemId,
    required String date,
    required double totalAmount,
    required String comment,
  }) async {
    final uri = Uri.parse('$_baseUrl/Update');

    final Map<String, dynamic> body = {
      "perDiemId": perDiemId,
      "date": date,
      "totalAmount": totalAmount,
      "comment": comment,
    };

    try {
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return null; // Success
      } else {
        return _parseError(response);
      }
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  static Future<String?> deletePerDiem({
    required String token,
    required String perDiemId,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/Delete',
    ).replace(queryParameters: {'perDiemId': perDiemId});

    try {
      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        return _parseError(response);
      }
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  static Future<String?> _submitRequest(
    Uri uri,
    String token,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        return _parseError(response);
      }
    } catch (e) {
      // print('Error request: $e');
      return 'An unexpected error occurred: $e';
    }
  }

  static String _parseError(http.Response response) {
    // print('Error per diems: ${response.statusCode} - ${response.body}');
    try {
      final decoded = json.decode(response.body);
      if (decoded['errors'] != null && decoded['errors'] is List) {
        final errors = (decoded['errors'] as List)
            .map((e) => e['description'].toString())
            .join('\n');
        if (errors.isNotEmpty) return errors;
      }
      if (decoded['description'] != null) {
        return decoded['description'];
      }
    } catch (_) {}
    return 'Request failed with status ${response.statusCode}';
  }
}
