import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/enterprise_settings_model.dart';

class ClientSettingsService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Enterprise/Settings';

  // Get Settings
  static Future<EnterpriseSettings?> getSettings(String token) async {
    final url = Uri.parse('$_baseUrl/Get');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return EnterpriseSettings.fromJson(data);
      } else {
        // print('Failed to load settings: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      // print('Error fetching settings: $e');
      return null;
    }
  }

  // Update Settings
  static Future<bool> updateSettings(
    String token,
    EnterpriseSettings settings,
  ) async {
    final url = Uri.parse('$_baseUrl/Update');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type':
              'application/json', // Using application/json instead of patch+json for simplicity unless failed
          'Authorization': 'Bearer $token',
        },
        body: json.encode(settings.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        // print('Failed to update settings: ${response.statusCode}');
        // print('Body: ${response.body}');
        return false;
      }
    } catch (e) {
      // print('Error updating settings: $e');
      return false;
    }
  }

  // Create Settings (if needed mainly for first time, but logic might vary)
  static Future<bool> createSettings(
    String token,
    EnterpriseSettings settings,
  ) async {
    final url = Uri.parse('$_baseUrl/Create');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(settings.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        // print('Failed to create settings: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      // print('Error creating settings: $e');
      return false;
    }
  }
}
