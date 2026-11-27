import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supervisor_project_model.dart';

class SupervisorProjectService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Supervisor';

  static Future<Map<String, dynamic>> getProjects({
    required String token,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final uri = Uri.parse('$_baseUrl/GetProjects').replace(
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
        // print('Error fetching supervisor projects: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      // print('Error fetching supervisor projects: $e');
      return {};
    }
  }

  static Future<SupervisorProject?> getProjectById(
    String token,
    String projectId,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl/GetProjectById',
    ).replace(queryParameters: {'projectId': projectId});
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
        return SupervisorProject.fromJson(data);
      } else {
        // print('Error fetching project by ID: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      // print('Error fetching project by ID: $e');
      return null;
    }
  }
}
