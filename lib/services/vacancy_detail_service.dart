import 'dart:convert';
import 'package:http/http.dart' as http;

class VacancyDetail {
  final String vacancyId;
  final String vacancyTitle;
  final String description;
  final String location;
  final String city;
  final String state;
  final String? enterprise;
  final String? jobCategory;
  final String? workAvailability;
  final String? approvedAt;
  final int? requiredPositions;
  final String? availability;
  final List<String>? physicalRequirements;

  VacancyDetail({
    required this.vacancyId,
    required this.vacancyTitle,
    required this.description,
    required this.location,
    required this.city,
    required this.state,
  this.enterprise,
  this.jobCategory,
  this.workAvailability,
    this.approvedAt,
    this.requiredPositions,
    this.availability,
    this.physicalRequirements,
  });

  factory VacancyDetail.fromJson(Map<String, dynamic> json) {
    return VacancyDetail(
      vacancyId: json['vacancyId'] ?? '',
      vacancyTitle: json['vacancyTitle'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      enterprise: json['enterprise'],
      jobCategory: json['jobCategory'],
      workAvailability: json['workAvailability'] != null ? json['workAvailability']['name'] : null,
      approvedAt: json['approvedAt'],
      requiredPositions: json['requiredPositions'] is int ? json['requiredPositions'] : int.tryParse(json['requiredPositions']?.toString() ?? ''),
      availability: json['availability'] ?? '',
      physicalRequirements: (json['physicalRequirements'] as List?)?.map((e) => e is String ? e : (e['name'] ?? '').toString()).toList(),
    );
  }
}

class VacancyDetailService {
  static const String baseUrl = 'https://ovion-rest.azurewebsites.net/api/Platform/GetVacancyDetail';

  static Future<VacancyDetail> getVacancyDetail(String vacancyId) async {
    final uri = Uri.parse('$baseUrl?vacancyId=$vacancyId');
      // print('Llamando a la API de detalle: ' + uri.toString());
    final response = await http.get(uri);
      // print('Código de respuesta: ' + response.statusCode.toString());
      // print('Body de respuesta: ' + response.body);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final detailJson = data['data'] ?? data;
        // print('JSON usado para VacancyDetail: ' + detailJson.toString());
      return VacancyDetail.fromJson(detailJson);
    } else {
      throw Exception('Error getting vacancy details');
    }
  }
}
