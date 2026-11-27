import 'dart:convert';
import 'package:http/http.dart' as http;

class SystemNotificationService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Notification';

  // GET Notifications
  // Note: Confirming exact endpoint for GET. Assuming 'GetMyNotifications' or similar based on standard patterns.
  // User provided structure implies paging.
  static Future<Map<String, dynamic>> getNotifications({
    required String token,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    // Construct URL with query params
    final uri = Uri.parse('$_baseUrl/GetAll').replace(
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
        // print('Error fetching notifications: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      // print('Error fetching notifications: $e');
      return {};
    }
  }

  // MARK AS READ
  static Future<bool> markAsRead({
    required String token,
    required String notificationId,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/MarkAsRead',
    ).replace(queryParameters: {'Id': notificationId});

    try {
      final response = await http.put(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        // print('Error marking as read: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      // print('Error marking as read: $e');
      return false;
    }
  }

  // GET Notification Details
  static Future<Map<String, dynamic>?> getPostDetails({
    required String token,
    required String postId,
  }) async {
    final uri = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Platform/GetPostDetails',
    ).replace(queryParameters: {'postId': postId});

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
      }
    } catch (e) {
      // print('Error fetching post details: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getVacancyDetails({
    required String token,
    required String vacancyId,
  }) async {
    final uri = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Platform/GetVacancyDetail',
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
        return json.decode(response.body);
      }
    } catch (e) {
      // print('Error fetching vacancy details: $e');
    }
    return null;
  }
}
