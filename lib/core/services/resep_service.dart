import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../constants/resep_model.dart';
import 'api_service.dart';

class ResepService {
  static final ResepService _instance = ResepService._internal();
  factory ResepService() => _instance;
  ResepService._internal();

  final ApiService _apiService = ApiService();

  // Helper untuk Header JSON yang aman
  Map<String, String> _getJsonHeaders(String? token) {
    return {
      ..._apiService.getHeaders(token: token),
      'Content-Type': 'application/json',
    };
  }

  // 1. Ambil daftar semua resep
  Future<List<Resep>> getAllResep({String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resepEndpoint}'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] is List) {
        final List<dynamic> resepList = responseBody['data'];
        return resepList.map((json) => Resep.fromJson(json)).toList();
      }
      return []; // Return kosong jika data null/kosong
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // 2. Ambil resep berdasarkan ID
  Future<Resep> getResepById(int id, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resepEndpoint}/$id'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] is Map<String, dynamic>) {
        return Resep.fromJson(responseBody['data']);
      }
      throw ApiException('Data resep tidak ditemukan', response.statusCode);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // 3. Buat Resep Terstruktur (FIXED & IMPROVED)
  Future<bool> createResepStructured({
    required String token,
    required List<Map<String, dynamic>> items,
    int? consultationId,
    String? notes, // ✅ TAMBAHAN: Parameter Notes
    String? initialDiagnosis, // ✅ TAMBAHAN: Parameter Diagnosis
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resepEndpoint}'),
        headers: _getJsonHeaders(token), // ✅ Menggunakan helper header yang aman
        body: jsonEncode({
          'consultation_id': consultationId,
          'initial_diagnosis': initialDiagnosis, // ✅ Dikirim ke Backend
          'notes': notes, // ✅ Dikirim ke Backend
          'items': items,
        }),
      );

      final responseBody = _apiService.handleResponse(response);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (responseBody is Map && responseBody['success'] == true) {
          return true;
        }
      }

      throw ApiException(
        responseBody['message'] ?? 'Gagal membuat resep',
        response.statusCode,
      );
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Error Handler Terpusat
  void _handleError(dynamic e) {
    if (e is ApiException) return;
    if (e is SocketException) {
      throw ApiException('Tidak ada koneksi internet.', 0);
    }
    throw ApiException('Terjadi kesalahan: $e', 0);
  }
}