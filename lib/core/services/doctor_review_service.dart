import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/consultation.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';
import 'auth_service.dart';

class DoctorReviewService {
  final ApiService _apiService = ApiService();

  // Mendapatkan rata-rata rating dokter
  Future<Map<String, dynamic>> getAverageRatingByDoctor({
    required int doctorId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctors/$doctorId/average-rating'),
        headers: _apiService.getHeaders(token: await _getToken()),
      );

      return _apiService.handleResponse(response);
    } catch (e) {
      rethrow;
    }
  }

  // Mendapatkan semua review untuk suatu dokter
  Future<List<Consultation>> getReviewsByDoctor({
    required int doctorId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctors/$doctorId/reviews'),
        headers: _apiService.getHeaders(token: await _getToken()),
      );

      final result = _apiService.handleResponse(response);

      if (result['data'] is List) {
        return (result['data'] as List)
            .map((json) => Consultation.fromJson(json))
            .toList();
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Mendapatkan jumlah total review untuk dokter
  Future<int> getTotalReviewsCountByDoctor({
    required int doctorId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctors/$doctorId/reviews-count'),
        headers: _apiService.getHeaders(token: await _getToken()),
      );

      final result = _apiService.handleResponse(response);
      return result['total_reviews'] ?? 0;
    } catch (e) {
      rethrow;
    }
  }

  // Helper untuk mendapatkan token dari storage
  Future<String?> _getToken() async {
    final authService = AuthService();
    await authService.loadAuthData(); // Load auth data dari shared preferences
    return authService.getAccessToken();
  }
}