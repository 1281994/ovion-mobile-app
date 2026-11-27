import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/labor_report_model.dart';

class LaborReportService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Admin/LaborReport';

  static Future<LaborReportResponse?> getLaborReport({
    required String token,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String query = '';
    if (startDate != null && endDate != null) {
      final start = DateFormat('yyyy-MM-dd').format(startDate);
      final end = DateFormat('yyyy-MM-dd').format(endDate);
      query = '?startDate=$start&endDate=$end';
    }

    final uri = Uri.parse('$_baseUrl$query');

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'accept': '*/*',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = json.decode(response.body);
        return LaborReportResponse.fromJson(decoded);
      } else {
        // print('Error fetching labor report: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      // print('Error fetching labor report: $e');
      return null;
    }
  }
}
