import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dentalink/core/constants/api_constants.dart';

class BookingService {
  /// POST /bookings
  static Future<Map<String, dynamic>> createBooking({
    required int clinicId,
    required int doctorId,
    required int scheduleId,
    required DateTime bookingDate,
    required List<int> serviceIds,
    String? complaint,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('User belum login');
    }

    final uri = Uri.parse(ApiConstants.baseUrl + ApiConstants.bookingsEndpoint);

    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'clinic_id': clinicId,
        'doctor_id': doctorId,
        'schedule_id': scheduleId,
        'booking_date': bookingDate.toIso8601String().substring(0, 10),
        'service_ids': serviceIds,
        'complaint': complaint,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return body as Map<String, dynamic>;
    } else {
      throw Exception(body['message'] ?? 'Gagal membuat booking');
    }
  }
}
