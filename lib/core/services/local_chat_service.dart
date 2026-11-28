import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';

class LocalChatService {
  static const String _chatHistoryKey = 'chat_history_';

  // Menyimpan pesan ke lokal
  static Future<void> saveMessage(int receiverId, Message message) async {
    // 1. Selalu simpan ke lokal umum untuk referensi dan robustness
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> history = await getChatHistory(receiverId);

      // Tambahkan pesan ke riwayat
      history['messages'] = history['messages'] ?? [];
      history['messages'].add(message.toJson());

      // Simpan kembali ke shared preferences
      await prefs.setString(
        '$_chatHistoryKey$receiverId',
        json.encode(history),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan pesan ke lokal umum: $e');
    }

    // 2. Simpan juga ke konsultasi aktif jika ada (untuk sinkronisasi sesi)
    final activeConsultationId =
        await ConsultationSessionService.getCurrentActiveConsultationId();
    if (activeConsultationId != null) {
      await ConsultationSessionService.saveMessageToActiveConsultation(message);
    }
  }

  // Menyimpan banyak pesan sekaligus
  static Future<void> saveMessages(
    int receiverId,
    List<Message> messages,
  ) async {
    // 1. Selalu simpan ke lokal umum
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> history = await getChatHistory(receiverId);

      // Tambahkan pesan-pesan ke riwayat
      history['messages'] = history['messages'] ?? [];
      for (var message in messages) {
        history['messages'].add(message.toJson());
      }

      // Simpan kembali ke shared preferences
      await prefs.setString(
        '$_chatHistoryKey$receiverId',
        json.encode(history),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan banyak pesan ke lokal: $e');
    }

    // 2. Simpan juga ke konsultasi aktif jika ada
    final activeConsultationId =
        await ConsultationSessionService.getCurrentActiveConsultationId();
    if (activeConsultationId != null) {
      await ConsultationSessionService.saveMessagesToActiveConsultation(
        messages,
      );
    }
  }

  // Mendapatkan pesan-pesan dari lokal (konsultasi aktif dan lokal umum)
  static Future<List<Message>> getMessages(int receiverId) async {
    List<Message> allMessages = [];

    // Ambil pesan dari konsultasi aktif (jika ada)
    List<Message> activeConsultationMessages =
        await ConsultationSessionService.getActiveConsultationMessages();
    allMessages.addAll(activeConsultationMessages);

    // Juga ambil pesan dari lokal umum (pesan yang disimpan ketika tidak ada konsultasi aktif)
    final prefs = await SharedPreferences.getInstance();
    String? historyJson = prefs.getString('$_chatHistoryKey$receiverId');
    if (historyJson != null) {
      try {
        Map<String, dynamic> history = json.decode(historyJson);
        List<dynamic> messagesData = history['messages'] ?? [];

        for (var messageData in messagesData) {
          try {
            Message message = Message.fromJson(messageData);
            allMessages.add(message);
          } catch (e) {
            debugPrint('Gagal mengkonversi pesan dari lokal: $e');
          }
        }
      } catch (e) {
        debugPrint('Gagal parsing history chat lokal: $e');
      }
    }

    // Hapus duplikat berdasarkan ID atau kombinasi konten dan timestamp
    Set<String> uniqueKeys = <String>{};
    List<Message> uniqueMessages = <Message>[];

    for (Message message in allMessages) {
      // Buat key unik berdasarkan ID (jika tersedia) atau kombinasi konten dan timestamp
      String key =
          message.id?.toString() ??
          '${message.message}_${message.timestamp}_${message.senderId}_${message.receiverId}';

      if (!uniqueKeys.contains(key)) {
        uniqueKeys.add(key);
        uniqueMessages.add(message);
      }
    }

    // Urutkan berdasarkan timestamp
    uniqueMessages.sort((a, b) {
      DateTime timeA = DateTime.parse(
        a.timestamp ?? DateTime.now().toIso8601String(),
      );
      DateTime timeB = DateTime.parse(
        b.timestamp ?? DateTime.now().toIso8601String(),
      );
      return timeA.compareTo(timeB);
    });

    return uniqueMessages;
  }

  // Mendapatkan riwayat chat dari lokal
  static Future<Map<String, dynamic>> getChatHistory(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    String? historyJson = prefs.getString('$_chatHistoryKey$receiverId');
    if (historyJson == null) return {'messages': []};

    try {
      return json.decode(historyJson);
    } catch (e) {
      return {'messages': []};
    }
  }

  // Menghapus riwayat chat lokal
  static Future<void> clearChatHistory(int receiverId) async {
    // Hapus pesan dari konsultasi aktif
    final activeConsultationId =
        await ConsultationSessionService.getCurrentActiveConsultationId();
    if (activeConsultationId != null) {
      await ConsultationSessionService.clearMessagesFromConsultation(
        activeConsultationId,
      );
    }

    // Hapus pesan dari lokal umum
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_chatHistoryKey$receiverId');
  }

  // Menyimpan pesan sementara jika WebSocket offline
  static Future<void> saveOfflineMessage(
    int receiverId,
    Message message,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'offline_messages_$receiverId';

    String? offlineMessagesJson = prefs.getString(key);
    List<dynamic> offlineMessages = [];
    if (offlineMessagesJson != null) {
      try {
        offlineMessages = json.decode(offlineMessagesJson);
      } catch (e) {
        offlineMessages = [];
      }
    }

    offlineMessages.add(message.toJson());

    await prefs.setString(key, json.encode(offlineMessages));
  }

  // Mendapatkan pesan offline untuk dikirim saat koneksi kembali
  static Future<List<Message>> getOfflineMessages(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'offline_messages_$receiverId';

    String? offlineMessagesJson = prefs.getString(key);
    if (offlineMessagesJson == null) return [];

    try {
      final List<dynamic> messagesJson = json.decode(offlineMessagesJson);
      List<Message> messages = messagesJson
          .map((json) => Message.fromJson(json))
          .toList();

      // Hapus duplikat berdasarkan ID atau kombinasi konten dan timestamp
      Set<String> uniqueKeys = <String>{};
      List<Message> uniqueMessages = <Message>[];

      for (Message message in messages) {
        // Buat key unik berdasarkan ID (jika tersedia) atau kombinasi konten dan timestamp
        String key =
            message.id?.toString() ??
            '${message.message}_${message.timestamp}_${message.senderId}_${message.receiverId}';

        if (!uniqueKeys.contains(key)) {
          uniqueKeys.add(key);
          uniqueMessages.add(message);
        }
      }

      return uniqueMessages;
    } catch (e) {
      return [];
    }
  }

  // Menghapus pesan offline setelah berhasil dikirim
  static Future<void> clearOfflineMessages(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'offline_messages_$receiverId';
    await prefs.remove(key);
  }
}
