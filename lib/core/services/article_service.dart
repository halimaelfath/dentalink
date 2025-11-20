import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dentalink/core/constants/api_constants.dart';

class ArticleService {
  Future<List<Map<String, dynamic>>> getArticles() async {
    final response =
        await http.get(Uri.parse('${ApiConstants.baseUrl}/article'));

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(decoded['data']);
    } else {
      throw Exception('Failed to fetch article');
    }
  }
}

