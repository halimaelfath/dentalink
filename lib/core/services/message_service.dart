import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/constants/api_constants.dart';

class MessageService {
  static const String baseUrl = ApiConstants.BASE_URL;

  // Fungsi pembantu untuk mengambil token auth
  static Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<List<Message>> getMessages(int userId) async {
    final String? token = await _getToken();

    if (token == null) {
      print('Tidak ada token auth, tidak bisa mengambil pesan');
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
        print('Tidak diotorisasi (403) - mungkin belum login: ${response.body}');
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else {
        print('Gagal mengambil pesan: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Gagal mengambil pesan: $e');
      return [];
    }
  }

  static Future<List<User>> getContacts() async {
    final String? token = await _getToken();

    if (token == null) {
      print('Tidak ada token auth, tidak bisa mengambil kontak');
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
        print('Tidak diotorisasi (403) - mungkin belum login: ${response.body}');
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else {
        print('Gagal mengambil kontak: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Gagal mengambil kontak: $e');
      return [];
    }
  }

  static Future<List<User>> getDoctors() async {
    final String? token = await _getToken();

    if (token == null) {
      print('Tidak ada token auth, tidak bisa mengambil daftar dokter');
      return [];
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
        return data.map((json) => User.fromJson(json)).toList();
      } else if (response.statusCode == 403) {
        print('Tidak diotorisasi (403) - mungkin belum login: ${response.body}');
        return []; // Kembalikan list kosong jika tidak diotorisasi
      } else if (response.statusCode == 404) {
        print('Doctor role not found: ${response.body}');
        return []; // Kembalikan list kosong jika role dokter tidak ditemukan
      } else {
        print('Gagal mengambil daftar dokter: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Gagal mengambil daftar dokter: $e');
      return [];
    }
  }

  static Future<List<User>> searchUsers(String query) async {
    final String? token = await _getToken();

    if (token == null) {
      print('Tidak ada token auth, tidak bisa mencari pengguna');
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
        print('Gagal mencari pengguna: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Gagal mencari pengguna: $e');
      return [];
    }
  }

  static Future<Message> sendMessage(int receiverId, String message, String type) async {
    final String? token = await _getToken();

    if (token == null) {
      print('Tidak ada token auth, tidak bisa mengirim pesan ke server');
      return Message(
        message: message,
        type: type,
        timestamp: DateTime.now().toIso8601String(),
        isRead: false,
      );
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'receiver_id': receiverId,
          'message': message,
          'type': type,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Message.fromJson(json.decode(response.body)['data']);
      } else {
        print('Gagal mengirim pesan: ${response.statusCode} - ${response.body}');
        return Message(
          message: message,
          type: type,
          timestamp: DateTime.now().toIso8601String(),
          isRead: false,
        );
      }
    } catch (e) {
      print('Error saat mengirim pesan: $e');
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
      print('Tidak ada token auth, tidak bisa menandai pesan sebagai dibaca');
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
        print('Gagal menandai pesan sebagai dibaca: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error saat menandai pesan sebagai dibaca: $e');
    }
  }
}