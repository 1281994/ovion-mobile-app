import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/client_employee_model.dart';

class ClientEmployeeService {
  static const String _baseUrl = 'https://ovion-rest.azurewebsites.net/api/Recruiter';

  static Future<EmployeeResponse?> getEmployees({
    required String token,
    int pageNumber = 1,
    int pageSize = 25,
    String searchQuery = '',
    // Add status filter later if API supports it
  }) async {
    // Construct URL
    // API: /GetApplicants?pageNumber=1&pageSize=25
    // Note: Search query param is not specified in user prompt, but typically 'search' or 'keyword'.
    // Use string interpolation carefully.
    
    final queryParams = {
      'pageNumber': pageNumber.toString(),
      'pageSize': pageSize.toString(),
    };
    if (searchQuery.isNotEmpty) {
      queryParams['keyword'] = searchQuery; // Guessing 'keyword' or 'search'
    }

    final uri = Uri.parse('$_baseUrl/GetApplicants').replace(queryParameters: queryParams);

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
        return EmployeeResponse.fromJson(data);
      } else {
        if (kDebugMode) {
          print('Failed to fetch employees: ${response.statusCode}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching employees: $e');
      }
      return null;
    }
  }
}
