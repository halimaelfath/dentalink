import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/models/patient_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class PatientService {
  static final PatientService _instance = PatientService._internal();
  factory PatientService() => _instance;
  PatientService._internal();

  final String baseUrl = ApiConstants.baseUrl;
  final String _tokenKey = 'access_token';

  // GET PROFILE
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

  // UPDATE PROFILE (JSON FORMAT)
  Future<Map<String, dynamic>> updatePatientProfile({
    String? fullName,
    String? phone,
    String? address,
    String? birthDate,
    String? gender,
    File? imageFile,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      var uri = Uri.parse('$baseUrl/patient/profile');
      
      // Gunakan MultipartRequest
      var request = http.MultipartRequest('POST', uri);
      
      // Header Auth
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Field Teks
      request.fields['_method'] = 'PUT'; 

      if (fullName != null) request.fields['full_name'] = fullName;
      if (phone != null) request.fields['phone'] = phone;
      if (address != null) request.fields['address'] = address; // Kirim alamat
      if (birthDate != null) request.fields['birth_date'] = birthDate;
      if (gender != null) request.fields['gender'] = gender;

      // File Gambar
      if (imageFile != null) {
        if (await imageFile.exists()) {
            request.files.add(await http.MultipartFile.fromPath(
              'profile_image', 
              imageFile.path
            ));
        } else {
            debugPrint("File gambar tidak ditemukan di path: ${imageFile.path}");
        }
      }

      // Kirim Request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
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
