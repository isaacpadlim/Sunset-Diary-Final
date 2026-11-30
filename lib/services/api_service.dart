
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  final http.Client _client = http.Client();

  Future<List<Map<String, dynamic>>> getSunsets() async {
    final url = Uri.parse('$baseUrl/api/sunsets');

    try {
      final response = await _client.get(url).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode != 200) {
        throw Exception('Error HTTP: ${response.statusCode}');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (json['success'] != true) {
        throw Exception('No se pudieron consultar los atardeceres');
      }

      final data = json['data'] as List<dynamic>;

      return data
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (e) {
      throw Exception('Error al consultar la API: $e');
    }
  }

  Future<Map<String, dynamic>> saveSunset(
      Map<String, dynamic> sunset,
      ) async {
    final url = Uri.parse('$baseUrl/api/sunsets');

    try {
      final response = await _client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(sunset),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 201) {
        throw Exception('Error HTTP: ${response.statusCode}');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (json['success'] != true) {
        throw Exception('No se pudo guardar el atardecer');
      }

      return Map<String, dynamic>.from(json['data'] as Map);
    } catch (e) {
      throw Exception('Error al guardar en la API: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
