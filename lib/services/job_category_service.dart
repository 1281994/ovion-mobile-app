import 'dart:convert';
import 'package:http/http.dart' as http;

class JobCategory {
  final int id;
  final String name;
  JobCategory({required this.id, required this.name});
  factory JobCategory.fromJson(Map<String, dynamic> json) => JobCategory(
        id: json['id'],
        name: json['name'],
      );
}

class JobCategoryService {
  static Future<List<JobCategory>> fetchJobCategories() async {
    // print('Llamando a la API de sectores...');
    final response = await http.get(
      Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetJobCategories'),
    );
    // print('Status code: ${response.statusCode}');
    // print('Body: ${response.body}');
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      // print('Data decodificada: $data');
      return data.map((e) => JobCategory.fromJson(e)).toList();
    }
    throw Exception('Error loading job categories');
  }
}