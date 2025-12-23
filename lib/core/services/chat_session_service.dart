import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dentalink/core/models/message.dart';

class ChatSessionService {
  static const String _sessionKey = 'active_chat_session';
  static const String _offlineMessagesKey = 'offline_messages';
  
  // Membuka sesi chat dengan pengguna tertentu
  static Future<void> openSession(int userId, String userName) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionData = {
      'user_id': userId,
      'user_name': userName,
      'opened_at': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_sessionKey, json.encode(sessionData));
  }

  // Mendapatkan sesi chat aktif
  static Future<Map<String, dynamic>?> getActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionJson = prefs.getString(_sessionKey);
    if (sessionJson != null) {
      return json.decode(sessionJson);
    }
    return null;
  }

  // Menutup sesi chat aktif
  static Future<void> closeSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  // Menyimpan pesan offline yang terkait dengan session tertentu
  static Future<void> saveOfflineMessage(int userId, Message message) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_offlineMessagesKey}_$userId';
    
    String? offlineMessagesJson = prefs.getString(key);
    if (offlineMessagesJson == null) return;
    List<dynamic> offlineMessages = json.decode(offlineMessagesJson);
    
    offlineMessages.add(message.toJson());
    
    await prefs.setString(key, json.encode(offlineMessages));
  }

  // Mendapatkan pesan offline untuk user tertentu
  static Future<List<Message>> getOfflineMessages(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_offlineMessagesKey}_$userId';
    
    String? offlineMessagesJson = prefs.getString(key);
    if (offlineMessagesJson == null) return [];
    final List<dynamic> messagesJson = json.decode(offlineMessagesJson);
    return messagesJson.map((json) => Message.fromJson(json)).toList();
      
    return [];
  }

  // Menghapus pesan offline untuk user tertentu
  static Future<void> clearOfflineMessages(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_offlineMessagesKey}_$userId';
    await prefs.remove(key);
  }

  // Menghapus semua pesan offline
  static Future<void> clearAllOfflineMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final keysToRemove = <String>[];
    
    // Dapatkan semua key yang relevan
    final allKeys = prefs.getKeys();
    for (String key in allKeys) {
      if (key.startsWith(_offlineMessagesKey)) {
        keysToRemove.add(key);
      }
    }
    
    for (String key in keysToRemove) {
      await prefs.remove(key);
    }
  }

  // Mengecek apakah sedang ada sesi aktif dengan user tertentu
  static Future<bool> isActiveSession(int userId) async {
    final session = await getActiveSession();
    return session != null && session['user_id'] == userId;
  }

  // Mendapatkan ID user dari sesi aktif
  static Future<int?> getActiveSessionUserId() async {
    final session = await getActiveSession();
    if (session != null) {
      return session['user_id'];
    }
    return null;
  }

  // Mendapatkan nama user dari sesi aktif
  static Future<String?> getActiveSessionUserName() async {
    final session = await getActiveSession();
    if (session != null) {
      return session['user_name'];
    }
    return null;
  }
}