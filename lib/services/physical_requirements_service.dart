import 'dart:convert';
import 'package:http/http.dart' as http;

class PhysicalRequirement {
  final int id;
  final String type;
  final String description;
  PhysicalRequirement({required this.id, required this.type, required this.description});
  factory PhysicalRequirement.fromJson(Map<String, dynamic> json) => PhysicalRequirement(
    id: json['id'],
    type: json['type'],
    description: json['description'],
  );
}

class PhysicalRequirementsService {
  static Future<List<PhysicalRequirement>> fetchPhysicalRequirements() async {
    final url = Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetPhysicalRequirements');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => PhysicalRequirement.fromJson(e)).toList();
    }
    throw Exception('Error loading physical requirements');
  }
}
