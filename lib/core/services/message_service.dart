import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/schedule.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/services/websocket_service.dart';

class MessageService {
  static String baseUrl = ApiConstants.baseUrl;

  // Fungsi pembantu untuk mengambil token auth
  static Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // Coba ambil dari access_token dulu, jika tidak ada coba auth_token (backward compatibility)
    return prefs.getString('access_token') ?? prefs.getString('auth_token');
  }

  static Future<List<Message>> getMessages(int userId) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengambil pesan');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Message.fromJson(json)).toList();
      } else if (response.statusCode == 403) {
        debugPrint(
          'Tidak diotorisasi (403) - mungkin belum login: ${response.body}',
        );
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else {
        debugPrint(
          'Gagal mengambil pesan: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Gagal mengambil pesan: $e');
      return [];
    }
  }

  static Future<List<User>> getContacts() async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengambil kontak');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/contacts'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => User.fromJson(json)).toList();
      } else if (response.statusCode == 403) {
        debugPrint(
          'Tidak diotorisasi (403) - mungkin belum login: ${response.body}',
        );
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else {
        debugPrint(
          'Gagal mengambil kontak: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Gagal mengambil kontak: $e');
      return [];
    }
  }

  // Method untuk mendapatkan users berdasarkan role
  static Future<List<User>> getUsersByRole(String role) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengambil users by role');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/users-by-role?role=$role'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => User.fromJson(json)).toList();
      } else if (response.statusCode == 403) {
        debugPrint(
          'Tidak diotorisasi (403) - mungkin belum login: ${response.body}',
        );
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else {
        debugPrint(
          'Gagal mengambil users by role: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Gagal mengambil users by role: $e');
      return [];
    }
  }

  static Future<List<User>> getDoctors() async {
    debugPrint('🔍 [getDoctors] Memulai proses mengambil daftar dokter...');
    final String? token = await _getToken();

    if (token == null) {
      debugPrint(
        '❌ [getDoctors] Tidak ada token auth, tidak bisa mengambil daftar dokter',
      );
      debugPrint(
        '   Cek apakah user sudah login dan token tersimpan di SharedPreferences',
      );
      return [];
    }

    debugPrint(
      '✅ [getDoctors] Token ditemukan: ${token.substring(0, token.length > 20 ? 20 : token.length)}...',
    );
    final url = '$baseUrl/messages/doctors';
    debugPrint('🌐 [getDoctors] URL: $url');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Cache-Control':
              'no-cache, no-store, must-revalidate', // Prevent caching
          'Pragma': 'no-cache', // HTTP 1.0 cache control
        },
      );

      debugPrint('📡 [getDoctors] Response status: ${response.statusCode}');
      debugPrint(
        '📦 [getDoctors] Response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}...',
      );

      if (response.statusCode == 200) {
        try {
          final responseBody = json.decode(response.body);
          debugPrint(
            '📋 [getDoctors] Response structure: ${responseBody.keys.toList()}',
          );

          // Handle different response formats
          List<dynamic> data;
          if (responseBody.containsKey('data')) {
            data = responseBody['data'];
          } else if (responseBody is List) {
            data = responseBody;
          } else {
            debugPrint(
              '⚠️ [getDoctors] Format response tidak dikenali: ${responseBody.keys}',
            );
            return [];
          }

          debugPrint(
            '👨‍⚕️ [getDoctors] Jumlah dokter ditemukan: ${data.length}',
          );

          if (data.isEmpty) {
            debugPrint(
              '⚠️ [getDoctors] Daftar dokter kosong - mungkin tidak ada dokter di database',
            );
            return [];
          }

          final doctors = data
              .map((json) {
                try {
                  return User.fromJson(json);
                } catch (e) {
                  debugPrint(
                    '❌ [getDoctors] Error parsing dokter: $e, JSON: $json',
                  );
                  return null;
                }
              })
              .where((user) => user != null)
              .cast<User>()
              .toList();

          debugPrint(
            '✅ [getDoctors] Berhasil memparse ${doctors.length} dokter',
          );
          for (var doctor in doctors) {
            debugPrint(
              '   - ${doctor.name} (ID: ${doctor.id}, Role: ${doctor.role}, Online: ${doctor.isOnline})',
            );
          }

          return doctors;
        } catch (parseError) {
          debugPrint('❌ [getDoctors] Error parsing response: $parseError');
          debugPrint('   Response body: ${response.body}');
          return [];
        }
      } else if (response.statusCode == 401) {
        debugPrint(
          '❌ [getDoctors] Unauthorized (401) - Token mungkin expired atau tidak valid',
        );
        debugPrint('   Response: ${response.body}');
        return [];
      } else if (response.statusCode == 403) {
        debugPrint(
          '❌ [getDoctors] Forbidden (403) - Tidak diotorisasi: ${response.body}',
        );
        return [];
      } else if (response.statusCode == 404) {
        debugPrint(
          '⚠️ [getDoctors] Not Found (404) - Endpoint atau dokter tidak ditemukan: ${response.body}',
        );
        return [];
      } else {
        debugPrint(
          '❌ [getDoctors] Gagal mengambil daftar dokter: ${response.statusCode}',
        );
        debugPrint('   Response: ${response.body}');
        return [];
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [getDoctors] Exception saat mengambil daftar dokter: $e');
      debugPrint('   Stack trace: $stackTrace');
      debugPrint('   URL yang dicoba: $url');
      return [];
    }
  }

  // Method untuk mendapatkan status dokter secara spesifik
  static Future<User?> getDoctorById(int doctorId) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengambil dokter');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/doctors'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        final List<User> doctors = data
            .map((json) => User.fromJson(json))
            .toList();
        // Use firstWhereOrNull to safely handle null case
        for (User doctor in doctors) {
          if (doctor.id == doctorId) {
            return doctor;
          }
        }
        return null;
      } else if (response.statusCode == 403) {
        debugPrint(
          'Tidak diotorisasi (403) - mungkin belum login: ${response.body}',
        );
        return null;
      } else {
        debugPrint(
          'Gagal mengambil dokter: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Gagal mengambil dokter: $e');
      return null;
    }
  }

  static Future<List<User>> searchUsers(String query) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mencari pengguna');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/search?query=$query'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        debugPrint(
          'Gagal mencari pengguna: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Gagal mencari pengguna: $e');
      return [];
    }
  }

  // Fungsi untuk mengambil pesan hanya dari konsultasi aktif dengan user tertentu
  static Future<List<Message>> getActiveConsultationMessages(int userId) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint(
        'Tidak ada token auth, tidak bisa mengambil pesan konsultasi aktif',
      );
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/$userId/active'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Message.fromJson(json)).toList();
      } else if (response.statusCode == 403) {
        debugPrint(
          'Tidak diotorisasi (403) - mungkin belum login: ${response.body}',
        );
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else {
        debugPrint(
          'Gagal mengambil pesan konsultasi aktif: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Gagal mengambil pesan konsultasi aktif: $e');
      return [];
    }
  }

  static Future<Message> sendMessage(
    int receiverId,
    String message,
    String type,
  ) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengirim pesan ke server');
      return Message(
        message: message,
        type: type,
        timestamp: DateTime.now().toIso8601String(),
        isRead: false,
      );
    }

    try {
      debugPrint('Mengirim pesan ke server untuk receiver_id: $receiverId');
      debugPrint(
        'Token digunakan: ${token.substring(0, (token.length < 10) ? token.length : 10)}...',
      );

      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'receiver_id': receiverId,
          'content':
              message, // Gunakan 'content' karena endpoint mengharapkan field ini
          'type': type,
        }),
      );

      debugPrint('Status kode: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint(
          'Pesan berhasil dikirim ke server, konsultasi otomatis dibuat jika belum ada',
        );
        return Message.fromJson(json.decode(response.body)['data']);
      } else if (response.statusCode == 401) {
        debugPrint(
          'Unauthorized - token mungkin tidak valid atau telah kadaluarsa',
        );
        // Mungkin perlu refresh token di sini
        return Message(
          message: message,
          type: type,
          timestamp: DateTime.now().toIso8601String(),
          isRead: false,
        );
      } else if (response.statusCode == 403) {
        debugPrint(
          'Forbidden - tidak diotorisasi mengirim pesan ini: ${response.body}',
        );
        return Message(
          message: message,
          type: type,
          timestamp: DateTime.now().toIso8601String(),
          isRead: false,
        );
      } else {
        debugPrint(
          'Gagal mengirim pesan: ${response.statusCode} - ${response.body}',
        );
        return Message(
          message: message,
          type: type,
          timestamp: DateTime.now().toIso8601String(),
          isRead: false,
        );
      }
    } catch (e) {
      debugPrint('Error saat mengirim pesan: $e');
      return Message(
        message: message,
        type: type,
        timestamp: DateTime.now().toIso8601String(),
        isRead: false,
      );
    }
  }

  static Future<void> markAsRead(int userId) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint(
        'Tidak ada token auth, tidak bisa menandai pesan sebagai dibaca',
      );
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/messages/$userId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        debugPrint(
          'Gagal menandai pesan sebagai dibaca: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error saat menandai pesan sebagai dibaca: $e');
    }
  }

  // Function to get doctor's schedule - with automatic user_id to doctor_id conversion
  static Future<Map<String, List<Schedule>>> getDoctorSchedule(
    int doctorId,
  ) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengambil jadwal dokter');
      return {};
    }

    try {
      debugPrint('Fetching doctor schedule for ID: $doctorId');
      debugPrint(
        'API URL: ${ApiConstants.baseUrl}/doctor-schedules/doctor/$doctorId',
      );

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctor-schedules/doctor/$doctorId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      debugPrint('API Response status: ${response.statusCode}');
      debugPrint(
        'API Response body: ${response.body}',
      ); // Log response for debugging

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final List<dynamic> data = responseBody['data'];
        debugPrint('Schedule data received: ${data.length} schedules');

        // Check if response is empty - could be because the ID passed is a user_id instead of doctor_id
        if (data.isEmpty) {
          debugPrint(
            'No schedules found for ID: $doctorId. This might be a user_id, trying to convert to doctor_id...',
          );

          // Try to get the actual doctor_id by looking up the user_id in the doctors table
          try {
            final doctorInfo = await _getDoctorInfoByUserId(doctorId);
            if (doctorInfo != null) {
              final actualDoctorId = doctorInfo['doctor_id'];
              debugPrint(
                'Found actual doctor_id: $actualDoctorId for user_id: $doctorId',
              );

              // Make another request with the correct doctor_id
              final correctedResponse = await http.get(
                Uri.parse(
                  '${ApiConstants.baseUrl}/doctor-schedules/doctor/$actualDoctorId',
                ),
                headers: {
                  'Authorization': 'Bearer $token',
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              );

              if (correctedResponse.statusCode == 200) {
                final correctedResponseBody = json.decode(
                  correctedResponse.body,
                );
                final List<dynamic> correctedData =
                    correctedResponseBody['data'];
                debugPrint(
                  'Corrected request schedule data received: ${correctedData.length} schedules',
                );

                return _parseSchedules(correctedData);
              } else {
                debugPrint(
                  'Corrected request failed: ${correctedResponse.statusCode} - ${correctedResponse.body}',
                );
                return {};
              }
            } else {
              debugPrint(
                'Could not find doctor record for user_id: $doctorId, trying with ID directly',
              );
              // If we can't find the mapping, just return the empty result
              return {};
            }
          } catch (conversionError) {
            debugPrint('Error during ID conversion: $conversionError');
            return {};
          }
        }

        return _parseSchedules(data);
      } else if (response.statusCode == 403) {
        debugPrint(
          'Tidak diotorisasi (403) - mungkin belum login: ${response.body}',
        );
        return {}; // Kembalikan map kosong jika tidak diotorisasi
      } else if (response.statusCode == 404) {
        debugPrint('Jadwal dokter tidak ditemukan (404): ${response.body}');
        return {}; // Return empty map if no schedules found
      } else {
        debugPrint(
          'Gagal mengambil jadwal dokter: ${response.statusCode} - ${response.body}',
        );
        return {};
      }
    } catch (e) {
      debugPrint('Gagal mengambil jadwal dokter: $e');
      return {};
    }
  }

  // Helper function to get doctor info by user_id
  static Future<Map<String, dynamic>?> _getDoctorInfoByUserId(
    int userId,
  ) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint(
        'Tidak ada token auth, tidak bisa mengambil info dokter by user_id',
      );
      return null;
    }

    try {
      // Try to get the user information first to see if we can get their actual doctor_id
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/user'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body)['data'];
        final currentUserId = userData['id'];

        // Only try to map the IDs if the requesting user is the same as the userId being looked up
        // This is a fallback approach - normally we'd need a direct API to translate user_id to doctor_id
        debugPrint('Current user ID: $currentUserId, Looking up: $userId');
      }

      debugPrint(
        'Attempting to find doctor schedules by user_id since direct lookup failed',
      );

      // Alternative approach: try to get all schedules and find those matching the user_id
      // This is a workaround if direct mapping is not available through the API
      final schedulesResponse = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctor-schedules'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (schedulesResponse.statusCode == 200) {
        final schedulesBody = json.decode(schedulesResponse.body);
        final List<dynamic> allSchedules = schedulesBody['data'];

        // Filter schedules by looking for those associated with doctors who have this user_id
        // This part can be a workaround but would be inefficient for large datasets
        debugPrint('Found ${allSchedules.length} total schedules in system');
      }

      return null;
    } catch (e) {
      debugPrint('Error getting doctor info by user_id: $e');
      return null;
    }
  }

  // Helper function to parse schedule data
  static Map<String, List<Schedule>> _parseSchedules(List<dynamic> data) {
    Map<String, List<Schedule>> schedules = {};

    // Format response data into day-based map
    for (final scheduleData in data) {
      debugPrint(
        'Schedule data: ${scheduleData.toString()}',
      ); // Log individual schedule
      String dayOfWeek = scheduleData['day_name']?.toLowerCase() ?? 'unknown';
      debugPrint('Day of week extracted: $dayOfWeek'); // Log the day name

      if (!schedules.containsKey(dayOfWeek)) {
        schedules[dayOfWeek] = [];
      }

      // Convert the schedule data to Schedule object
      final schedule = Schedule(
        time: '${scheduleData['start_time']} - ${scheduleData['end_time']}',
        clinic: scheduleData['clinic_name'] ?? 'Unknown Clinic',
        day: scheduleData['day_name'] ?? 'Unknown Day',
      );

      debugPrint(
        'Created schedule: ${schedule.time} at ${schedule.clinic} on ${schedule.day}',
      ); // Log created schedule

      schedules[dayOfWeek]?.add(schedule);
    }

    debugPrint('Final schedules map: $schedules'); // Log final map
    return schedules;
  }

  // Function to update doctor's online status using the doctor profile update endpoint
  static Future<void> updateUserOnlineStatus(bool isOnline) async {
    final String? token = await _getToken();

    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengupdate status online');
      return;
    }

    try {
      // Update using the doctor profile endpoint which handles online status
      final response = await http.put(
        Uri.parse('$baseUrl/doctor/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'is_online': isOnline}),
      );

      if (response.statusCode == 200) {
        debugPrint(
          'Status online berhasil diupdate: ${isOnline ? "ONLINE" : "OFFLINE"}',
        );

        // Emit status update ke WebSocket agar semua pasien bisa mengetahui perubahan secara real-time
        try {
          // Dapatkan informasi user untuk mengirimkan update
          final userResponse = await http.get(
            Uri.parse('$baseUrl/user'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          );

          if (userResponse.statusCode == 200) {
            final userData = json.decode(userResponse.body)['data'];
            final userId = userData['id'] ?? userData['user_id'];
            final userName = userData['full_name'] ?? userData['name'] ?? '';

            // Kirim update status ke WebSocket
            if (WebSocketService.isConnected()) {
              WebSocketService.sendStatusUpdate(userId, userName, isOnline);
            }
          }
        } catch (wsError) {
          debugPrint('Gagal mengirim update status ke WebSocket: $wsError');
        }
      } else {
        debugPrint(
          'Gagal mengupdate status online: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error mengupdate status online: $e');
    }
  }
}
