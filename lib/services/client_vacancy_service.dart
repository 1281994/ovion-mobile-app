import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/client_vacancy_model.dart';
import '../models/client_vacancy_employee_model.dart';

class ClientVacancyService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Vacancies';

  static Future<dynamic> createVacancy({
    required String token,
    required Map<String, dynamic> body,
    String? enterpriseId,
  }) async {
    final url = Uri.parse('$_baseUrl/Create');

    try {
      // print('DEBUG REQUEST BODY: ${json.encode(body)}');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );
      // print('DEBUG RESPONSE STATUS: ${response.statusCode}');
      // print('DEBUG RESPONSE BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Try to parse the ID from the response
        try {
          if (response.body.isNotEmpty) {
            final decoded = json.decode(response.body);
            if (decoded is Map<String, dynamic> && decoded.containsKey('id')) {
              return decoded['id'];
            }
            // Sometimes it might return the ID as a string directly?
            if (decoded is String) return decoded;
          }
          // If body is empty but status is success, we can't get ID.
          return null;
        } catch (e) {
          // If parsing fails but status is 200/201, assume success?
          // But we need ID.
          // Maybe the response body IS the ID if it's a GUID string?
          return response.body.replaceAll('"', '');
        }
      } else {
        return 'Error: Failed to create vacancy (Status: ${response.statusCode}). Response: ${response.body}';
      }
    } catch (e) {
      return 'Error: Network error: $e';
    }
  }

  static Future<List<ClientVacancy>> getVacanciesArray(String token) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Enterprise/GetVacanciesArray',
    );
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => ClientVacancy.fromJson(json)).toList();
      } else {
        // print('Error fetching vacancies array: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      // print('Error fetching vacancies array: $e');
      return [];
    }
  }

  static Future<String?> assignVacancies({
    required String token,
    required String projectId,
    required List<String> vacancyIds,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Projects/AssignVacancies',
    );
    try {
      final body = {"projectId": projectId, "vacancyIds": vacancyIds};

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      // print('DEBUG ASSIGN VACANCIES STATUS: ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        return 'Error: ${response.body}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  static Future<Map<String, dynamic>> getVacanciesPaginated({
    required String token,
    int pageNumber = 1,
    int pageSize = 10,
    String? status,
    bool? hasProject,
    String? searchTerm,
  }) async {
    // Construct query parameters
    final queryParams = <String, String>{
      'pageNumber': pageNumber.toString(),
      'pageSize': pageSize.toString(),
      if (status != null) 'status': status,
      if (hasProject != null) 'hasProject': hasProject.toString(),
    };

    final uri = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Enterprise/GetVacancies',
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        // print('Error fetching paginated vacancies: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      // print('Error fetching paginated vacancies: $e');
      return {};
    }
  }

  static Future<String?> toggleStatus({
    required String token,
    required String vacancyId,
    required int status,
  }) async {
    final url = Uri.parse('$_baseUrl/ToggleStatus');
    try {
      final body = {"vacancyId": vacancyId, "status": status};

      final response = await http.put(
        // Assuming PUT for updates/toggle
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      // print('DEBUG TOGGLE STATUS: ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  static Future<String?> updateVacancy({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse('$_baseUrl/Update');
    try {
      // print('DEBUG UPDATE VACANCY BODY: ${json.encode(body)}');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      // print('DEBUG UPDATE VACANCY STATUS: ${response.statusCode}');
      // print('DEBUG UPDATE VACANCY RESPONSE: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  static Future<ClientVacancy?> getVacancyById({
    required String token,
    required String vacancyId,
  }) async {
    final url = Uri.parse('$_baseUrl/Get?vacancyId=$vacancyId');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        return ClientVacancy.fromJson(json.decode(response.body));
      }
      // print('GetVacancyById Failed: ${response.statusCode} ${response.body}');
    } catch (e) {
      // print('GetVacancyById Error: $e');
    }
    return null;
  }

  static Future<List<ClientVacancyEmployee>> getEmployeesGroup({
    required String token,
    required String vacancyId,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Supervisor/Employees/GetGroup?vacancyId=$vacancyId',
    );
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // print('DEBUG GET EMPLOYEES: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((json) => ClientVacancyEmployee.fromJson(json))
            .toList();
      } else {
        // print('Error fetching employees group: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      // print('Error fetching employees group: $e');
      return [];
    }
  }
}
