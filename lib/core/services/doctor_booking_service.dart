import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/models/doctor_booking.dart';

class DoctorBookingService {
  /// GET /api/doctor/bookings/today
  /// Mengambil daftar booking hari ini untuk dokter
  static Future<List<DoctorBooking>> getTodayBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('User belum login');
    }

    final uri = Uri.parse(
      ApiConstants.baseUrl + ApiConstants.doctorBookingTodayEndpoint,
    );

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;

        if (body['success'] == true && body['data'] != null) {
          final bookingsData = body['data'] as List;
          return bookingsData
              .map((booking) => DoctorBooking.fromListJson(booking))
              .toList();
        } else {
          throw Exception(body['message'] ?? 'Gagal mengambil data booking');
        }
      } else {
        // Handle error response
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          throw Exception(
            body['message'] ?? 'Gagal mengambil booking hari ini',
          );
        } catch (e) {
          if (e is Exception) {
            rethrow;
          }
          throw Exception(
            'Gagal mengambil booking hari ini. Status: ${response.statusCode}',
          );
        }
      }
    } catch (e) {
      // Handle network errors
      if (e.toString().contains('Failed to fetch') ||
          e.toString().contains('ClientException')) {
        throw Exception(
          'Gagal terhubung ke server. Pastikan server Laravel berjalan.',
        );
      }
      rethrow;
    }
  }

  /// GET /api/doctor/bookings
  /// Mengambil SEMUA daftar booking (History & Upcoming)
  static Future<List<DoctorBooking>> getAllBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('User belum login');
    }

    final uri = Uri.parse('${ApiConstants.baseUrl}/doctor/bookings'); 

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;

        if (body['success'] == true && body['data'] != null) {
          final bookingsData = body['data'] as List;
          return bookingsData
              .map((booking) => DoctorBooking.fromListJson(booking))
              .toList();
        } else {
          return []; // Return kosong jika data null
        }
      } else {
         throw Exception('Gagal mengambil data jadwal: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('Failed to fetch')) {
        throw Exception('Gagal terhubung ke server.');
      }
      rethrow;
    }
  }

  /// GET /api/doctor/bookings/{booking_id}
  /// Mengambil detail booking untuk dokter
  static Future<DoctorBooking> getBookingDetail(int bookingId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('User belum login');
    }

    final uri = Uri.parse(
      ApiConstants.baseUrl +
          ApiConstants.doctorBookingDetailEndpoint(bookingId),
    );

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;

        if (body['success'] == true && body['data'] != null) {
          return DoctorBooking.fromDetailJson(body['data']);
        } else {
          throw Exception(body['message'] ?? 'Gagal mengambil detail booking');
        }
      } else {
        // Handle error response
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          throw Exception(body['message'] ?? 'Gagal mengambil detail booking');
        } catch (e) {
          if (e is Exception) {
            rethrow;
          }
          throw Exception(
            'Gagal mengambil detail booking. Status: ${response.statusCode}',
          );
        }
      }
    } catch (e) {
      // Handle network errors
      if (e.toString().contains('Failed to fetch') ||
          e.toString().contains('ClientException')) {
        throw Exception(
          'Gagal terhubung ke server. Pastikan server Laravel berjalan.',
        );
      }
      rethrow;
    }
  }
}
