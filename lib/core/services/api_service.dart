import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Base headers untuk semua request
  Map<String, String> getHeaders({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // ---------------------------------------------------------------------------
  // [BARU DITAMBAHKAN] Fungsi Public handleResponse untuk ResepService
  // ---------------------------------------------------------------------------
  dynamic handleResponse(http.Response response) {
    // Mencoba decode body response
    dynamic body;
    try {
      body = json.decode(response.body);
    } catch (e) {
      // Jika response bukan JSON valid
      body = {'message': 'Terjadi kesalahan pada server (Format Invalid)'};
    }

    // Cek Status Code
    switch (response.statusCode) {
      case 200:
      case 201:
        // Sukses: Kembalikan isi body (JSON)
        return body;
      case 400:
        throw ApiException(body['message'] ?? 'Bad Request', response.statusCode);
      case 401:
      case 403:
        throw ApiException(body['message'] ?? 'Unauthorized', response.statusCode);
      case 404:
        throw ApiException(body['message'] ?? 'Not Found', response.statusCode);
      case 500:
        throw ApiException(body['message'] ?? 'Server Error', response.statusCode);
      default:
        // Jika kode error tidak dikenali, lempar ke private handler Anda yang lebih detail
        // atau throw error standar
        if (response.statusCode >= 400) {
             throw ApiException(body['message'] ?? 'Terjadi kesalahan', response.statusCode);
        }
        return body;
    }
  }
  // ---------------------------------------------------------------------------

  // Helper method Private bawaan Anda (Tetap ada untuk Login/Register)
  Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    Map<String, dynamic> body;

    try {
      body = json.decode(response.body);
    } catch (e) {
      throw ApiException('Terjadi kesalahan pada respons server', statusCode);
    }

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    } else {
      // Handle error response
      // Jika ada validation errors dari Laravel
      if (body.containsKey('errors') && body['errors'] is Map) {
        final errors = body['errors'] as Map<String, dynamic>;
        // Ambil error pertama dari setiap field dan gabungkan
        final errorMessages = <String>[];
        errors.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorMessages.add(value.first.toString());
          }
        });

        final errorMessage = errorMessages.isNotEmpty
            ? errorMessages.join(', ')
            : (body['message'] ?? 'Terjadi kesalahan');
        throw ApiException(errorMessage, statusCode);
      }

      final errorMessage = body['message'] ?? 'Terjadi kesalahan';
      throw ApiException(errorMessage, statusCode);
    }
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}'),
        headers: getHeaders(),
        body: json.encode({'email': email, 'password': password}),
      );

      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal terhubung ke server. Periksa koneksi internet Anda.',
        0,
      );
    }
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String gender,
    required String birthDate,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.registerEndpoint}'),
        headers: getHeaders(),
        body: json.encode({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'gender': gender,
          'birth_date': birthDate,
        }),
      );

      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal terhubung ke server. Periksa koneksi internet Anda.',
        0,
      );
    }
  }

  // Logout
  Future<void> logout(String token) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.logoutEndpoint}'),
        headers: getHeaders(token: token),
      );

      _handleResponse(response);
    } catch (e) {
      // Even if logout fails, we should still clear local token
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Gagal logout. Periksa koneksi internet Anda.', 0);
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