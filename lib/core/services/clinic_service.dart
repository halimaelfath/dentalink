import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dentalink/core/models/clinic.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/services/api_service.dart';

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

  /// Mengambil daftar klinik dari API
  /// Sesuai dengan dokumentasi: GET /api/clinics
  ///
  /// Response format dari backend:
  /// {
  ///   "data": [
  ///     {
  ///       "clinic_id": 1,
  ///       "name": "Klinik Dentalink Utama",
  ///       "address": "Jl. Kebersamaan No. 10, Jakarta",
  ///       "phone": "0211234567",
  ///       "latitude": -6.2,
  ///       "longitude": 106.8
  ///     }
  ///   ]
  /// }
  static Future<List<Clinic>> getClinics() async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.clinicsEndpoint}';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        // Handle berbagai format response
        List<dynamic> data;

        if (body is List) {
          data = body;
        } else if (body is Map<String, dynamic>) {
          if (body.containsKey('data')) {
            data = body['data'];
          } else if (body.containsKey('clinics')) {
            data = body['clinics'];
          } else {
            throw ApiException(
              'Data klinik tidak ditemukan. Response keys: ${body.keys.join(", ")}',
              response.statusCode,
            );
          }
        } else {
          throw ApiException(
            'Format response tidak valid',
            response.statusCode,
          );
        }

        // Parse setiap clinic dari JSON
        final clinics = <Clinic>[];
        for (int i = 0; i < data.length; i++) {
          try {
            if (data[i] is! Map) {
              continue;
            }

            final clinicData = data[i] as Map<String, dynamic>;
            final clinic = Clinic.fromJson(clinicData);
            clinics.add(clinic);
          } catch (e) {
            // Skip klinik yang error parsing, lanjut ke berikutnya
            continue;
          }
        }

        if (clinics.isEmpty && data.isNotEmpty) {
          throw ApiException(
            'Tidak ada klinik yang berhasil di-parse dari ${data.length} data',
            response.statusCode,
          );
        }

        return clinics;
      } else {
        // Handle error response
        String errorMessage =
            'Gagal mengambil data klinik (Status: ${response.statusCode})';

        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody is Map<String, dynamic> &&
              errorBody.containsKey('message')) {
            errorMessage = errorBody['message'];
          }
        } catch (e) {
          // Jika gagal parse error body, gunakan message default
        }

        throw ApiException(errorMessage, response.statusCode);
      }
    } on ApiException {
      rethrow;
    } on FormatException catch (e) {
      throw ApiException('Format data tidak valid: ${e.message}', 0);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal terhubung ke server. Periksa koneksi internet Anda: ${e.toString()}',
        0,
      );
    }
  }

  // Ambil informasi klinik utama
  Future<dynamic> getClinicInfo({String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.clinicEndpoint}'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] is Map<String, dynamic>) {
        return responseBody['data'];
      } else if (responseBody is Map<String, dynamic>) {
        return responseBody;
      }
      
      throw ApiException('Data klinik tidak ditemukan', response.statusCode);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Ambil informasi klinik berdasarkan ID
  Future<dynamic> getClinicById(String id, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.clinicEndpoint}/$id'),
        headers: _apiService.getHeaders(token: token),
      );

      final responseBody = _apiService.handleResponse(response);

      if (responseBody['data'] is Map<String, dynamic>) {
        return responseBody['data'];
      } else if (responseBody is Map<String, dynamic>) {
        return responseBody;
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
