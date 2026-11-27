import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/labor_report_model.dart';
import 'package:flutter/foundation.dart';

class ClientWorkReportService {
  static const String _baseUrl =
      'https://ovion-rest.azurewebsites.net/api/Admin';

  static Future<List<LaborReportItem>> getLaborReport({
    required String token,
    required DateTime startDate,
    required DateTime endDate,
    int groupMode = 0,
  }) async {
    final startStr = DateFormat('yyyy-MM-dd').format(startDate);
    final endStr = DateFormat('yyyy-MM-dd').format(endDate);

    final url = Uri.parse(
      '$_baseUrl/LaborReport?startDate=$startStr&endDate=$endStr&groupMode=$groupMode',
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
        try {
          final dynamic decoded = json.decode(response.body);
          // Parse using the hierarchical model
          final reportResponse = LaborReportResponse.fromJson(decoded);

          List<LaborReportItem> flattenedItems = [];

          // Flatten hierarchy: Enterprise -> Vacancy -> Worker
          for (var enterprise in reportResponse.enterprises) {
            for (var vacancy in enterprise.vacancies) {
              for (var worker in vacancy.workers) {
                flattenedItems.add(
                  LaborReportItem(
                    enterprise: enterprise.enterpriseName,
                    job: vacancy.projectName,
                    worker: worker.userName,
                    startDate: worker.workedDateStart,
                    endDate: worker.workedDateEnd,
                    regularHours: worker
                        .hours, // 'hours' property in LaborReportWorker maps to regular hours
                    overtimeHours: worker.overtimeHours,
                    perDiem: worker.perDiem,
                  ),
                );
              }
            }
          }

          return flattenedItems;
        } catch (e) {
          if (kDebugMode) {
            // print('Error parsing labor report structure: $e');
          }
          return [];
        }
      } else {
        if (kDebugMode) {
          // print('Failed to fetch labor report: ${response.statusCode}');
        }
        return [];
      }
    } catch (e) {
      if (kDebugMode) {
        // print('Error fetching labor report: $e');
      }
      return [];
    }
  }
}
