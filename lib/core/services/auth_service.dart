import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

import 'package:dentalink/core/constants/api_constants.dart';

// Dummy secure storage for demonstration (replace this with a real secure storage like flutter_secure_storage)
class DummySecureStorage {
  final Map<String, String?> _storage = {};
  Future<String?> read({required String key}) async => _storage[key];
  Future<void> write({required String key, required String? value}) async {
    _storage[key] = value;
  }
}

final DummySecureStorage _secureStorage = DummySecureStorage();

class User {
  final int id;
  final String role;
  final String name;
  final String email;
  final int roleId;
  final String roleName;

  User({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    required this.roleId,
    required this.roleName,
  });

  // Factory constructor untuk membuat User dari JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Normalize role name: "pasien" -> "patient", "dokter" -> "doctor"
    String roleName = json['role_name']?.toString().toLowerCase() ?? '';
    String role = roleName;
    if (roleName == 'pasien') {
      role = 'patient';
    } else if (roleName == 'dokter') {
      role = 'doctor';
    }

    return User(
      id: json['id'] ?? json['user_id'] ?? 0,
      role: role,
      name: json['name'] ?? json['full_name'] ?? '',
      email: json['email'] ?? '',
      roleId: json['role_id'] ?? 0,
      roleName: roleName,
    );
  }

  // Convert User ke JSON untuk penyimpanan
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'name': name,
      'email': email,
      'role_id': roleId,
      'role_name': roleName,
    };
  }
}

enum AuthState { authenticated, unauthenticated }

final _authStateController = ValueNotifier<AuthState>(
  AuthState.unauthenticated,
);

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static User? _currentUser;
  static String? _accessToken;
  final ApiService _apiService = ApiService();
  final String _tokenKey =
      'access_token'; // Ubah ke 'access_token' untuk konsistensi dengan service lain
  final String _userKey = 'user_data';

  /// Try to refresh the access token using a stored refresh token.
  /// Returns true if refresh succeeded (and token was stored), false otherwise.
  Future<bool> refreshTokenIfPossible() async {
    final refreshToken = await _secureStorage.read(key: 'refresh_token');
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode != 200) return false;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final newToken = body['access_token'] ?? body['token'];
      final newRefresh = body['refresh_token'];

      if (newToken == null) return false;

      await _secureStorage.write(key: 'access_token', value: newToken);
      if (newRefresh != null) {
        await _secureStorage.write(key: 'refresh_token', value: newRefresh);
      }

      // Notify listeners / update in-memory token if you have one
      _accessToken = newToken;
      _authStateController.value = AuthState.authenticated;

      return true;
    } catch (e) {
      // log if desired
      return false;
    }
  }

  // Login dengan API
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.login(email, password);

      // Simpan token dan user data
      _accessToken = response['access_token'];
      if (_accessToken == null) {
        throw ApiException('Token tidak ditemukan dalam response', 0);
      }
      // Store access & refresh token in "secure storage"
      await _secureStorage.write(key: 'access_token', value: _accessToken);
      if (response['refresh_token'] != null) {
        await _secureStorage.write(
          key: 'refresh_token',
          value: response['refresh_token'],
        );
      }

      // Parse user data
      final userData = response['user'];
      if (userData == null) {
        throw ApiException('Data user tidak ditemukan', 0);
      }

      _currentUser = User.fromJson(userData);

      // Simpan ke SharedPreferences
      await _saveAuthData();

      _authStateController.value = AuthState.authenticated;

      return {
        'success': true,
        'message': response['message'] ?? 'Login berhasil!',
      };
    } on ApiException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Register dengan API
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
      final response = await _apiService.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
        gender: gender,
        birthDate: birthDate,
      );

      // Simpan token dan user data
      _accessToken = response['access_token'];
      if (_accessToken == null) {
        throw ApiException('Token tidak ditemukan dalam response', 0);
      }
      // Store access & refresh token in "secure storage"
      await _secureStorage.write(key: 'access_token', value: _accessToken);
      if (response['refresh_token'] != null) {
        await _secureStorage.write(
          key: 'refresh_token',
          value: response['refresh_token'],
        );
      }

      // Parse user data
      final userData = response['user'];
      if (userData == null) {
        throw ApiException('Data user tidak ditemukan', 0);
      }

      _currentUser = User.fromJson(userData);

      // Simpan ke SharedPreferences
      await _saveAuthData();

      _authStateController.value = AuthState.authenticated;

      return {
        'success': true,
        'message': response['message'] ?? 'Registrasi berhasil!',
      };
    } on ApiException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Ambil user saat ini
  User? getCurrentUser() {
    return _currentUser;
  }

  // Ambil access token
  String? getAccessToken() {
    return _accessToken;
  }

  // Check apakah user sudah login
  bool isLoggedIn() {
    return _currentUser != null && _accessToken != null;
  }

  // Load auth data dari SharedPreferences
  Future<void> loadAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Coba baca dari 'access_token' dulu, jika tidak ada coba 'auth_token' (untuk backward compatibility)
      String? token =
          prefs.getString('access_token') ?? prefs.getString('auth_token');
      final userJson = prefs.getString(_userKey);

      _accessToken = token;
      // Simpan ke key yang benar untuk konsistensi
      final authToken = prefs.getString('auth_token');
      if (prefs.getString('access_token') == null && authToken != null) {
        await prefs.setString('access_token', authToken);
        await prefs.remove('auth_token'); // Hapus key lama
      }

      if (userJson != null) {
        final userData = json.decode(userJson) as Map<String, dynamic>;
        _currentUser = User.fromJson(userData);
      }
      // Also restore tokens from "secure storage" if needed
      final secureToken = await _secureStorage.read(key: 'access_token');
      if (secureToken != null && secureToken.isNotEmpty) {
        _accessToken = secureToken;
      }
    } catch (e) {
      // Jika ada error loading, jangan langsung logout (mungkin user belum login)
      debugPrint('Error loading auth data: $e');
    }
  }

  // Simpan auth data ke SharedPreferences
  Future<void> _saveAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (_accessToken != null) {
        await prefs.setString(_tokenKey, _accessToken!);
        await _secureStorage.write(key: 'access_token', value: _accessToken);
      }

      if (_currentUser != null) {
        await prefs.setString(_userKey, json.encode(_currentUser!.toJson()));
      }
    } catch (e) {
      // Handle error saving
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      // 1. Coba Logout API (Best effort)
      if (_accessToken != null) {
        try {
          await _apiService.logout(_accessToken!);
        } catch (e) {
          debugPrint('API logout warning: $e');
        }
      }
    } catch (e) {
      debugPrint('Logout general error: $e');
    } finally {
      // 2. WAJIB: Bersihkan Memory Static (Penting agar login berikutnya bersih)
      _currentUser = null;
      _accessToken = null;
      _authStateController.value = AuthState.unauthenticated;

      // 3. Bersihkan Storage HP
      try {
        final prefs = await SharedPreferences.getInstance();
        // Hapus spesifik key access_token dan user_data agar data user benar-benar bersih
        await prefs.remove(_tokenKey);
        await prefs.remove(_userKey);
        await prefs.remove('auth_token'); // Cleanup legacy token if exists

        await _secureStorage.write(key: 'access_token', value: null);
        await _secureStorage.write(key: 'refresh_token', value: null);
      } catch (e) {
        debugPrint('Failed clearing storage: $e');
      }
    }
  }
}
