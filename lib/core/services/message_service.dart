import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/user.dart';

class MessageService {
  static const String _baseUrl = 'http://localhost:8000/api'; // Ganti dengan URL API Anda

  static Future<List<Message>> getMessages(int userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('No auth token');
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/messages/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => Message.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load messages: ${response.statusCode}');
    }
  }

  static Future<List<User>> getContacts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token');

    if (token == null) {
      // Jika tidak ada token, kembalikan list kosong
      return [];
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/messages/contacts'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      // Jika endpoint contacts gagal, kita bisa mengambil semua pengguna dari endpoint lain
      // Endpoint ini harus disiapkan di backend untuk mengembalikan semua pengguna
      try {
        final allUsersResponse = await http.get(
          Uri.parse('$_baseUrl/users'), // Endpoint alternatif untuk mendapatkan semua pengguna
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        if (allUsersResponse.statusCode == 200) {
          final List<dynamic> data = json.decode(allUsersResponse.body)['data'];
          return data.map((json) => User.fromJson(json)).toList();
        } else {
          // Jika semua endpoint gagal, kembalikan list kosong
          return [];
        }
      } catch (e) {
        print('Error saat mengambil daftar kontak: $e');
        return [];
      }
    }
  }

  static Future<List<User>> getDoctors() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token');

    if (token == null) {
      // Jika tidak ada token, kembalikan list kosong
      return [];
    }

    // Ambil semua kontak dan filter hanya dokter
    final allUsers = await getContacts();
    // Filter hanya user dengan role dokter
    return allUsers.where((user) =>
      user.role != null &&
      (user.role!.toLowerCase() == 'doctor' || user.role!.toLowerCase() == 'dokter')
    ).toList();
  }

  static Future<List<User>> searchUsers(String query) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token');

    if (token == null) {
      // Jika tidak ada token, kembalikan list kosong
      return [];
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/messages/search?q=$query'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      // Kembalikan list kosong jika gagal
      return [];
    }
  }

  static Future<Message> sendMessage(int receiverId, String message, String type) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('No auth token');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/messages'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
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
      throw Exception('Failed to send message: ${response.statusCode}');
    }
  }

  static Future<void> markAsRead(int userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token');

    if (token == null) {
      // Jika tidak ada token, lewati operasi
      return;
    }

    final response = await http.put(
      Uri.parse('$_baseUrl/messages/$userId/read'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      // Tidak melempar exception karena ini bukan operasi kritis
      print('Gagal menandai pesan sebagai dibaca: ${response.statusCode}');
    }
  }
}