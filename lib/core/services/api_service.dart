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

  // Helper method Private bawaan (Tetap ada untuk backward compatibility)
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
      // Handle error response dari Laravel
      if (body.containsKey('errors') && body['errors'] is Map) {
        final errors = body['errors'] as Map<String, dynamic>;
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

      return handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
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

      return handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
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

      handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Gagal logout. Periksa koneksi internet Anda.', 0);
    }
  }

  //? Forgot Password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.forgotPasswordEndpoint}',
        ),
        headers: getHeaders(),
        body: json.encode({'email': email}),
      );

      return handleResponse(response);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal Mengirim Email Reset Password, Periksa Kembali Koneksi Intenet Anda',
        0,
      );
    }
  }

  //? Reset Password
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.resetPasswordEndpoint}',
        ),
        headers: getHeaders(),
        body: json.encode({
          'email': email,
          'token': token,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      return handleResponse(response);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        'Gagal Reset Password, Periksa Kembali Koneksi Intenet Anda',
        0,
      );
    }
  }

  // Get Notifications (return list of notification data)
  Future<List<dynamic>> getNotifications(String token) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.notificationsEndpoint}',
        ),
        headers: getHeaders(token: token),
      );

      final responseData = handleResponse(response);
      final data = responseData['data'];

      if (responseData['success'] == true && data is List) {
        return data;
      }

      // Fallback jika backend tidak mengirim flag success
      if (data is List) return data;
      return [];
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        'Gagal mengambil data notifikasi. Periksa koneksi internet Anda.',
        0,
      );
    }
  }

  // Create Notification
  Future<Map<String, dynamic>> createNotification(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.notificationsEndpoint}',
        ),
        headers: getHeaders(token: token),
        body: json.encode(data),
      );

      return handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        'Gagal membuat notifikasi. Periksa koneksi internet Anda.',
        0,
      );
    }
  }

  // Mark Notification as Read
  Future<Map<String, dynamic>> markNotificationAsRead(
    String token,
    int notificationId,
  ) async {
    try {
      final response = await http.put(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.notificationsEndpoint}/$notificationId/read',
        ),
        headers: getHeaders(token: token),
      );

      return handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        'Gagal memproses permintaan. Periksa koneksi internet Anda.',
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