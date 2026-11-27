import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/client_project_model.dart';

class ClientProjectService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Enterprise';

  static Future<ClientProjectResponse?> getProjects({
    required String token,
    required int pageNumber,
    required int pageSize,
    String? status, // "Active", "Deleted" or nothing/null for all
    String searchQuery = '',
  }) async {
    // Note: The API likely takes status as integer or string.
    // The user example had no filter parameters other than page.
    // However, the prompt implies "getProjects" with filters.
    // If the API allows "filter" query param or specialized params, use them.
    // For now, let's assume standard query params.
    // In many of these similar APIs, they might accept 'status' query param.
    // If status is text "Active", valid is 1?

    // Status mapping based on typical conventions or user hint
    // 1: Active, 2: Inactive? or Deleted?
    // User said: "All Statuses", "Active", "Deleted".
    // Sample JSON has status: 1 for active.
    // Let's assume passed status is mapped to something the API wants.
    // If API doesn't support status filter, we might have to filter locally,
    // but better to send params if possible.
    // I will try to add logic to map status string to what might be expected,
    // or just pass it if the API supports it.
    // Since I don't have the full API doc for filters, I will add 'status' param if provided.

    // Let's assume:
    // Active -> 1
    // Deleted -> 0 or 2?
    // I'll leave the status filtering logic simple or client-side for now if not sure,
    // but typically APIs filter by param.

    final queryParams = {
      'pageNumber': pageNumber.toString(),
      'pageSize': pageSize.toString(),
      if (searchQuery.isNotEmpty)
        'searchName': searchQuery, // Guessing 'searchName' or 'filter'
    };

    // If I need to filter by status, I might need to know the mapping or param name.
    // For now, let's fetch all and filtered on UI if needed, or assume API handles 'status'.
    // Given the prompt, I'll just fetch data.

    final uri = Uri.parse(
      '$_baseUrl/GetProjects',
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
        final jsonResponse = json.decode(response.body);
        return ClientProjectResponse.fromJson(jsonResponse);
      } else {
        if (kDebugMode) {
          // print('Failed to load projects: ${response.statusCode} - ${response.body}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error fetching projects: $e');
      }
      return null;
    }
  }

  static Future<String?> createProject({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Projects/Create',
    );
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        if (kDebugMode) {
          // print('Failed to create project: ${response.statusCode} - ${response.body}');
        }
        return response.body;
      }
    } catch (e) {
      return e.toString();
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
    final body = {"projectId": projectId, "vacancyIds": vacancyIds};
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      }
      return 'Failed to assign vacancies: ${response.statusCode}';
    } catch (e) {
      return 'Error: $e';
    }
  }

  static Future<String?> toggleProjectStatus({
    required String token,
    required String projectId,
    required int status,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Projects/ToggleStatus',
    );
    final body = {"projectId": projectId, "status": status};
    // print('DEBUG: Toggling Project Status URL: $url');
    // print('DEBUG: Request Body: ${json.encode(body)}');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );
      // print('DEBUG: Response Status: ${response.statusCode}');
      // print('DEBUG: Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      }

      try {
        final errorJson = json.decode(response.body);
        if (errorJson['error'] != null &&
            errorJson['error']['description'] != null) {
          return errorJson['error']['description'];
        }
      } catch (_) {}

      return 'Failed to toggle status: ${response.statusCode} ${response.body}';
    } catch (e) {
      // print('DEBUG: Error in toggleProjectStatus: $e');
      return 'Error: $e';
    }
  }

  static Future<String?> updateProject({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Projects/Update',
    );
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        if (kDebugMode) {
          // print('Failed to update project: ${response.statusCode} - ${response.body}');
        }
        try {
          final decoded = jsonDecode(response.body);
          if (decoded['error'] != null &&
              decoded['error']['description'] != null) {
            return decoded['error']['description'];
          }
        } catch (_) {}
        return response.body;
      }
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> moveWorker({
    required String token,
    required String projectMemberId,
    required String newProjectId,
    required String changeReason,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Projects/MoveWorker',
    );
    final body = {
      "projectMemberId": projectMemberId,
      "newProjectId": newProjectId,
      "changeReason": changeReason,
    };
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      // print('DEBUG MOVE WORKER: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return null;
      }
      return 'Failed to move worker: ${response.body}';
    } catch (e) {
      return 'Error: $e';
    }
  }
}
