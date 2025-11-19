import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dentalink/core/models/message.dart';

class LocalChatService {
  static const String _chatHistoryKey = 'chat_history';

  // Menyimpan pesan ke lokal
  static Future<void> saveMessage(int receiverId, Message message) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> history = await getChatHistory(receiverId);

    // Tambahkan pesan ke riwayat
    history['messages'] = history['messages'] ?? [];
    history['messages'].add(message.toJson());

    // Simpan kembali ke shared preferences
    await prefs.setString('${_chatHistoryKey}_$receiverId', json.encode(history));
  }

  // Menyimpan banyak pesan sekaligus
  static Future<void> saveMessages(int receiverId, List<Message> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> history = await getChatHistory(receiverId);

    // Tambahkan pesan-pesan ke riwayat
    history['messages'] = history['messages'] ?? [];
    for (var message in messages) {
      history['messages'].add(message.toJson());
    }

    // Simpan kembali ke shared preferences
    await prefs.setString('${_chatHistoryKey}_$receiverId', json.encode(history));
  }

  // Mendapatkan riwayat chat dari lokal
  static Future<Map<String, dynamic>> getChatHistory(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    String? historyJson = prefs.getString('${_chatHistoryKey}_$receiverId');

    if (historyJson != null) {
      return json.decode(historyJson);
    }

    return {'messages': []};
  }

  // Mendapatkan pesan-pesan dari lokal
  static Future<List<Message>> getMessages(int receiverId) async {
    final Map<String, dynamic> history = await getChatHistory(receiverId);
    final List<dynamic> messagesJson = history['messages'] ?? [];

    return messagesJson.map((json) => Message.fromJson(json)).toList();
  }

  // Menghapus riwayat chat lokal
  static Future<void> clearChatHistory(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${_chatHistoryKey}_$receiverId');
  }

  // Menyimpan pesan sementara jika WebSocket offline
  static Future<void> saveOfflineMessage(int receiverId, Message message) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'offline_messages_$receiverId';

    String? offlineMessagesJson = prefs.getString(key);
    List<dynamic> offlineMessages = offlineMessagesJson != null ? json.decode(offlineMessagesJson) : [];

    offlineMessages.add(message.toJson());

    await prefs.setString(key, json.encode(offlineMessages));
  }

  // Mendapatkan pesan offline untuk dikirim saat koneksi kembali
  static Future<List<Message>> getOfflineMessages(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'offline_messages_$receiverId';

    String? offlineMessagesJson = prefs.getString(key);
    if (offlineMessagesJson != null) {
      final List<dynamic> messagesJson = json.decode(offlineMessagesJson);
      return messagesJson.map((json) => Message.fromJson(json)).toList();
    }

    return [];
  }

  // Menghapus pesan offline setelah berhasil dikirim
  static Future<void> clearOfflineMessages(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'offline_messages_$receiverId';
    await prefs.remove(key);
  }
}