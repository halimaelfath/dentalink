import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/clinic_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class ClinicService {
  static final ClinicService _instance = ClinicService._internal();
  factory ClinicService() => _instance;
  ClinicService._internal();

  final ApiService _apiService = ApiService();

  // Helper untuk Header JSON yang aman
  Map<String, String> _getJsonHeaders(String? token) {
    return {
      ..._apiService.getHeaders(token: token),
      'Content-Type': 'application/json',
    };
  }

  // Ambil informasi klinik utama
  Future<ClinicInfo> getClinicInfo({String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.clinicEndpoint}'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] is Map<String, dynamic>) {
        return ClinicInfo.fromJson(responseBody['data']);
      } else if (responseBody is Map<String, dynamic>) {
        return ClinicInfo.fromJson(responseBody);
      }
      
      throw ApiException('Data klinik tidak ditemukan', response.statusCode);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Ambil informasi klinik berdasarkan ID
  Future<ClinicInfo> getClinicById(String id, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.clinicEndpoint}/$id'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] is Map<String, dynamic>) {
        return ClinicInfo.fromJson(responseBody['data']);
      } else if (responseBody is Map<String, dynamic>) {
        return ClinicInfo.fromJson(responseBody);
      }
      
      throw ApiException('Data klinik tidak ditemukan', response.statusCode);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Error Handler Terpusat
  void _handleError(dynamic e) {
    if (e is ApiException) return;
    if (e is http.ClientException) {
      throw ApiException('Tidak ada koneksi internet.', 0);
    }
    throw ApiException('Terjadi kesalahan: $e', 0);
  }
}