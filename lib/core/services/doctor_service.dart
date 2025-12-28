import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/models/doctor_model.dart';

class DoctorService {
  static final DoctorService _instance = DoctorService._internal();
  factory DoctorService() => _instance;
  DoctorService._internal();

  final String baseUrl = ApiConstants.baseUrl; 
  final String _tokenKey = 'access_token';

  // GET DOCTOR PROFILE
  Future<DoctorModel?> getDoctorProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      final response = await http.get(
        Uri.parse('$baseUrl/doctor/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return DoctorModel.fromJson(body['data']);
      }
      return null;
    } catch (e) {
      debugPrint("Exception Get Profile: $e");
      return null;
    }
  }

  // UPDATE DOCTOR PROFILE
  Future<Map<String, dynamic>> updateDoctorProfile({
    String? fullName,
    String? phone,
    String? gender,
    String? degree,
    String? specialization,
    String? bio,
    String? birthDate,
    bool? isOnline,
    File? profileImage,
    File? signatureImage,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      var uri = Uri.parse('$baseUrl/doctor/profile');
      var request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Method Spoofing
      request.fields['_method'] = 'PUT';

      // --- Fields ---
      if (fullName != null) request.fields['full_name'] = fullName;
      if (phone != null) request.fields['phone'] = phone;
      if (gender != null) request.fields['gender'] = gender;
      if (degree != null) request.fields['degree'] = degree;
      if (specialization != null) request.fields['specialization'] = specialization;
      if (bio != null) request.fields['bio'] = bio;
      if (birthDate != null) request.fields['birth_date'] = birthDate;
      if (isOnline != null) request.fields['is_online'] = isOnline.toString();

      // --- Files ---
      
      // 1. Profile Image
      if (profileImage != null && await profileImage.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('profile_image', profileImage.path),
        );
      }

      // 2. Signature
      if (signatureImage != null && await signatureImage.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('signature', signatureImage.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'],
          'data': DoctorModel.fromJson(responseData['data']),
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}