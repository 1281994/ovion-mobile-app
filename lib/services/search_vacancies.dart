import 'dart:convert';
import 'package:http/http.dart' as http;

class Vacancy {
  final String vacancyId;
  final String vacancyTitle;
  final String description;
  final String location;
  final String city;
  final String state;
  final String? enterpriseName;
  final String? jobCategory;
  final String? workAvailability;
  final String? approvedAt;

  Vacancy({
    required this.vacancyId,
    required this.vacancyTitle,
    required this.description,
    required this.location,
    required this.city,
    required this.state,
    this.enterpriseName,
    this.jobCategory,
    this.workAvailability,
    this.approvedAt,
  });

  factory Vacancy.fromJson(Map<String, dynamic> json) {
    return Vacancy(
      vacancyId: json['vacancyId'] ?? '',
      vacancyTitle: json['vacancyTitle'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      enterpriseName: json['enterpriseName'],
      jobCategory: json['jobCategory'] != null ? json['jobCategory']['name'] : null,
      workAvailability: json['workAvailability'] != null ? json['workAvailability']['name'] : null,
      approvedAt: json['approvedAt'],
    );
  }
}

class SearchVacanciesService {
  static const String baseUrl = 'https://ovion-rest.azurewebsites.net/api/Platform/SearchVacanciesBy';

  static Future<List<Vacancy>> searchVacancies({
    String? query,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final uri = Uri.parse('$baseUrl?pageNumber=$pageNumber&pageSize=$pageSize${query != null && query.isNotEmpty ? '&search=$query' : ''}');
      // print('Llamando a la API de vacantes: ' + uri.toString());
    final response = await http.get(uri);
      // print('Código de respuesta: ' + response.statusCode.toString());
      // print('Body de respuesta: ' + response.body);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
        // print('JSON decodificado: ' + data.toString());
      final List<dynamic> vacanciesJson = data['data'] ?? [];
        // print('Vacantes encontradas: ' + vacanciesJson.length.toString());
      return vacanciesJson.map((json) => Vacancy.fromJson(json)).toList();
    } else {
        // print('Error al buscar vacantes: ' + response.body);
      throw Exception('Error searching for vacancies');
    }
  }
}
