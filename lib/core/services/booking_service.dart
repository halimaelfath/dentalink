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

    // Cek status code terlebih dahulu
    if (response.statusCode == 200 || response.statusCode == 201) {
      // Cek apakah response body adalah JSON
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        // Jika bukan JSON, kemungkinan server mengembalikan HTML atau format lain
        throw Exception(
          'Server mengembalikan response yang tidak valid. Status: ${response.statusCode}',
        );
      }
    } else {
      // Untuk error response, coba parse JSON dulu
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw Exception(body['message'] ?? 'Gagal membuat booking');
      } catch (e) {
        // Jika bukan JSON, kemungkinan HTML error page
        if (response.body.contains('<!DOCTYPE') || 
            response.body.contains('<html')) {
          throw Exception(
            'Server error (${response.statusCode}): Halaman error HTML diterima. '
            'Pastikan endpoint API benar dan server berjalan dengan baik.',
          );
        }
        throw Exception(
          'Gagal membuat booking. Status: ${response.statusCode}. '
          'Response: ${response.body.length > 100 ? "${response.body.substring(0, 100)}..." : response.body}',
        );
      }
    }
  }
}
