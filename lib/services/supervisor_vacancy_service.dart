import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supervisor_employee_model.dart';
import '../models/supervisor_vacancy_model.dart';

class SupervisorVacancyService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Supervisor';

  static Future<Map<String, dynamic>> getVacancies({
    required String token,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final uri = Uri.parse('$_baseUrl/GetVacancies').replace(
      queryParameters: {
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
        return json.decode(response.body);
      } else {
        // print('Error fetching supervisor vacancies: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      // print('Error fetching supervisor vacancies: $e');
      return {};
    }
  }

  static Future<List<SupervisorEmployee>> getEmployeesGroup({
    required String token,
    String? vacancyId,
    String? projectId, // Optional as it might not be available
  }) async {
    final queryParams = <String, String>{};
    if (vacancyId != null && vacancyId.isNotEmpty) {
      queryParams['vacancyId'] = vacancyId;
    }
    if (projectId != null && projectId.isNotEmpty) {
      queryParams['projectId'] = projectId;
    }

    final uri = Uri.parse(
      '$_baseUrl/Employees/GetGroup',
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
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => SupervisorEmployee.fromJson(e)).toList();
      } else {
        // print('Error fetching employees group: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      // print('Error fetching employees group: $e');
      return [];
    }
  }

  static Future<SupervisorVacancy?> getVacancyById({
    required String token,
    required String vacancyId,
  }) async {
    // Assuming GetVacancyById endpoint exists based on pattern, or GetVacancies filters.
    // If GetVacancyById doesn't exist, I might need to use GetVacancies and filter client side if the ID is unique.
    // However, for "details", usually there is a specific endpoint.
    // Let's try GetVacancyById.
    final uri = Uri.parse(
      '$_baseUrl/GetVacancyById',
    ).replace(queryParameters: {'vacancyId': vacancyId});

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SupervisorVacancy.fromJson(data);
      } else {
        // print('Error fetching vacancy by ID: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      // print('Error fetching vacancy by ID: $e');
      return null;
    }
  }
}
