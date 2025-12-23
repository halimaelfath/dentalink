import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/local_chat_service.dart';

class ConsultationSessionService {
  static const String _sessionKey = 'active_consultation_session';
  static const String _consultationMessagesKey = 'consultation_messages_';
  static const String _activeConsultationStatusKey =
      'active_consultation_status_';

  // Membuka sesi konsultasi baru
  static Future<void> openConsultationSession(
    int consultationId,
    int userId,
    String userName,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionData = {
      'consultation_id': consultationId,
      'user_id': userId,
      'user_name': userName,
      'opened_at': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_sessionKey, json.encode(sessionData));

    // Tandai konsultasi ini sebagai aktif
    await prefs.setBool('$_activeConsultationStatusKey$consultationId', true);
  }

  // Mendapatkan sesi konsultasi aktif
  static Future<Map<String, dynamic>?> getActiveConsultationSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionJson = prefs.getString(_sessionKey);
    if (sessionJson != null) {
      return json.decode(sessionJson);
    }
    return null;
  }

  // Menutup sesi konsultasi aktif
  static Future<void> closeConsultationSession() async {
    final prefs = await SharedPreferences.getInstance();
    final session = await getActiveConsultationSession();

    if (session != null) {
      int? consultationId = session['consultation_id'];

      // Hapus status aktif konsultasi ini
      if (consultationId != null) {
        await prefs.remove('$_activeConsultationStatusKey$consultationId');
      }
    }

    await prefs.remove(_sessionKey);
  }

  // Menyimpan pesan untuk konsultasi tertentu
  static Future<void> saveMessageToConsultation(
    int consultationId,
    Message message,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_consultationMessagesKey$consultationId';

    String? messagesJson = prefs.getString(key);
    if (messagesJson == null) return;
    List<dynamic> messages = json.decode(messagesJson);

    messages.add(message.toJson());

    await prefs.setString(key, json.encode(messages));
  }

  // Menyimpan banyak pesan untuk konsultasi tertentu
  static Future<void> saveMessagesToConsultation(
    int consultationId,
    List<Message> messages,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_consultationMessagesKey$consultationId';

    List<dynamic> messagesJsonList = [];
    for (var message in messages) {
      messagesJsonList.add(message.toJson());
    }

    await prefs.setString(key, json.encode(messagesJsonList));
  }

  // Mendapatkan pesan dari konsultasi tertentu
  static Future<List<Message>> getMessagesFromConsultation(
    int consultationId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_consultationMessagesKey$consultationId';

    String? messagesJson = prefs.getString(key);
    if (messagesJson == null) return [];
    final List<dynamic> messagesJsonList = json.decode(messagesJson);
    return messagesJsonList.map((json) => Message.fromJson(json)).toList();

    return [];
  }

  // Membersihkan pesan dari konsultasi tertentu
  static Future<void> clearMessagesFromConsultation(int consultationId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_consultationMessagesKey$consultationId';
    await prefs.remove(key);
  }

  // Cek apakah konsultasi masih aktif
  static Future<bool> isConsultationActive(int consultationId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_activeConsultationStatusKey$consultationId') ??
        false;
  }

  // Menyimpan ID konsultasi yang ditutup untuk referensi riwayat
  static Future<void> addEndedConsultation(int consultationId) async {
    final prefs = await SharedPreferences.getInstance();
    final endedKey = 'ended_consultations';

    String? endedJson = prefs.getString(endedKey);
    List<dynamic> endedConsultations = [];
    if (endedJson != null) {
      try {
        endedConsultations = json.decode(endedJson);
      } catch (e) {
        endedConsultations = [];
      }
    }

    if (!endedConsultations.contains(consultationId)) {
      endedConsultations.add(consultationId);
      await prefs.setString(endedKey, json.encode(endedConsultations));
    }
  }

  // Mendapatkan daftar konsultasi yang telah ditutup
  static Future<List<int>> getEndedConsultations() async {
    final prefs = await SharedPreferences.getInstance();
    final endedKey = 'ended_consultations';

    String? endedJson = prefs.getString(endedKey);
    if (endedJson == null) return [];
    final List<dynamic> endedConsultations = json.decode(endedJson);
    return endedConsultations.cast<int>();

    return [];
  }

  // Mendapatkan ID konsultasi aktif saat ini
  static Future<int?> getCurrentActiveConsultationId() async {
    final session = await getActiveConsultationSession();
    return session != null ? session['consultation_id'] : null;
  }

  // Fungsi untuk mendapatkan semua pesan dari konsultasi aktif
  static Future<List<Message>> getActiveConsultationMessages() async {
    final activeConsultationId = await getCurrentActiveConsultationId();
    if (activeConsultationId != null) {
      return await getMessagesFromConsultation(activeConsultationId);
    }
    return [];
  }

  // Fungsi untuk menyimpan pesan ke konsultasi aktif
  static Future<void> saveMessageToActiveConsultation(Message message) async {
    final activeConsultationId = await getCurrentActiveConsultationId();
    if (activeConsultationId != null) {
      await saveMessageToConsultation(activeConsultationId, message);
    }
  }

  // Fungsi untuk menyimpan banyak pesan ke konsultasi aktif
  static Future<void> saveMessagesToActiveConsultation(
    List<Message> messages,
  ) async {
    final activeConsultationId = await getCurrentActiveConsultationId();
    if (activeConsultationId != null) {
      await saveMessagesToConsultation(activeConsultationId, messages);
    }
  }

  // Fungsi untuk membersihkan semua data sesi
  static Future<void> clearAllSessionData() async {
    final prefs = await SharedPreferences.getInstance();

    // Hapus sesi aktif
    await prefs.remove(_sessionKey);

    // Hapus semua data terkait konsultasi
    final keys = prefs.getKeys();
    for (String key in keys) {
      if (key.startsWith(_consultationMessagesKey) ||
          key.startsWith(_activeConsultationStatusKey)) {
        await prefs.remove(key);
      }
    }
  }

  // Fungsi untuk membersihkan pesan lokal untuk user tertentu (untuk membuat sesi baru yang bersih)
  static Future<void> clearLocalMessagesForUser(int userId) async {
    await LocalChatService.clearChatHistory(userId);
  }
}
