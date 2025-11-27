import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/article_model.dart';

class ArticleApiService {
  // Ambil semua artikel
  Future<List<ArticleModel>> fetchArticles() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/articles');

    // AMBIL TOKEN DARI SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');

    try {
      // Tambahkan headers Accept: application/json
      final response = await http.get(
        url,
        // KIRIM HEADER AUTHENTICATION
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', // Kirim token jika ada
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          List data = jsonResponse['data'];
          return data.map((item) => ArticleModel.fromJson(item)).toList();
        } else {
          throw Exception('API Success is false: ${jsonResponse['message']}');
        }
      } else {
        // Jika error 500, body akan berisi pesan error JSON yang jelas sekarang
        throw Exception('Server Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Gagal memuat artikel: $e');
    }
  }

  // Ambil detail artikel
  Future<ArticleModel> fetchArticleDetail(int id) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/articles/$id');
    // AMBIL TOKEN DARI SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    try {
      final response = await http.get(
        url,
        // KIRIM HEADER AUTHENTICATION
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', 
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          return ArticleModel.fromJson(jsonResponse['data']);
        }
      }
      throw Exception('API Success is false');
    } catch (e) {
      throw Exception('Gagal memuat detail: $e');
    }
  }
}