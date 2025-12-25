import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/services/websocket_service.dart';
import 'package:dentalink/core/services/message_service.dart';
import 'package:dentalink/core/services/local_chat_service.dart';
import 'package:dentalink/core/services/chat_session_service.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as consultation_model;
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/services/notification_tracker_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  // Cache untuk melacak pesan WebSocket yang diterima untuk mencegah duplikasi
  static final Map<int, Set<String>> _receivedWebSocketMessagesCache = {};

  // Inisialisasi layanan-layanan
  static Future<void> initialize() async {
    await WebSocketService.initialize();
  }

  // Method untuk mendapatkan pesan
  static Future<List<Message>> getMessages(int userId) async {
    return await MessageService.getMessages(userId);
  }

  // Method untuk mendapatkan pesan hanya dari konsultasi aktif
  static Future<List<Message>> getActiveConsultationMessages(int userId) async {
    return await MessageService.getActiveConsultationMessages(userId);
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
  static void sendRealTimeMessage(
    int? senderId,
    int? receiverId,
    String message,
    String type,
  ) {
    if (WebSocketService.isConnected()) {
      WebSocketService.sendMessage(senderId, receiverId, message, type);
    } else {
      debugPrint('WebSocket not connected, message will be sent via API only');
    }
  }

  // Method untuk mengirim pesan ke server (untuk riwayat)
  static Future<Message> sendMessage(
    int receiverId,
    String message,
    String type,
  ) async {
    try {
      return await MessageService.sendMessage(receiverId, message, type);
    } catch (e) {
      debugPrint('Gagal mengirim pesan via API: $e');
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
            sendRealTimeMessage(
              message.senderId,
              message.receiverId,
              message.message!,
              message.type!,
            );

            // Hapus dari offline setelah berhasil dikirim
            await clearOfflineMessagesForUser(userId);
          }
        }
      }
    } catch (e) {
      debugPrint('Error sending offline messages: $e');
    }
  }

  // Fungsi untuk menyimpan pesan ke lokal
  static Future<void> saveLocalMessage(int receiverId, Message message) async {
    await LocalChatService.saveMessage(receiverId, message);
  }

  // Fungsi untuk menyimpan banyak pesan ke lokal
  static Future<void> saveLocalMessages(
    int receiverId,
    List<Message> messages,
  ) async {
    await LocalChatService.saveMessages(receiverId, messages);
  }

  // Fungsi untuk mendapatkan pesan lokal
  static Future<List<Message>> getLocalMessages(int receiverId) async {
    return await LocalChatService.getMessages(receiverId);
  }

  // Fungsi untuk menyimpan pesan offline
  static Future<void> saveOfflineMessage(
    int receiverId,
    Message message,
  ) async {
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
      debugPrint('Gagal mengambil pesan dari API: $e');
    }

    // Ambil pesan dari lokal
    List<Message> localMessages = await LocalChatService.getMessages(userId);

    // Ambil pesan offline
    List<Message> offlineMessages = await LocalChatService.getOfflineMessages(
      userId,
    );

    // Gabungkan pesan dan hapus duplikasi
    List<Message> allMessages = [
      ...apiMessages,
      ...localMessages,
      ...offlineMessages,
    ];

    // Hapus duplikasi menggunakan fungsi helper yang lebih ketat
    List<Message> uniqueMessages = _removeDuplicateMessages(allMessages);

    // Urutkan berdasarkan timestamp
    uniqueMessages.sort(
      (a, b) =>
          DateTime.parse(a.timestamp!).compareTo(DateTime.parse(b.timestamp!)),
    );

    return uniqueMessages;
  }

  // Fungsi untuk mendapatkan ID pengguna saat ini dari SharedPreferences
  static Future<int?> getCurrentUserId() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userJson =
          prefs.getString('user_data') ?? prefs.getString('user');

      if (userJson != null) {
        final userData = json.decode(userJson);
        return userData['id'] ?? userData['user_id'];
      }
      return null;
    } catch (e) {
      debugPrint('Error getting current user ID: $e');
      return null;
    }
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
  static void removeStatusUpdateListener(
    Function(Map<String, dynamic>) listener,
  ) {
    WebSocketService.removeStatusUpdateListener(listener);
  }

  // Callback untuk notifikasi koneksi WebSocket
  static Function()? _onWebSocketConnected;

  // Method untuk mengatur callback saat WebSocket terhubung
  static void setWebSocketConnectedCallback(Function() callback) {
    _onWebSocketConnected = callback;
  }

  // Method untuk menghapus callback
  static void clearWebSocketConnectedCallback() {
    _onWebSocketConnected = null;
  }

  // Method untuk menghubungkan WebSocket setelah login
  static Future<void> connectWebSocket() async {
    await WebSocketService.connect();

    // Jika terkoneksi, kirim pesan offline yang tertunda
    if (isConnected) {
      await sendOfflineMessages();

      // Panggil callback jika WebSocket terhubung
      _onWebSocketConnected?.call();
    }
  }

  // Method untuk mengupdate status online pengguna
  static Future<void> updateUserOnlineStatus(bool isOnline) async {
    await MessageService.updateUserOnlineStatus(isOnline);
  }

  // Fungsi baru untuk mengelola konsultasi - mulai konsultasi
  static Future<consultation_model.Consultation> startConsultation(
    int patientId,
  ) async {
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
        body: json.encode({'patient_id': patientId}),
      );

      if (response.statusCode == 201) {
        final consultation = consultation_model.Consultation.fromJson(
          json.decode(response.body)['data'],
        );

        // Simpan sesi konsultasi ke local storage
        if (consultation.consultationId != null) {
          await ConsultationSessionService.openConsultationSession(
            consultation.consultationId!,
            patientId,
            'Patient', // Helper to get name would be better, but ID is critical
          );
        }

        return consultation;
      } else {
        throw Exception(
          'Failed to start consultation: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error starting consultation: $e');
      rethrow;
    }
  }

  // Fungsi baru untuk mengakhiri konsultasi
  static Future<consultation_model.Consultation> endConsultation(
    int consultationId,
  ) async {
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
        // Hapus sesi konsultasi dari local storage
        await ConsultationSessionService.closeConsultationSession();

        return consultation_model.Consultation.fromJson(
          json.decode(response.body)['data'],
        );
      } else {
        throw Exception(
          'Failed to end consultation: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error ending consultation: $e');
      rethrow;
    }
  }

  // Fungsi baru untuk mendapatkan konsultasi aktif
  static Future<List<consultation_model.Consultation>>
  getActiveConsultations() async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa mengambil konsultasi aktif');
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
        return data
            .map((json) => consultation_model.Consultation.fromJson(json))
            .toList();
      } else {
        debugPrint(
          'Gagal mengambil konsultasi aktif: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Error mengambil konsultasi aktif: $e');
      return [];
    }
  }

  // Fungsi untuk mendapatkan konsultasi yang telah diakhiri dengan penanganan role
  static Future<List<consultation_model.Consultation>>
  getEndedConsultations() async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint(
        'Tidak ada token auth, tidak bisa mengambil konsultasi yang diakhiri',
      );
      return [];
    }

    try {
      // Ambil informasi role pengguna untuk menentukan endpoint yang tepat
      final userInfoResponse = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/user'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      String userRole = '';
      String endpoint =
          '${ApiConstants.BASE_URL}/consultations/ended'; // Default endpoint

      if (userInfoResponse.statusCode == 200) {
        final userInfo = json.decode(userInfoResponse.body)['data'];

        // Ambil role dengan pendekatan yang lebih fleksibel untuk menangani berbagai struktur data
        final roleData =
            userInfo['role'] ?? userInfo['user_role'] ?? userInfo['role_name'];

        if (roleData != null) {
          if (roleData is String) {
            // Jika role adalah string, langsung gunakan
            userRole = roleData.toLowerCase();
          } else if (roleData is int) {
            // Jika role adalah integer, ambil dari field lain
            userRole =
                (userInfo['role_name'] ??
                        userInfo['name'] ??
                        userInfo['user_type'] ??
                        userInfo['user'] ??
                        'unknown')
                    .toString()
                    .toLowerCase();
          } else if (roleData is Map<String, dynamic>) {
            // Jika role adalah objek, ambil role_name dari dalamnya
            userRole =
                (roleData['role_name'] ??
                        roleData['name'] ??
                        roleData['role_name'] ??
                        '')
                    .toString()
                    .toLowerCase();
          } else {
            userRole = roleData.toString().toLowerCase();
          }
        } else {
          // Jika tidak ada informasi role, coba ambil langsung dari user info
          userRole =
              (userInfo['role_name'] ??
                      userInfo['role']?.toString() ??
                      userInfo['name'] ??
                      'unknown')
                  .toLowerCase();
        }

        // Pastikan kita hanya mengambil bagian pertama jika role memiliki informasi tambahan
        userRole = userRole.split(' ')[0].toLowerCase();

        // Pilih endpoint berdasarkan role pengguna
        endpoint =
            userRole.contains('pasien') ||
                userRole.contains('patient') ||
                userRole.contains('patient')
            ? '${ApiConstants.BASE_URL}/consultations/patient/ended'
            : '${ApiConstants.BASE_URL}/consultations/ended';
      }

      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      // Handle fallback jika endpoint gagal karena hak akses (403)
      if (response.statusCode == 403) {
        debugPrint(
          'Gagal mengakses endpoint berdasarkan role: $endpoint, mencoba fallback...',
        );

        // Coba endpoint yang berlawanan
        String alternateEndpoint = endpoint.contains('patient/ended')
            ? '${ApiConstants.BASE_URL}/consultations/ended'
            : '${ApiConstants.BASE_URL}/consultations/patient/ended';

        debugPrint('Mencoba alternate endpoint: $alternateEndpoint');
        final alternateResponse = await http.get(
          Uri.parse(alternateEndpoint),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        );

        if (alternateResponse.statusCode == 200) {
          final List<dynamic> data = json.decode(
            alternateResponse.body,
          )['data'];
          return data
              .map((json) => consultation_model.Consultation.fromJson(json))
              .toList();
        } else {
          debugPrint(
            'Gagal mengambil konsultasi: ${alternateResponse.statusCode} - ${alternateResponse.body}',
          );
          return [];
        }
      }

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data
            .map((json) => consultation_model.Consultation.fromJson(json))
            .toList();
      } else {
        debugPrint(
          'Gagal mengambil konsultasi yang diakhiri: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Error mengambil konsultasi yang diakhiri: $e');
      return [];
    }
  }

  // Fungsi untuk memeriksa apakah ada konsultasi aktif dengan dokter tertentu
  static Future<bool> hasActiveConsultationWithDoctor(int doctorId) async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint('Tidak ada token auth, tidak bisa memeriksa konsultasi aktif');
      return false;
    }

    try {
      // Try both patient and doctor consultation endpoints since the API might have different access patterns
      // First try patient-specific endpoint (more likely for patients)
      var response = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/patient'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      // If that doesn't work, try the generic active consultations endpoint
      if (response.statusCode != 200) {
        response = await http.get(
          Uri.parse('${ApiConstants.BASE_URL}/consultations/active'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        );
      }

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        final consultations = data
            .map((json) => consultation_model.Consultation.fromJson(json))
            .toList();

        // Cari apakah ada konsultasi aktif dengan dokter ini
        for (consultation_model.Consultation consultation in consultations) {
          if ((consultation.doctorId == doctorId ||
                  (consultation.doctor?.userId == doctorId) ||
                  (consultation.doctor?.user?.id == doctorId)) &&
              consultation.status == 'open') {
            return true;
          }
        }

        return false;
      } else {
        debugPrint(
          'Gagal mengambil konsultasi aktif: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      debugPrint('Error mengambil konsultasi aktif: $e');
      return false;
    }
  }

  // Fungsi untuk membuat konsultasi baru dengan dokter tertentu
  static Future<consultation_model.Consultation> createConsultationWithDoctor(
    int doctorId,
  ) async {
    final String? token = await _getToken();
    if (token == null) {
      throw Exception('No auth token available');
    }

    // Ambil ID pengguna saat ini
    int? currentUserId = await _getCurrentUserId();
    if (currentUserId == null) {
      throw Exception(
        'Cannot create consultation: unable to get current user ID',
      );
    }

    // Ambil doctor_id yang valid dari tabel doctors
    int? actualDoctorId = await _getDoctorIdByUserId(doctorId);

    // Jika kita tidak bisa mendapatkan doctor_id yang valid, coba gunakan id yang diberikan
    // Tapi dengan pengecekan tambahan bahwa ini mungkin bukan user_id tapi doctor_id
    int targetDoctorId = actualDoctorId ?? doctorId;

    try {
      debugPrint(
        'Attempting to create consultation with doctor ID: $targetDoctorId (original: $doctorId)',
      );

      final response = await http.post(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/start-new'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'doctor_id': targetDoctorId}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint(
          'Consultation created successfully with doctor ID: $targetDoctorId',
        );
        final consultation = consultation_model.Consultation.fromJson(
          json.decode(response.body)['data'],
        );

        // Simpan sesi konsultasi ke local storage
        if (consultation.consultationId != null) {
          await ConsultationSessionService.openConsultationSession(
            consultation.consultationId!,
            targetDoctorId,
            'Doctor',
          );
        }

        return consultation;
      } else {
        throw Exception(
          'Failed to create consultation: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint(
        'Error creating consultation with doctor ID: $targetDoctorId (original: $doctorId), error: $e',
      );

      // Coba sekali lagi langsung dengan doctorId aslinya (mungkin user_id langsung diterima)
      debugPrint(
        'Retrying consultation creation with original doctor ID: $doctorId',
      );
      try {
        final retryResponse = await http.post(
          Uri.parse('${ApiConstants.BASE_URL}/consultations/start-new'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: json.encode({'doctor_id': doctorId}),
        );

        if (retryResponse.statusCode == 200 ||
            retryResponse.statusCode == 201) {
          debugPrint(
            'Consultation created successfully with original doctor ID: $doctorId',
          );
          return consultation_model.Consultation.fromJson(
            json.decode(retryResponse.body)['data'],
          );
        } else {
          throw Exception(
            'Failed to create consultation on retry: ${retryResponse.statusCode} - ${retryResponse.body}',
          );
        }
      } catch (retryError) {
        debugPrint(
          'Retry failed to create consultation with doctor ID: $doctorId, error: $retryError',
        );

        // Jika tetap gagal, gunakan error asli
        rethrow;
      }
    }
  }

  // Fungsi pembantu untuk mendapatkan patient_id berdasarkan user_id
  static Future<int?> _getPatientIdByUserId(int userId) async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint('No auth token available for getting patient ID');
      return null;
    }

    try {
      // Coba ambil semua pasien
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.BASE_URL}/messages/users-by-role?role=pasien',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> patients = json.decode(response.body)['data'];

        // Cari pasien dengan user_id yang cocok
        for (var patient in patients) {
          if ((patient['id'] ?? patient['user_id']) == userId) {
            // Jika pasien memiliki field patient_id, gunakan itu
            if (patient.containsKey('patient') && patient['patient'] != null) {
              // Jika ada nested object 'patient', ambil id-nya
              final patientObj = patient['patient'] as Map<String, dynamic>;
              if (patientObj.containsKey('patient_id')) {
                return patientObj['patient_id'];
              }
              if (patientObj.containsKey('id')) {
                return patientObj['id'];
              }
            }
            // Jika tidak ada nested object, coba ambil dari root object
            if (patient.containsKey('patient_id')) {
              return patient['patient_id'];
            }
            if (patient.containsKey('id')) {
              return patient['id'];
            }
          }
        }

        debugPrint('Patient not found for user_id: $userId');
        return null;
      } else {
        debugPrint(
          'Failed to fetch patients: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Error getting patient ID by user ID: $e');
      return null;
    }
  }

  // Fungsi untuk mendapatkan konsultasi aktif dengan pasien berdasarkan user_id
  static Future<consultation_model.Consultation?>
  getActiveConsultationWithPatientByUserId(int userId) async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint('No auth token available for getting active consultation');
      return null;
    }

    try {
      // Ambil patient_id berdasarkan user_id
      int? patientId = await _getPatientIdByUserId(userId);
      if (patientId == null) {
        debugPrint('Could not find patient ID for user ID: $userId');
        return null;
      }

      // Ambil semua konsultasi aktif untuk dokter
      final response = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/active'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> consultations = json.decode(response.body)['data'];

        // Cari konsultasi aktif dengan pasien tertentu
        for (var consultation in consultations) {
          final consultationObj = consultation_model.Consultation.fromJson(
            consultation,
          );
          if (consultationObj.patientId == patientId &&
              consultationObj.status == 'open') {
            return consultationObj;
          }
        }

        debugPrint(
          'No active consultation found with patient (user ID: $userId, patient ID: $patientId)',
        );
        return null;
      } else {
        debugPrint(
          'Failed to get active consultations: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint(
        'Error getting active consultation with patient user ID: $userId, error: $e',
      );
      return null;
    }
  }

  // Fungsi untuk mendapatkan konsultasi aktif dengan pasien tertentu (menggunakan patient_id langsung)
  static Future<consultation_model.Consultation?>
  getActiveConsultationWithPatient(int patientId) async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint('No auth token available for getting active consultation');
      return null;
    }

    try {
      // Ambil semua konsultasi aktif untuk dokter
      final response = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/consultations/active'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> consultations = json.decode(response.body)['data'];

        // Cari konsultasi aktif dengan pasien tertentu
        for (var consultation in consultations) {
          final consultationObj = consultation_model.Consultation.fromJson(
            consultation,
          );
          if (consultationObj.patientId == patientId &&
              consultationObj.status == 'open') {
            return consultationObj;
          }
        }

        debugPrint('No active consultation found with patient ID: $patientId');
        return null;
      } else {
        debugPrint(
          'Failed to get active consultations: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint(
        'Error getting active consultation with patient ID: $patientId, error: $e',
      );
      return null;
    }
  }

  // Fungsi untuk mengecek apakah konsultasi dengan pasien tertentu masih aktif
  static Future<bool> isConsultationActiveWithPatient(int userId) async {
    final consultation = await getActiveConsultationWithPatientByUserId(userId);
    return consultation != null;
  }

  // Fungsi untuk mengakhiri konsultasi dengan pasien tertentu
  static Future<consultation_model.Consultation?> endConsultationWithPatient(
    int userId,
  ) async {
    // Dapatkan konsultasi aktif dengan pasien
    final consultation = await getActiveConsultationWithPatientByUserId(userId);

    if (consultation == null) {
      debugPrint('No active consultation found with user ID: $userId to end');
      return null;
    }

    // Akhiri konsultasi - menggunakan fungsi yang sudah ada
    try {
      final result = await endConsultation(consultation.consultationId!);
      debugPrint('Successfully ended consultation with user ID: $userId');
      return result;
    } catch (e) {
      debugPrint('Failed to end consultation with user ID: $userId');
      rethrow;
    }
  }

  // Fungsi pembantu untuk mengambil token
  static Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token') ?? prefs.getString('auth_token');
  }

  // Fungsi pembantu untuk mendapatkan ID pengguna saat ini
  static Future<int?> _getCurrentUserId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // Prioritaskan 'user_data' (konsisten dengan AuthService), fallback ke 'user' (legacy)
    String? userJson = prefs.getString('user_data') ?? prefs.getString('user');

    if (userJson != null) {
      try {
        final userData = json.decode(userJson);
        return userData['id'] ?? userData['user_id'];
      } catch (e) {
        debugPrint('Error parsing user data: $e');
        return null;
      }
    } else {
      // Jika tidak ada info user di shared preferences, ambil dari API
      final token = await _getToken();
      if (token != null) {
        try {
          final response = await http.get(
            Uri.parse('${ApiConstants.BASE_URL}/user'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          );

          if (response.statusCode == 200) {
            final userData = json.decode(response.body)['data'];
            int? userId = userData['id'] ?? userData['user_id'];
            // Simpan ke shared preferences dengan key 'user_data' agar konsisten dengan AuthService
            // dan bisa dihapus dengan benar saat logout
            await prefs.setString('user_data', json.encode(userData));

            // Hapus key 'user' legacy jika ada untuk membersihkan sampah
            if (prefs.containsKey('user')) {
              await prefs.remove('user');
            }

            return userId;
          }
        } catch (e) {
          debugPrint('Error getting current user ID: $e');
        }
      }
    }

    return null;
  }

  // Fungsi pembantu untuk mendapatkan doctor_id berdasarkan user_id
  static Future<int?> _getDoctorIdByUserId(int userId) async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint('No auth token available for getting doctor ID');
      return null;
    }

    try {
      // Coba ambil informasi dokter berdasarkan user_id dari endpoint dokter
      final doctorsResponse = await http.get(
        Uri.parse('${ApiConstants.BASE_URL}/messages/doctors'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (doctorsResponse.statusCode == 200) {
        final List<dynamic> doctors = json.decode(doctorsResponse.body)['data'];

        // Cari dokter dengan user_id yang cocok
        for (var doctor in doctors) {
          if ((doctor['id'] ?? doctor['user_id']) == userId) {
            // Cek apakah dokter memiliki nested object 'doctor' dengan doctor_id
            if (doctor.containsKey('doctor') && doctor['doctor'] != null) {
              final doctorObj = doctor['doctor'] as Map<String, dynamic>?;
              if (doctorObj != null) {
                if (doctorObj.containsKey('doctor_id')) {
                  return doctorObj['doctor_id'];
                }
                if (doctorObj.containsKey('id')) {
                  return doctorObj['id'];
                }
              }
            }
            // Cek field direct di object dokter
            if (doctor.containsKey('doctor_id')) {
              return doctor['doctor_id'];
            }
            if (doctor.containsKey('id')) {
              return doctor['id'];
            }
          }
        }
      }

      debugPrint(
        'Doctor not found for user_id: $userId, returning userId as fallback',
      );
      // Jika tidak ditemukan, kembalikan userId sebagai fallback (mungkin itu memang doctor_id)
      return userId;
    } catch (e) {
      debugPrint(
        'Error getting doctor ID by user ID: $e, using userId as fallback',
      );
      // Jika terjadi error, kembalikan userId sebagai fallback
      return userId;
    }
  }

  // Fungsi untuk mendapatkan semua konsultasi dengan user tertentu
  static Future<List<consultation_model.Consultation>> getUserConsultations(
    int userId,
  ) async {
    final String? token = await _getToken();
    if (token == null) {
      throw Exception('No auth token available');
    }

    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.BASE_URL}/messages/user-consultations/$userId',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> consultations = data['data'];
          return consultations
              .map((json) => consultation_model.Consultation.fromJson(json))
              .toList();
        } else {
          debugPrint('Failed to get user consultations: ${data['message']}');
          return [];
        }
      } else {
        debugPrint(
          'Failed to get user consultations: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Error getting user consultations: $e');
      return [];
    }
  }

  // Fungsi untuk mendapatkan pesan berdasarkan ID konsultasi
  static Future<List<Message>> getMessagesByConsultation(
    int consultationId,
  ) async {
    final String? token = await _getToken();
    if (token == null) {
      debugPrint(
        'Tidak ada token auth, tidak bisa mengambil pesan berdasarkan konsultasi',
      );
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.BASE_URL}/messages/consultation/$consultationId',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> messagesData = data['data'];
          return messagesData.map((json) => Message.fromJson(json)).toList();
        } else {
          debugPrint(
            'Failed to get messages by consultation: ${data['message']}',
          );
          return [];
        }
      } else {
        debugPrint(
          'Failed to get messages by consultation: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Error getting messages by consultation: $e');
      return [];
    }
  }

  // Fungsi untuk mendapatkan riwayat konsultasi lengkap dengan user tertentu
  static Future<List<dynamic>> getConsultationHistoryWithUser(
    int userId,
  ) async {
    final String? token = await _getToken();
    if (token == null) {
      throw Exception('No auth token available');
    }

    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.BASE_URL}/messages/consultation-history/$userId',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data']; // Return raw data since it contains consultation objects with messages
        } else {
          debugPrint('Failed to get consultation history: ${data['message']}');
          return [];
        }
      } else {
        debugPrint(
          'Failed to get consultation history: ${response.statusCode} - ${response.body}',
        );
        return [];
      }
    } catch (e) {
      debugPrint('Error getting consultation history: $e');
      return [];
    }
  }

  // Fungsi untuk menghapus duplikasi pesan
  static List<Message> _removeDuplicateMessages(List<Message> messages) {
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
  }

  // Fungsi publik untuk menghapus duplikasi pesan (karena fungsi di atas bersifat private)
  static List<Message> removeDuplicateMessages(List<Message> messages) {
    return _removeDuplicateMessages(messages);
  }

  // Fungsi untuk menyinkronkan pesan dari WebSocket ke dalam daftar pesan lokal
  // Ini untuk mencegah duplikasi saat pesan dari WebSocket juga muncul dari API
  static List<Message> synchronizeWebSocketMessages(
    List<Message> existingMessages,
    Message newWebSocketMessage,
  ) {
    // Cek apakah pesan baru dari WebSocket sudah ada di daftar existingMessages
    int existingIndex = -1;
    for (int i = 0; i < existingMessages.length; i++) {
      Message existing = existingMessages[i];

      // Bandingkan berdasarkan ID jika tersedia
      if (newWebSocketMessage.id != null &&
          existing.id != null &&
          existing.id == newWebSocketMessage.id) {
        existingIndex = i;
        break;
      }

      // Atau bandingkan berdasarkan kombinasi timestamp, senderId, receiverId, dan message
      if (existing.timestamp == newWebSocketMessage.timestamp &&
          existing.senderId == newWebSocketMessage.senderId &&
          existing.receiverId == newWebSocketMessage.receiverId &&
          existing.message == newWebSocketMessage.message) {
        existingIndex = i;
        break;
      }
    }

    if (existingIndex != -1) {
      // Jika pesan sudah ada, perbarui informasi yang mungkin lebih baru (misalnya status, ID dari server)
      Message updatedMessage = existingMessages[existingIndex].copyWith(
        id: newWebSocketMessage.id ?? existingMessages[existingIndex].id,
        status:
            newWebSocketMessage.status ??
            existingMessages[existingIndex].status,
        isRead:
            newWebSocketMessage.isRead ??
            existingMessages[existingIndex].isRead,
      );

      // Ganti pesan lama dengan pesan yang diperbarui
      existingMessages[existingIndex] = updatedMessage;
    } else {
      // Jika pesan belum ada, tambahkan ke daftar
      existingMessages.add(newWebSocketMessage);
    }

    // Urutkan pesan berdasarkan timestamp
    existingMessages.sort((a, b) {
      DateTime timeA = DateTime.parse(
        a.timestamp ?? DateTime.now().toIso8601String(),
      );
      DateTime timeB = DateTime.parse(
        b.timestamp ?? DateTime.now().toIso8601String(),
      );
      return timeA.compareTo(timeB);
    });

    return existingMessages;
  }

  // Fungsi untuk mengecek apakah pesan sudah ada di daftar
  static bool messageExists(
    List<Message> existingMessages,
    Message newMessage,
  ) {
    for (Message existing in existingMessages) {
      // Bandingkan berdasarkan ID jika tersedia
      if (newMessage.id != null &&
          existing.id != null &&
          existing.id == newMessage.id) {
        return true;
      }

      // Atau bandingkan berdasarkan kombinasi timestamp, senderId, receiverId, dan message
      if (existing.timestamp == newMessage.timestamp &&
          existing.senderId == newMessage.senderId &&
          existing.receiverId == newMessage.receiverId &&
          existing.message == newMessage.message) {
        return true;
      }
    }
    return false;
  }

  // Fungsi untuk mengecek apakah pesan WebSocket sudah diterima sebelumnya
  static bool isWebSocketMessageReceived(int userId, Message message) {
    String messageKey =
        message.id?.toString() ??
        '${message.message}_${message.timestamp}_${message.senderId}_${message.receiverId}';

    if (!_receivedWebSocketMessagesCache.containsKey(userId)) {
      _receivedWebSocketMessagesCache[userId] = <String>{};
    }

    return _receivedWebSocketMessagesCache[userId]!.contains(messageKey);
  }

  // Fungsi untuk menandai pesan WebSocket sebagai sudah diterima
  static void markWebSocketMessageReceived(int userId, Message message) {
    String messageKey =
        message.id?.toString() ??
        '${message.message}_${message.timestamp}_${message.senderId}_${message.receiverId}';

    if (!_receivedWebSocketMessagesCache.containsKey(userId)) {
      _receivedWebSocketMessagesCache[userId] = <String>{};
    }

    _receivedWebSocketMessagesCache[userId]!.add(messageKey);
  }

  // Fungsi untuk membersihkan cache pesan WebSocket untuk user tertentu
  static void clearWebSocketMessageCache(int userId) {
    _receivedWebSocketMessagesCache.remove(userId);
  }

  // Fungsi untuk membersihkan semua cache pesan WebSocket
  static void clearAllWebSocketMessageCaches() {
    _receivedWebSocketMessagesCache.clear();
  }

  // Fungsi untuk membersihkan pesan lokal untuk user tertentu (untuk membuat sesi baru yang bersih)
  static Future<void> clearLocalMessagesForUser(int userId) async {
    await LocalChatService.clearChatHistory(userId);
  }

  // Fungsi untuk menandai pesan dari user tertentu sebagai sudah dibaca
  static void markMessagesAsReadForUser(int userId) {
    NotificationTrackerService().markAsRead(userId);
  }

  // Fungsi untuk mendapatkan jumlah total pesan belum dibaca
  static int getUnreadMessageCount() {
    return NotificationTrackerService().hasUnreadConsultations
        ? 1
        : 0; // Simplified - returns 1 if any unread messages exist
  }

  // Fungsi untuk mendapatkan jumlah pesan belum dibaca untuk user tertentu
  static int getUnreadCountForUser(int userId) {
    return NotificationTrackerService().getUnreadCount(userId);
  }
}
