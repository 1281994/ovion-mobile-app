import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/client_project_model.dart';
import 'package:flutter/foundation.dart';

class ClientTeamService {
  static const String _baseUrl = 'https://ovion-rest.azurewebsites.net/api/Enterprise';

  static Future<List<ClientProject>> getProjects(String token) async {
    // Note: User provided query params example ?pageNumber=1&pageSize=500, adding them to be safe
    final url = Uri.parse('$_baseUrl/GetProjects?pageNumber=1&pageSize=500'); 
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        // User JSON structure is { "data": [ ... ] }
        if (jsonResponse.containsKey('data')) {
           final List<dynamic> data = jsonResponse['data'];
           return data.map((json) => ClientProject.fromJson(json)).toList();
        } 
        return [];
      } else {
        if (kDebugMode) {
          print('Failed to fetch projects: ${response.statusCode}');
        }
        return [];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching projects: $e');
      }
      return [];
    }
  }
  static Future<List<ClientProject>> getProjectsArray(String token) async {
    final url = Uri.parse('$_baseUrl/GetProjectsArray');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final dynamic jsonResponse = json.decode(response.body);
        List<dynamic>? data;
        
        if (jsonResponse is List) {
          data = jsonResponse;
        } else if (jsonResponse is Map<String, dynamic> && jsonResponse.containsKey('data')) {
           data = jsonResponse['data'];
        }

        if (data != null) {
           return data.map((json) => ClientProject.fromJson(json)).toList();
        }
        return [];
      } else {
        if (kDebugMode) {
          print('Failed to fetch projects array: ${response.statusCode}');
        }
        return [];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching projects array: $e');
      }
      return [];
    }
  }
}
