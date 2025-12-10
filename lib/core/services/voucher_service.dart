import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/voucher_model.dart';
import '../constants/api_constants.dart';

// Class custom untuk menangani Error API agar mudah dibaca di UI
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class VoucherService {
  // 1. Singleton Pattern
  static final VoucherService _instance = VoucherService._internal();
  factory VoucherService() => _instance;
  VoucherService._internal();

  // Helper: Ambil Token dari Penyimpanan Lokal
  Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  // Helper: Buat Header Request
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Helper: Handle Respon dari Server
  dynamic _handleResponse(http.Response response) {
    // Coba decode body, jika kosong return Map kosong
    final body = response.body.isNotEmpty ? json.decode(response.body) : {};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      // Ambil pesan error dari server jika ada
      String errorMessage = 'Terjadi kesalahan tidak diketahui';
      
      if (body is Map) {
        if (body.containsKey('message')) {
          errorMessage = body['message'];
        } else if (body.containsKey('error')) {
          errorMessage = body['error'];
        }
      }

      throw ApiException(errorMessage, response.statusCode);
    }
  }

  // ===========================================================================
  // FUNGSI UTAMA
  // ===========================================================================

  /// 0. Mengambil Saldo Poin Pasien (BARU DITAMBAHKAN)
  // --- FUNGSI getPatientPoints DI VoucherService.dart ---
  
  Future<int> getPatientPoints() async {
    try {
      final headers = await _getHeaders();
      
      // PERBAIKAN: Gunakan 'patient/patient/points' sesuai struktur api.php
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/patient/patient/points'), 
        headers: headers,
      );

      final dynamic body = _handleResponse(response);

      // ... (sisa kode parsing sama) ...
      if (body is Map) {
        if (body.containsKey('points')) {
          return body['points']?.toInt() ?? 0;
        }
        if (body.containsKey('data') && body['data'] is Map && body['data'].containsKey('points')) {
             return body['data']['points']?.toInt() ?? 0;
        }
      }
      return 0;
    } catch (e) {
      print('Gagal mengambil poin: $e');
      return 0;
    }
  }

  /// 1. Mengambil Semua Voucher (Katalog)
  Future<List<Voucher>> getAllVouchers() async {
    try {
      final headers = await _getHeaders();
      // Pastikan endpoint di ApiConstants sudah benar (misal: /vouchers)
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/vouchers'), 
        headers: headers,
      );

      final dynamic responseBody = _handleResponse(response);
      List<dynamic> dataList = [];

      // Handle format response Laravel Resource { "data": [...] }
      if (responseBody is Map && responseBody.containsKey('data')) {
        dataList = responseBody['data'];
      } else if (responseBody is List) {
        dataList = responseBody;
      }

      return dataList.map((json) => Voucher.fromJson(json)).toList();
    } catch (e) {
      // Return list kosong biar UI tidak error/stuck jika katalog gagal
      print("Error Catalog: $e");
      return []; 
    }
  }

  /// 2. Mengambil Voucher Milik User (My Vouchers)
  // --- GANTI FUNGSI getUserVouchers DENGAN INI ---
  Future<List<Voucher>> getUserVouchers() async {
    try {
      final headers = await _getHeaders();
      // Gunakan URL yang sudah terbukti berhasil (404 sudah hilang kan?)
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/patient/vouchers'), 
        headers: headers,
      );

      final dynamic responseBody = _handleResponse(response);
      List<dynamic> dataList = [];

      if (responseBody is Map && responseBody.containsKey('data')) {
        dataList = responseBody['data'];
      } else if (responseBody is List) {
        dataList = responseBody;
      }

      // --- BAGIAN INI YANG MEMPERBAIKI KARTU KOSONG ---
      // DI DALAM FUNGSI getUserVouchers

      return dataList.map((json) {
        if (json['voucher'] != null) {
          var vData = json['voucher'];
          
          // --- HAPUS BARIS INI (PENYEBAB ERROR) ---
          // vData['expiration_days'] = json['expires_at']; 
          // ----------------------------------------

          // Biarkan baris ini (Code biasanya String, jadi aman)
          vData['code'] = json['code']; 
          
          return Voucher.fromJson(vData);
        }
        
        return Voucher.fromJson(json);
      }).toList();
      // ------------------------------------------------

    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Gagal memuat voucher saya: $e', 0);
    }
  }

  /// 3. Menukarkan Poin dengan Voucher (Redeem)
  Future<bool> redeemVoucher(int voucherId) async {
    try {
      final headers = await _getHeaders();
      // Endpoint POST untuk redeem voucher
      // Pastikan backend mengharapkan di /vouchers/redeem
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/vouchers/redeem'), 
        headers: headers,
        body: json.encode({
          'voucher_id': voucherId, // Mengirim ID sesuai format database (snake_case)
        }),
      );

      // Jika sukses (200/201), return true
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        // Jika gagal (misal poin kurang), throw error
        _handleResponse(response); 
        return false;
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Gagal menukarkan voucher: $e', 0);
    }
  }
}