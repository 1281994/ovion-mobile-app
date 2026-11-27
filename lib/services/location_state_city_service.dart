import 'dart:convert';
import 'package:http/http.dart' as http;

class StateModel {
  final String name;
  final String code;
  StateModel({required this.name, required this.code});
}

class CityModel {
  final int id;
  final String name; // Using 'code' from API as the name/label
  CityModel({required this.id, required this.name});
}

class LocationService {
  static Future<List<StateModel>> fetchStates() async {
    final url = Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetStates');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => StateModel(
        name: e['name'].toString(),
        code: e['code'].toString(),
      )).toList();
    }
    throw Exception('Error loading states');
  }

  static Future<List<CityModel>> fetchCitiesByState(String stateCode, {int pageNumber = 1, int pageSize = 1000}) async {
    // Increased pageSize to try and get all cities for lookup, explicit param name fix
    final url = Uri.parse('https://ovion-rest.azurewebsites.net/api/Platform/GetCitiesByState?pageNumber=$pageNumber&pageSize=$pageSize&stateCode=$stateCode');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      // The API returns { data: [...], ... }
      if (jsonResponse is Map && jsonResponse['data'] is List) {
         final List<dynamic> data = jsonResponse['data'];
         return data.map((e) => CityModel(
           id: int.parse(e['id'].toString()),
           name: e['code'].toString(), // API returns city name in 'code' field
         )).toList();
      }
      return [];
    }
    throw Exception('Error loading cities');
  }
}
