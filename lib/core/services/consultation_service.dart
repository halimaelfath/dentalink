import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/consultation.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ConsultationService {
  final ApiService _apiService = ApiService();

  // Memberikan rating dan review untuk konsultasi tertentu
  Future<Map<String, dynamic>> rateConsultation({
    required int consultationId,
    required int rating,
    String? review,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/consultations/$consultationId/rate'),
        headers: _apiService.getHeaders(token: await _getToken()),
        body: json.encode({
          'rating': rating,
          'review': review ?? '',
        }),
      );

      return _apiService.handleResponse(response);
    } catch (e) {
      rethrow;
    }
  }

  // Mengakhiri konsultasi dengan rating dan review (jika disertakan)
  Future<Map<String, dynamic>> endConsultation({
    required int consultationId,
    int? rating,
    String? review,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (rating != null) body['rating'] = rating;
      if (review != null) body['review'] = review;

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/consultations/$consultationId/end'),
        headers: _apiService.getHeaders(token: await _getToken()),
        body: json.encode(body),
      );

      return _apiService.handleResponse(response);
    } catch (e) {
      rethrow;
    }
  }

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

  // Mendapatkan review untuk suatu konsultasi
  Future<Consultation> getConsultationWithReview({
    required int consultationId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/consultations/$consultationId'),
        headers: _apiService.getHeaders(token: await _getToken()),
      );

      final result = _apiService.handleResponse(response);
      return Consultation.fromJson(result['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Mengecek apakah konsultasi sudah direview
  Future<bool> isConsultationReviewed({
    required int consultationId,
  }) async {
    try {
      final consultation = await getConsultationWithReview(consultationId: consultationId);
      // Jika rating tidak null, maka konsultasi sudah direview
      return consultation.rating != null;
    } catch (e) {
      // Jika terjadi error saat mengambil data, asumsikan belum direview
      return false;
    }
  }

  // Mendapatkan semua konsultasi pasien yang telah diakhiri (untuk review)
  Future<List<Consultation>> getPatientConsultations() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/consultations/patient/ended'),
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

  // Mendapatkan semua review pasien
  Future<List<Consultation>> getPatientReviews() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/patients/reviews'),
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

  // Helper untuk mendapatkan token dari storage
  Future<String?> _getToken() async {
    final authService = AuthService();
    await authService.loadAuthData(); // Load auth data dari shared preferences
    return authService.getAccessToken();
  }
}