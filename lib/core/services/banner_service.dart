import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
// Asumsikan path dan model sudah benar
import '../constants/api_constants.dart';
import '../models/banner_model.dart';

class BannerApiService {
  // Ambil semua banner
  Future<List<BannerModel>> fetchBanners() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/banners');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', // Kirim token jika ada
        },
      );

      print("Banner Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          List data = jsonResponse['data'];
          return data.map((item) => BannerModel.fromJson(item)).toList();
        } else {
          throw Exception('API Success is false: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Server Error ${response.statusCode}');
      }
    } catch (e) {
      print("Error Fetch Banner: $e");
      throw Exception('Gagal memuat banner: $e');
    }
  }

  // Ambil detail banner
  Future<BannerModel> fetchBannerDetail(int id) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/banners/$id');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', 
        },
      );
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          return BannerModel.fromJson(jsonResponse['data']);
        }
      }
      throw Exception('Gagal memuat detail banner: Status ${response.statusCode}');
    } catch (e) {
      throw Exception('Gagal memuat detail: $e');
    }
  }
}