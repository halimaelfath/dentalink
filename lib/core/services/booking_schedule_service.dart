import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '/core/constants/api_constants.dart'; // Sesuaikan path ini
import '/features/patient/booking/booking_schedule_model/booking_schedule_model.dart';

class BookingService {
  
  // Fungsi Helper untuk ambil token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token'); // Pastikan key token sesuai saat login
  }

  // 1. GET: Ambil List Booking
  Future<List<Booking>> getMyBookings() async {
    final token = await _getToken();
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.myBookingsEndpoint}');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      // Asumsi format backend: { "data": [ ... ] }
      final List data = json.decode(response.body)['data'];
      return data.map((e) => Booking.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat jadwal: ${response.statusCode}');
    }
  }

 // 2. PUT: Cancel Booking
  Future<bool> cancelBooking(int bookingId) async {
    final token = await _getToken();
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.bookingsEndpoint}/$bookingId/cancel');

    print("🔵 [SERVICE] Mengirim Request Cancel ke: $url");

    try {
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("🟡 [SERVICE] Status Code: ${response.statusCode}");
      print("🟡 [SERVICE] Body: ${response.body}");

      // PERBAIKAN: Terima status 200 s/d 204 sebagai sukses
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("🔴 [SERVICE] Error Exception: $e");
      return false;
    }
  }
}