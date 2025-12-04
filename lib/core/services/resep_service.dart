import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../constants/resep_model.dart';
import 'api_service.dart';

class ResepService {
  static final ResepService _instance = ResepService._internal();
  factory ResepService() => _instance;
  ResepService._internal();

  final ApiService _apiService = ApiService();

  // Ambil daftar semua resep
  Future<List<Resep>> getAllResep({String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resepEndpoint}'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] != null && responseBody['data'] is List) {
        final List<dynamic> resepList = responseBody['data'];
        return resepList.map((json) => Resep.fromJson(json)).toList();
      } else {
        throw ApiException('Format data resep tidak valid', response.statusCode);
      }
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal mengambil daftar resep. Periksa koneksi internet Anda.',
        0,
      );
    }
  }

  // Ambil resep berdasarkan ID
  Future<Resep> getResepById(int id, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resepEndpoint}/$id'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] != null && responseBody['data'] is Map<String, dynamic>) {
        return Resep.fromJson(responseBody['data']);
      } else {
        throw ApiException('Data resep tidak ditemukan', response.statusCode);
      }
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal mengambil detail resep. Periksa koneksi internet Anda.',
        0,
      );
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}