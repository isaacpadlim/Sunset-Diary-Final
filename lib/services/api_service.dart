import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://lightapps-sunseydiary-api.e8y8er.easypanel.host',
  );

  final http.Client _client = http.Client();

  Future<List<Map<String, dynamic>>> getSunsets() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/api/sunsets'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Error HTTP: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception('No se pudieron consultar los atardeceres');
      }

      return (data['data'] as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (e) {
      throw Exception('Error al consultar la API: $e');
    }
  }

  Future<Map<String, dynamic>> saveSunset(
      Map<String, dynamic> sunset,
      ) async {
    try {
      final response = await _client
          .post(
        Uri.parse('$baseUrl/api/sunsets'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(sunset),
      )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 201) {
        throw Exception('Error HTTP: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception('No se pudo guardar el atardecer');
      }

      return Map<String, dynamic>.from(data['data'] as Map);
    } catch (e) {
      throw Exception('Error al guardar en la API: $e');
    }
  }

  Future<Map<String, dynamic>> updateSunset(
      int id,
      Map<String, dynamic> sunset,
      ) async {
    try {
      final response = await _client
          .put(
        Uri.parse('$baseUrl/api/sunsets/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(sunset),
      )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Error HTTP: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception('No se pudo actualizar el atardecer');
      }

      return Map<String, dynamic>.from(data['data'] as Map);
    } catch (e) {
      throw Exception('Error al actualizar en la API: $e');
    }
  }

  Future<void> deleteSunset(int id) async {
    try {
      final response = await _client
          .delete(Uri.parse('$baseUrl/api/sunsets/$id'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Error HTTP: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception('No se pudo eliminar el atardecer');
      }
    } catch (e) {
      throw Exception('Error al eliminar en la API: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
