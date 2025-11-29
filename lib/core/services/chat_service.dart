import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/services/websocket_service.dart';
import 'package:dentalink/core/services/message_service.dart';
import 'package:dentalink/core/services/local_chat_service.dart';
import 'package:dentalink/core/services/chat_session_service.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/constants/api_constants.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  // Inisialisasi layanan-layanan
  static Future<void> initialize() async {
    await WebSocketService.initialize();
  }

  // Method untuk mendapatkan pesan
  static Future<List<Message>> getMessages(int userId) async {
    return await MessageService.getMessages(userId);
  }

  // Method untuk mendapatkan kontak (pengguna yang pernah berinteraksi)
  static Future<List<User>> getContacts() async {
    return await MessageService.getContacts();
  }

  // Method untuk mendapatkan semua pasien (jika diperlukan untuk dokter)
  static Future<List<User>> getAllPatients() async {
    return await MessageService.getUsersByRole('pasien');
  }

  // Method untuk mendapatkan semua kontak berdasarkan riwayat pesan
  static Future<List<User>> getAllContactsByMessages() async {
    // Get all user IDs from messages where current user is involved
    return await MessageService.getContacts();
  }

  // Method untuk mendapatkan dokter
  static Future<List<User>> getDoctors() async {
    return await MessageService.getDoctors();
  }

  // Method untuk mendapatkan status dokter secara spesifik
  static Future<User?> getDoctorById(int doctorId) async {
    return await MessageService.getDoctorById(doctorId);
  }

  // Method untuk mencari pengguna
  static Future<List<User>> searchUsers(String query) async {
    return await MessageService.searchUsers(query);
  }

  // Method untuk mengirim pesan melalui WebSocket (utama untuk real-time)
  static void sendRealTimeMessage(int? senderId, int? receiverId, String message, String type) {
    if (WebSocketService.isConnected()) {
      WebSocketService.sendMessage(senderId, receiverId, message, type);
    } else {
      print('WebSocket not connected, message will be sent via API only');
    }
  }

  // Method untuk mengirim pesan ke server (untuk riwayat)
  static Future<Message> sendMessage(int receiverId, String message, String type) async {
    try {
      return await MessageService.sendMessage(receiverId, message, type);
    } catch (e) {
      print('Gagal mengirim pesan via API: $e');
      // Jika API gagal, kembalikan pesan dengan data lokal sementara
      return Message(
        message: message,
        type: type,
        timestamp: DateTime.now().toIso8601String(),
        isRead: false,
      );
    }
  }

  // Method untuk menandai pesan sebagai dibaca
  static Future<void> markAsRead(int userId) async {
    await MessageService.markAsRead(userId);
  }

  // Stream untuk pesan real-time dari WebSocket
  static Stream<Message> get messageStream => WebSocketService.messageStream;

  // Method untuk berhenti dari WebSocket
  static void disconnect() {
    WebSocketService.disconnect();
  }

  // Method untuk dispose WebSocket saat aplikasi benar-benar ditutup
  static void dispose() {
    WebSocketService.dispose();
  }

  // Method untuk bergabung ke room chat
  static void joinChatRoom(String roomId) {
    WebSocketService.joinChatRoom(roomId);
  }

  // Method untuk meninggalkan room chat
  static void leaveChatRoom(String roomId) {
    WebSocketService.leaveChatRoom(roomId);
  }

  // Method untuk menandakan sedang mengetik
  static void startTyping(int? receiverId) {
    WebSocketService.startTyping(receiverId);
  }

  // Method untuk menandakan selesai mengetik
  static void stopTyping(int? receiverId) {
    WebSocketService.stopTyping(receiverId);
  }

  // Getter untuk koneksi WebSocket
  static bool get isConnected => WebSocketService.isConnected();

  // Fungsi untuk membuka sesi chat
  static Future<void> openChatSession(int userId, String userName) async {
    await ChatSessionService.openSession(userId, userName);
  }

  // Fungsi untuk mendapatkan sesi chat aktif
  static Future<Map<String, dynamic>?> getActiveSession() async {
    return await ChatSessionService.getActiveSession();
  }

  // Fungsi untuk menutup sesi chat
  static Future<void> closeChatSession() async {
    await ChatSessionService.closeSession();
  }

  // Fungsi untuk mengecek apakah sedang ada sesi aktif
  static Future<bool> isSessionActive(int userId) async {
    return await ChatSessionService.isActiveSession(userId);
  }

  // Fungsi untuk mendapatkan pesan offline (menggunakan LocalChatService karena ChatSessionService sudah digunakan)
  static Future<List<Message>> getOfflineMessagesForUser(int userId) async {
    return await LocalChatService.getOfflineMessages(userId);
  }

  // Fungsi untuk menghapus pesan offline setelah dikirim (menggunakan LocalChatService karena ChatSessionService sudah digunakan)
  static Future<void> clearOfflineMessagesForUser(int userId) async {
    await LocalChatService.clearOfflineMessages(userId);
  }

  // Fungsi untuk mengirim pesan offline saat koneksi kembali
  static Future<void> sendOfflineMessages() async {
    // Ini sekarang akan dipanggil dari WebSocketService saat koneksi kembali
    // Kita tetap jaga fungsinya untuk kompatibilitas
    try {
      final session = await getActiveSession();
      if (session != null) {
        final userId = session['user_id'] as int;
        final offlineMessages = await getOfflineMessagesForUser(userId);

        for (var message in offlineMessages) {
          // Kirim melalui WebSocket
          if (isConnected) {
            sendRealTimeMessage(message.senderId, message.receiverId, message.message!, message.type!);

            // Hapus dari offline setelah berhasil dikirim
            await clearOfflineMessagesForUser(userId);
          }
        }
      }
    } catch (e) {
      print('Error sending offline messages: $e');
    }
  }

  // Fungsi untuk menyimpan pesan ke lokal
  static Future<void> saveLocalMessage(int receiverId, Message message) async {
    await LocalChatService.saveMessage(receiverId, message);
  }

  // Fungsi untuk menyimpan banyak pesan ke lokal
  static Future<void> saveLocalMessages(int receiverId, List<Message> messages) async {
    await LocalChatService.saveMessages(receiverId, messages);
  }

  // Fungsi untuk mendapatkan pesan lokal
  static Future<List<Message>> getLocalMessages(int receiverId) async {
    return await LocalChatService.getMessages(receiverId);
  }

  // Fungsi untuk menyimpan pesan offline
  static Future<void> saveOfflineMessage(int receiverId, Message message) async {
    await LocalChatService.saveOfflineMessage(receiverId, message);
  }

  // Fungsi untuk mendapatkan pesan offline
  static Future<List<Message>> getOfflineMessages(int receiverId) async {
    return await LocalChatService.getOfflineMessages(receiverId);
  }

  // Fungsi untuk menghapus pesan offline setelah dikirim
  static Future<void> clearOfflineMessages(int receiverId) async {
    await LocalChatService.clearOfflineMessages(receiverId);
  }

  // Fungsi untuk menggabungkan pesan lokal, offline, dan dari API
  static Future<List<Message>> getCombinedMessages(int userId) async {
    // Ambil pesan dari API
    List<Message> apiMessages = [];
    try {
      apiMessages = await MessageService.getMessages(userId);
    } catch (e) {
      print('Gagal mengambil pesan dari API: $e');
    }

    // Ambil pesan dari lokal
    List<Message> localMessages = await LocalChatService.getMessages(userId);

    // Ambil pesan offline
    List<Message> offlineMessages = await LocalChatService.getOfflineMessages(userId);

    // Gabungkan dan urutkan berdasarkan timestamp
    List<Message> allMessages = [...apiMessages, ...localMessages, ...offlineMessages];
    allMessages.sort((a, b) => DateTime.parse(a.timestamp!).compareTo(DateTime.parse(b.timestamp!)));

    return allMessages;
  }

  // Method untuk menambahkan listener pesan
  static void addMessageListener(Function(Map<String, dynamic>) listener) {
    WebSocketService.addMessageListener(listener);
  }

  // Method untuk menghapus listener pesan
  static void removeMessageListener(Function(Map<String, dynamic>) listener) {
    WebSocketService.removeMessageListener(listener);
  }

  // Method untuk menambahkan listener status update
  static void addStatusUpdateListener(Function(Map<String, dynamic>) listener) {
    WebSocketService.addStatusUpdateListener(listener);
  }

  // Method untuk menghapus listener status update
  static void removeStatusUpdateListener(Function(Map<String, dynamic>) listener) {
    WebSocketService.removeStatusUpdateListener(listener);
  }

  // Method untuk menghubungkan WebSocket setelah login
  static Future<void> connectWebSocket() async {
    await WebSocketService.connect();

    // Jika terkoneksi, kirim pesan offline yang tertunda
    if (isConnected) {
      await sendOfflineMessages();
    }
  }

  // Method untuk mengupdate status online pengguna
  static Future<void> updateUserOnlineStatus(bool isOnline) async {
    await MessageService.updateUserOnlineStatus(isOnline);
  }

  // Fungsi baru untuk mengelola konsultasi - mulai konsultasi
  static Future<ConsultationModel.Consultation> startConsultation(int patientId) async {
    final String? token = await _getToken();
    if (token == null) {
      throw Exception('No auth token available');
    }

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.BASE_URL}/consultations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'patient_id': patientId,
        }),
      );

      if (response.statusCode == 201) {
        return ConsultationModel.Consultation.fromJson(json.decode(response.body)['data']);
      } else {
        throw Exception('Failed to start consultation: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error starting consultation: $e');
      throw e;
    }
  }

  // Fungsi baru untuk mengakhiri konsultasi
  static Future<ConsultationModel.Consultation> endConsultation(int consultationId) async {
    final String? token = await _getToken();
    if (token == null) {
      throw Exception('No auth token available');
    }

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/$consultationId/end'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return ConsultationModel.Consultation.fromJson(json.decode(response.body)['data']);
      } else {
        throw Exception('Failed to end consultation: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error ending consultation: $e');
      throw e;
    }
  }

  // Fungsi baru untuk mendapatkan konsultasi aktif
  static Future<List<ConsultationModel.Consultation>> getActiveConsultations() async {
    final String? token = await _getToken();
    if (token == null) {
      print('Tidak ada token auth, tidak bisa mengambil konsultasi aktif');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/active'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => ConsultationModel.Consultation.fromJson(json)).toList();
      } else {
        print('Gagal mengambil konsultasi aktif: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error mengambil konsultasi aktif: $e');
      return [];
    }
  }

  // Fungsi baru untuk mendapatkan konsultasi yang telah diakhiri
  static Future<List<ConsultationModel.Consultation>> getEndedConsultations() async {
    final String? token = await _getToken();
    if (token == null) {
      print('Tidak ada token auth, tidak bisa mengambil konsultasi yang diakhiri');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/ended'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => ConsultationModel.Consultation.fromJson(json)).toList();
      } else {
        print('Gagal mengambil konsultasi yang diakhiri: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error mengambil konsultasi yang diakhiri: $e');
      return [];
    }
  }

  // Fungsi pembantu untuk mengambil token
  static Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
}