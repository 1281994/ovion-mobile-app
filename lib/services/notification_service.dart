import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notification_model.dart';

class NotificationService {
  static const String _baseUrl = 'ovion-rest.azurewebsites.net';

  static Future<List<NotificationModel>> fetchNotifications({
    required String token,
    required String userId,
  }) async {
    final url = Uri.https(_baseUrl, '/api/Applicants/GetNotifications', {
      'id': userId,
    });

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => NotificationModel.fromJson(json)).toList();
      } else {
        throw Exception('${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      // print('FetchNotifications Error: $e');
      rethrow;
    }
  }

  static Future<bool> deleteNotification({
    required String token,
    required String notificationId,
  }) async {
    final url = Uri.https(_baseUrl, '/api/Applicants/DeleteNotification', {
      'notificationId': notificationId,
    });

    try {
      final response = await http.delete(
        url,
        headers: {'Accept': '*/*', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        // print('DeleteNotification Failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      // print('DeleteNotification Error: $e');
      return false;
    }
  }
}
