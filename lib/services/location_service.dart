import 'dart:convert';
import 'package:http/http.dart' as http;

class StateModel {
  final String code;
  final String name;
  StateModel({required this.code, required this.name});
  factory StateModel.fromJson(Map<String, dynamic> json) => StateModel(
    code: json['code'] ?? '',
    name: json['name'] ?? '',
  );
}

class LocationService {
  static Future<List<StateModel>> fetchStates() async {
    final url = Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetStates');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => StateModel.fromJson(e)).toList();
    }
    throw Exception('Error loading states');
  }

  static Future<List<Map<String, dynamic>>> fetchCitiesByState(String stateCode, {int pageNumber = 1, int pageSize = 100}) async {
    final url = Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetCitiesByState?pageNumber=$pageNumber&pageSize=$pageSize&stateCode=$stateCode');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      // Intenta encontrar la lista de ciudades en las claves más comunes
      List<dynamic>? data;
      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded.containsKey('cities')) {
          data = decoded['cities'];
        } else if (decoded.containsKey('result')) {
          data = decoded['result'];
        } else {
            // print('DEBUG: Estructura inesperada en respuesta de ciudades: ' + decoded.toString());
          throw Exception('Unexpected structure in cities response');
        }
      }
      if (data != null) {
        // Mostrar la estructura de cada elemento para depuración
        if (data.isNotEmpty) {
            // print('DEBUG: Primer elemento de la lista de ciudades: ' + data.first.toString());
        } else {
            // print('DEBUG: La lista de ciudades está vacía.')
        }
        // Intentar obtener el id y el nombre de la ciudad usando las claves más comunes
        return data.map((e) {
          if (e is Map<String, dynamic>) {
            final id = e['id']?.toString() ?? '';
            final name = e['name']?.toString() ?? e['code']?.toString() ?? '';
            return {'id': id, 'name': name};
          } else if (e is String) {
            // Si solo es string, usar como nombre y dejar id vacío
            return {'id': '', 'name': e};
          } else {
            return null;
          }
        }).where((element) => element != null).cast<Map<String, dynamic>>().toList();
      } else {
        throw Exception('No cities list found in response');
      }
    }
    throw Exception('Error loading cities');
  }
}
