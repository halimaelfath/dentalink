import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/models/patient_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PatientService {
  static final PatientService _instance = PatientService._internal();
  factory PatientService() => _instance;
  PatientService._internal();

  final String baseUrl = ApiConstants.baseUrl;
  final String _tokenKey = 'access_token';

  // ✅ GET PROFILE
  Future<PatientModel?> getPatientProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      if (token == null) {}

      final response = await http.get(
        Uri.parse('$baseUrl/patient/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        // Pastikan format sesuai JSON kamu
        final data = body['data'] ?? body;

        return PatientModel.fromJson(data);
      } else {
        debugPrint("Error ${response.statusCode}: ${response.body}");
        return null;
      }
    } catch (e) {
      debugPrint("Exception: $e");
      return null;
    }
  }

  // ✅ UPDATE PROFILE (JSON FORMAT BENAR)
  Future<Map<String, dynamic>> updatePatientProfile({
    String? address,
    String? birthDate,
    String? gender,
    String? fullName,
    String? phone,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      if (token == null) {}

      final Map<String, dynamic> body = {};

      if (address != null) body['address'] = address;
      if (birthDate != null) body['birth_date'] = birthDate;
      if (gender != null) body['gender'] = gender;

      if (fullName != null || phone != null) {
        body['user'] = {};
        if (fullName != null) body['user']['name'] = fullName;
        if (phone != null) body['user']['phone'] = phone;
      }

      final response = await http.put(
        Uri.parse('$baseUrl/patient/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Berhasil diperbarui',
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Gagal update data',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
