import 'dart:convert';
import 'package:flutter/foundation.dart';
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
      print('!!! BANNER REQUEST URL: $url');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // Kirim token jika ada
        },
      );

      print('!!! BANNER STATUS CODE: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          List data = jsonResponse['data'];
          return data.map((item) => BannerModel.fromJson(item)).toList();
        } else {
          print('!!! BANNER API FALSE: ${jsonResponse['message']}');
          throw Exception('API Success is false: ${jsonResponse['message']}');
        }
      } else {
        print('!!! BANNER BODY: ${response.body}');
        throw Exception('Server Error ${response.statusCode}');
      }
    } catch (e) {
      print("!!! ERROR FETCH BANNER: $e");
      debugPrint("Error Fetch Banner: $e");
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
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          return BannerModel.fromJson(jsonResponse['data']);
        }
      }
      throw Exception(
        'Gagal memuat detail banner: Status ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Gagal memuat detail: $e');
    }
  }
}
