import 'dart:convert';
import 'package:http/http.dart' as http;

class SupervisorFeedbackService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Supervisor/Employees/Feedback';

  static Future<String?> addFeedback({
    required String token,
    required String hireId,
    required int rating,
    required String comment,
  }) async {
    final uri = Uri.parse('$_baseUrl/Add');
    final body = {"hireId": hireId, "rating": rating, "comment": comment};

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json-patch+json',
          'Authorization': 'Bearer $token',
          'accept': '*/*',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      } else {
        return _parseError(response);
      }
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static Future<String?> updateFeedback({
    required String token,
    required String
    hireId, // Assuming hireId is enough, or maybe feedbackId? Sticking to hireId as primary key for now.
    required int rating,
    required String comment,
    String? feedbackId, // Optional, in case the API needs it
  }) async {
    final uri = Uri.parse('$_baseUrl/Update');
    final Map<String, dynamic> body = {
      "hireId": hireId,
      "rating": rating,
      "comment": comment,
    };

    // If feedbackId is required by backend, we might need to add it.
    // Usually "Update" implies modifying an existing resource.
    if (feedbackId != null && feedbackId.isNotEmpty) {
      body["feedbackId"] = feedbackId;
    }

    try {
      // Using PUT for update usually, sometimes POST.
      // User didn't specify, but REST standards suggest PUT.
      // If failed with 405 Method Not Allowed, we can try POST.
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json-patch+json',
          'Authorization': 'Bearer $token',
          'accept': '*/*',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return null; // Success
      } else {
        return _parseError(response);
      }
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static String _parseError(http.Response response) {
    // print('Feedback Error: ${response.statusCode} - ${response.body}');
    try {
      final decoded = json.decode(response.body);
      if (decoded['description'] != null) {
        return decoded['description'];
      }
      if (decoded['title'] != null) {
        if (decoded['errors'] != null) {
          return "${decoded['title']}: ${decoded['errors'].toString()}";
        }
        return decoded['title'];
      }
    } catch (_) {}
    return 'Error ${response.statusCode}: Failed to save feedback.';
  }
}
