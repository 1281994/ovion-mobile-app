import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/client_supervisor_model.dart';

class ClientSupervisorService {
  // Assuming the endpoint is under Enterprise or similar.
  // Based on context, let's try Enterprise/GetSupervisors or adjust as needed.
  // The user didn't specify the exact prefix, but assigned projects implies enterprise context.
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Enterprise';

  static Future<SupervisorResponse?> getSupervisors({
    required String token,
    required int pageNumber,
    required int pageSize,
    String searchQuery = '',
  }) async {
    final queryParams = {
      'pageNumber': pageNumber.toString(),
      'pageSize': pageSize.toString(),
      if (searchQuery.isNotEmpty) 'searchQuery': searchQuery,
    };

    final uri = Uri.parse(
      '$_baseUrl/GetSupervisors',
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

        return SupervisorResponse.fromJson(jsonResponse);
      } else {
        if (kDebugMode) {
          // print('Failed to load supervisors: ${response.statusCode} - ${response.body}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error fetching supervisors: $e');
      }
      return null;
    }
  }

  static Future<String?> createSupervisor({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/CreateEmployee',
    ); // Endpoint from user image
    try {
      // print('Creating Supervisor with body: ${json.encode(body)}');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        if (kDebugMode) {
          // print('Failed to create supervisor: ${response.statusCode} - ${response.body}');
        }
        return response.body; // Return error message
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error creating supervisor: $e');
      }
      return e.toString();
    }
  }

  static Future<String?> updateSupervisor({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/UpdateEmployee',
    ); // Endpoint from user image
    try {
      // print('Updating Supervisor with body: ${json.encode(body)}');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        if (kDebugMode) {
          // print('Failed to update supervisor: ${response.statusCode} - ${response.body}');
        }
        return response.body; // Return error message
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error updating supervisor: $e');
      }
      return e.toString();
    }
  }

  static Future<List<dynamic>> getRoles(String token) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Admin/GetRoles',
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
        final jsonResponse = json.decode(response.body);
        if (jsonResponse is List) return jsonResponse;
        if (jsonResponse is Map && jsonResponse.containsKey('data')) {
          return jsonResponse['data'];
        }
        return [];
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        // print('Error fetching roles: $e');
      }
      return [];
    }
  }

  static Future<String?> toggleStatus({
    required String token,
    required String userId,
    required int status,
  }) async {
    final url = Uri.parse('$_baseUrl/Users/ToggleStatus');
    final body = {"userId": userId, "status": status};
    try {
      if (kDebugMode) {
        // print('Toggling Status: $body');
      }
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        if (kDebugMode) {
          // print('Failed to toggle status: ${response.statusCode} - ${response.body}');
        }
        return response.body;
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error toggling status: $e');
      }
      return e.toString();
    }
  }

  static Future<String?> getSupervisorRoleId(String token) async {
    final roles = await getRoles(token);
    for (var role in roles) {
      // Check for name/roleName, handle variations. Usually 'name'.
      final name = role['name']?.toString().toUpperCase() ?? '';
      if (name == 'SUPERVISOR') {
        return role['id']?.toString() ?? role['roleId']?.toString();
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getSupervisorById(
    String token,
    String userId,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl/GetSupervisorById',
    ).replace(queryParameters: {'userId': userId});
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
        if (kDebugMode) {
          // print('Failed to fetch supervisor by ID: ${response.statusCode}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error fetching supervisor by ID: $e');
      }
      return null;
    }
  }
}
