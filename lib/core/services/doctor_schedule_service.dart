import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dentalink/core/models/doctor_schedule.dart';
import 'package:dentalink/core/constants/api_constants.dart';

class DoctorScheduleService {
  /// GET /doctor-schedules/by-date?clinic_id=..&date=YYYY-MM-DD
  static Future<List<DoctorSchedule>> getSchedulesByClinicAndDate({
    required int clinicId,
    required String date, // format '2025-01-02'
  }) async {
    final uri =
        Uri.parse(
          ApiConstants.baseUrl + ApiConstants.doctorSchedulesByDateEndpoint,
        ).replace(
          queryParameters: {'clinic_id': clinicId.toString(), 'date': date},
        );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        // Endpoint ini public, tidak perlu token
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List data = body['data'] ?? [];
      return data.map((e) => DoctorSchedule.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mengambil jadwal dokter: ${response.statusCode}');
    }
  }
}
