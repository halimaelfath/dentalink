import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/models/service.dart';

class ServiceApi {
  /// GET /services
  static Future<List<Service>> getServices() async {
    final uri = Uri.parse(ApiConstants.baseUrl + ApiConstants.servicesEndpoint);

    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List data = body['data'] ?? [];
      return data.map((e) => Service.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mengambil daftar layanan: ${response.statusCode}');
    }
  }
}
