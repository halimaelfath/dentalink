// lib/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../../features/patient/education/presentation/pages/education_models.dart';

class ApiService {
  // Ambil semua artikel
  Future<List<ArticleModel>> fetchArticles() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/articles'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        List data = jsonResponse['data'];
        return data.map((item) => ArticleModel.fromJson(item)).toList();
      }
    }
    throw Exception('Gagal memuat artikel');
  }

  // Ambil detail artikel (untuk konten HTML)
  Future<ArticleModel> fetchArticleDetail(int id) async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/articles/$id'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        return ArticleModel.fromJson(jsonResponse['data']);
      }
    }
    throw Exception('Gagal memuat detail artikel');
  }

  // Ambil video
  Future<List<VideoModel>> fetchVideos() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/videos'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        List data = jsonResponse['data'];
        return data.map((item) => VideoModel.fromJson(item)).toList();
      }
    }
    throw Exception('Gagal memuat video');
  }
}