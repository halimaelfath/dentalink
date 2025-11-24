import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/video_model.dart';

class VideoApiService {
  // Ambil video
  Future<List<VideoModel>> fetchVideos() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/videos');
    print("DEBUG: Requesting Video -> $url");

    // AMBIL TOKEN DARI HP
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    try {
      final response = await http.get(
        url,
        // KIRIM HEADER AUTHENTICATION
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', // Kirim token jika ada
        },
      );
      
      print("DEBUG: Video Status Code -> ${response.statusCode}");
      print("DEBUG: Video Body -> ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          List data = jsonResponse['data'];
          return data.map((item) => VideoModel.fromJson(item)).toList();
        } else {
           throw Exception('API Success is false');
        }
      } else {
        throw Exception('Server Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print("DEBUG: Error di fetchVideos -> $e");
      throw Exception('Gagal memuat video: $e');
    }
  }
}