import 'dart:convert';
import 'package:http/http.dart' as http;

class WorkAvailability {
  final int id;
  final String name;
  WorkAvailability({required this.id, required this.name});
  factory WorkAvailability.fromJson(Map<String, dynamic> json) => WorkAvailability(
    id: json['id'],
    name: json['name'],
  );
}

class WorkAvailabilityService {
  static Future<List<WorkAvailability>> fetchWorkAvailabilities() async {
    final url = Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetWorkAvailabilities');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => WorkAvailability.fromJson(e)).toList();
    }
    throw Exception('Error al cargar disponibilidades de trabajo');
  }
}
