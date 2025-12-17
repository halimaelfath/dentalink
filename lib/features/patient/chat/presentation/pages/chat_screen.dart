import 'dart:typed_data';
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dentalink/features/patient/doctors/presentation/pages/doctor_profile_screen.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/services/notification_tracker_service.dart';
// Import halaman review dokter
import 'package:dentalink/features/patient/reviews/presentation/pages/review_doctor_screen.dart';


// --- LAYAR CHAT (PASIEN) ---
// Kita gunakan StatefulWidget untuk mengelola TextEditingController

class ChatScreen extends StatefulWidget {
  final int? doctorId; // NOTE: For patient view, this is the DOCTOR's ID that patient is chatting with
  final String? doctorName; // NOTE: For patient view, this is the DOCTOR's name
  final String doctorRole;   // Spesialis
  final String doctorAvatar; // Path asset avatar
  final bool isOnline;
  final bool sendOpeningMessage; // Flag untuk mengirim pesan pembukaan otomatis

  const ChatScreen({
    super.key,
    this.doctorId,
    this.doctorName,
    required this.doctorRole,
    required this.doctorAvatar,
    required this.isOnline,
    this.sendOpeningMessage = false, // Default ke false
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  List<Message> _messages = [];
  int? _currentUserId; // Patient's ID
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  Timer? _statusPollingTimer; // Timer for polling doctor's status
  bool _isConsultationClosed = false; // Track if consultation has been closed by doctor

  @override
  void initState() {
    super.initState();
    _initializeChat();

    // Start polling for doctor's online status every 5 seconds
    _startStatusPolling();

    // Tambahkan listener untuk update status real-time via WebSocket
    ChatService.addStatusUpdateListener(_handleStatusUpdate);

    // Jika flag sendOpeningMessage aktif, kirim pesan "Halo dok" otomatis setelah UI siap
    if (widget.sendOpeningMessage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendOpeningMessage();
      });
    }
  }

  // Fungsi untuk mengirim pesan pembukaan otomatis
  Future<void> _sendOpeningMessage() async {
    // Tambahkan pengecekan agar pesan hanya dikirim sekali
    // dan tidak mengirimkan pesan pembukaan jika konsultasi sudah ditutup
    if (!_isConsultationClosed && _currentUserId != null && widget.doctorId != null) {
      // Kirim pesan "Halo dok" otomatis
      final openingMessage = "Halo dok";

      // Buat pesan lokal untuk ditampilkan di UI sementara
      final localMessage = Message(
        senderId: _currentUserId,
        receiverId: widget.doctorId,
        message: openingMessage,
        type: 'text',
        timestamp: DateTime.now().toIso8601String(),
        isRead: false,
        status: 'sending', // Tandai sedang dikirim
      );

      // Tambahkan ke list dan tampilkan di UI
      if (mounted) {
        setState(() {
          _messages.add(localMessage);
        });
      }

      // Scroll ke pesan terbaru
      _scrollToBottom();

      // Kirim pesan melalui WebSocket
      if (ChatService.isConnected && widget.doctorId != null) {
        ChatService.sendRealTimeMessage(_currentUserId, widget.doctorId, openingMessage, 'text');

        // Update status pesan setelah dikirim melalui WebSocket
        final index = _messages.indexWhere((msg) =>
          msg.senderId == localMessage.senderId &&
          msg.timestamp == localMessage.timestamp &&
          msg.message == localMessage.message
        );
        if (index != -1 && mounted) {
          setState(() {
            _messages[index] = localMessage.copyWith(status: 'sent');
          });
        }
      } else {
        // Simpan sebagai offline message jika WebSocket tidak terhubung
        if (widget.doctorId != null) {
          await ChatService.saveOfflineMessage(widget.doctorId!, localMessage.copyWith(status: 'offline'));
          if (mounted) {
            setState(() {
              _messages[_messages.length - 1] = localMessage.copyWith(status: 'offline');
            });
          }
        }
      }
    }
  }

  // Fungsi untuk menampilkan popup rating dokter
  void _showRatingPopup() {
    showModalBottomSheet(
      context: context,
      isDismissible: false, // Mencegah pengguna menutup popup dengan swipe
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon rating
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFFE6F0FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.star_rate_rounded,
                  size: 60,
                  color: Color(0xFF2158A1),
                ),
              ),

              SizedBox(height: 24.0),

              // Judul popup
              Text(
                'Bagaimana Pengalaman\nKonsultasi Anda?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'InstrumentSans',
                  color: Colors.black,
                  height: 1.2,
                ),
              ),

              SizedBox(height: 32.0),

              // Tombol "Nilai Dokter"
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: TextButton(
                  onPressed: () async {
                    // Tutup popup dan navigasi ke halaman review dokter
                    Navigator.of(context).pop();

                    // Ambil consultationId dari session sebelum navigasi
                    int? consultationId = await ConsultationSessionService.getCurrentActiveConsultationId();

                    // Navigasi ke halaman review dokter dengan membawa informasi dokter dan konsultasi
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ReviewDokterPage(
                          doctorId: widget.doctorId,
                          doctorName: widget.doctorName,
                          doctorSpecialization: widget.doctorRole,
                          doctorAvatar: widget.doctorAvatar,
                          consultationId: consultationId,
                        ),
                      ),
                    );
                  },
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Colors.transparent),
                    shadowColor: MaterialStateProperty.all(Colors.transparent),
                    foregroundColor: MaterialStateProperty.all(Colors.white),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                    ),
                  ),
                  child: Text(
                    'Nilai Dokter',
                    style: TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Fungsi untuk navigasi ke halaman review dokter
  void _navigateToReviewScreen() {
    // Navigasi ke halaman review dokter dengan membawa informasi dokter dan konsultasi
    // Kita coba ambil ID konsultasi yang aktif saat ini dari session
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReviewDokterPage(
          doctorId: widget.doctorId,
          doctorName: widget.doctorName,
          doctorSpecialization: widget.doctorRole,
          doctorAvatar: widget.doctorAvatar,
          // Coba dapatkan consultationId dari session service
          consultationId: null, // Kita akan coba dapatkan dari session service di dalam widget
        ),
      ),
    );
  }

  void _startStatusPolling() {
    if (widget.doctorId != null) {
      _statusPollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
        await _updateDoctorStatus();
      });
    }
  }

  Future<void> _updateDoctorStatus() async {
    if (widget.doctorId == null) return;

    try {
      final doctor = await ChatService.getDoctorById(widget.doctorId!);
      if (doctor != null && mounted) {
        // Update status dokter jika berubah
        if (doctor.isOnline != widget.isOnline) {
          // Update widget state secara tidak langsung
          // Kita update field lokal untuk mencerminkan perubahan status
          setState(() {
            // Tidak bisa langsung mengubah widget, jadi kita perlu
            // mempertimbangkan pendekatan lain untuk UI
          });

          // Update AppBar untuk mencerminkan status baru
          // Dalam kasus ini, kita bisa memperbarui tampilan status
          _updateAppBarStatus(doctor.isOnline ?? false);
        }
      }
    } catch (e) {
      print('Gagal mengupdate status dokter: $e');
    }
  }

  void _updateAppBarStatus(bool newStatus) {
    // Update the UI to reflect new status
    // Since we can't directly change widget properties,
    // we need to maintain internal state
    if (mounted) {
      setState(() {
        // Update internal state to reflect new online status
        _doctorIsOnline = newStatus;
      });
    }
  }

  // Tambahkan variabel untuk menyimpan status dokter terbaru
  bool? _doctorIsOnline;

  Future<void> _initializeChat() async {
    // Cek apakah doctorId ada - jika tidak ada, tampilkan error
    if (widget.doctorId == null) {
      print('Error: doctorId is null, cannot start chat session');
      // Tidak lanjutkan inisialisasi
      return;
    }

    // Bersihkan cache pesan WebSocket untuk user ini saat membuka chat
    ChatService.clearWebSocketMessageCache(widget.doctorId!);

    // Ambil ID pengguna saat ini dari shared preferences - sesuaikan dengan auth service Anda
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString('user');
    if (userJson != null) {
      final userData = json.decode(userJson);
      _currentUserId = userData['id'];
    } else {
      // Jika tidak ada info user dari 'user', coba dari auth service atau user endpoint
      // Ambil user dari API
      try {
        final token = prefs.getString('auth_token');
        if (token != null) {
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
            _currentUserId = userData['id'];
            // Simpan ke shared preferences untuk digunakan nanti
            await prefs.setString('user', json.encode(userData));
          }
        }
      } catch (e) {
        print('Error getting user data: $e');
      }

      // Jika tetap tidak bisa mendapatkan user ID, set ke null dan tampilkan error
      if (_currentUserId == null) {
        print('Error: Tidak bisa mendapatkan ID user saat ini');
      }
    }

    // Set callback untuk membuat konsultasi saat socket terhubung
    ChatService.setWebSocketConnectedCallback(() async {
      print('WebSocket terhubung, membuat konsultasi aktif dengan dokter ${widget.doctorId}');
      try {
        await ChatService.createConsultationWithDoctor(widget.doctorId!);
        print('Konsultasi aktif berhasil dibuat melalui WebSocket connection');
      } catch (e) {
        print('Gagal membuat konsultasi saat WebSocket terhubung: $e');
      }
    });

    // Pastikan WebSocket terkoneksi
    try {
      await ChatService.connectWebSocket();
      print('WebSocket connected successfully');
    } catch (e) {
      print('Failed to connect WebSocket: $e');
    }

    // Buka sesi chat dengan dokter (widget.doctorId)
    try {
      await ChatService.openChatSession(widget.doctorId!, widget.doctorName ?? 'Unknown');
      print('Chat session opened with doctor ID: ${widget.doctorId}');
    } catch (e) {
      print('Failed to open chat session: $e');
    }

    // Buka sesi chat dengan dokter (widget.doctorId)
    try {
      await ChatService.openChatSession(widget.doctorId!, widget.doctorName ?? 'Unknown');
      print('Chat session opened with doctor ID: ${widget.doctorId}');
    } catch (e) {
      print('Failed to open chat session: $e');
    }

    // Ambil ID konsultasi aktif dari backend
    List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();
    ConsultationModel.Consultation? activeConsultation;
    for (var consultation in activeConsultations) {
      if (consultation.doctor?.user?.id == widget.doctorId) {
        activeConsultation = consultation;
        break;
      }
    }

    if (activeConsultation != null && activeConsultation.consultationId != null) {
      // Buka sesi konsultasi aktif
      await ConsultationSessionService.openConsultationSession(
        activeConsultation.consultationId!,
        widget.doctorId!,
        widget.doctorName ?? 'Unknown'
      );
      print('Consultation session opened with consultation ID: ${activeConsultation.consultationId}');

      // Ambil pesan dari konsultasi aktif
      try {
        // Ambil ID konsultasi aktif untuk mengetahui ID yang harus dicocokkan
        List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();
        ConsultationModel.Consultation? activeConsultation;
        for (var consultation in activeConsultations) {
          if (consultation.doctor?.user?.id == widget.doctorId) {
            activeConsultation = consultation;
            break;
          }
        }

        // Gunakan endpoint yang spesifik untuk konsultasi aktif
        final messages = await ChatService.getActiveConsultationMessages(widget.doctorId!); // widget.doctorId adalah ID dokter

        // Ambil juga pesan lokal untuk konsultasi aktif ini
        final localMessages = await ChatService.getLocalMessages(widget.doctorId!);

        // Gabungkan pesan dari API dan lokal, lalu urutkan
        List<Message> combinedMessages = [...messages, ...localMessages];

        // Filter pesan hanya yang memiliki consultation_id yang cocok dengan konsultasi aktif saat ini
        if (activeConsultation != null && activeConsultation.consultationId != null) {
          int activeConsultationId = activeConsultation.consultationId!;
          combinedMessages = combinedMessages.where((message) {
            // Tampilkan pesan hanya jika memiliki consultation_id yang cocok
            if (message.toJson().containsKey('consultation_id') &&
                message.toJson()['consultation_id'] != null) {
              // Jika pesan memiliki consultation_id, hanya tampilkan jika cocok
              return message.toJson()['consultation_id'] == activeConsultationId;
            } else {
              // Jika pesan tidak memiliki consultation_id, kita abaikan untuk mencegah pesan lama muncul
              return false;
            }
          }).toList();
        } else {
          // Jika tidak ada konsultasi aktif, tidak tampilkan pesan apapun
          combinedMessages = [];
        }

        combinedMessages.sort((a, b) {
          DateTime timeA = DateTime.parse(a.timestamp ?? DateTime.now().toIso8601String());
          DateTime timeB = DateTime.parse(b.timestamp ?? DateTime.now().toIso8601String());
          return timeA.compareTo(timeB);
        });

        setState(() {
          _messages = combinedMessages;
        });
      } catch (e) {
        print('Gagal memuat pesan dari konsultasi aktif: $e');
        // Fallback ke endpoint umum jika endpoint aktif gagal
        try {
          final messages = await ChatService.getCombinedMessages(widget.doctorId!); // widget.doctorId adalah ID dokter
          setState(() {
            _messages = messages;
          });
        } catch (fallbackError) {
          print('Fallback juga gagal: $fallbackError');
        }
      }
    } else {
      // Tidak ada konsultasi aktif, berarti ini adalah awal dari sesi baru
      print('No active consultation found with doctor ID: ${widget.doctorId}, starting fresh session');
      setState(() {
        _messages = []; // Kosongkan pesan karena tidak ada konsultasi aktif
      });
    }

    // Mendengarkan pesan real-time dengan pendekatan listener
    ChatService.addMessageListener(_handleNewMessage);

    // Muat riwayat pesan dari API SEKALI SAJA saat inisialisasi
    // untuk memberikan konteks pesan sebelumnya
    try {
      // Ambil ID konsultasi aktif
      List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();
      ConsultationModel.Consultation? activeConsultation;
      for (var consultation in activeConsultations) {
        if (consultation.doctor?.user?.id == widget.doctorId) {
          activeConsultation = consultation;
          break;
        }
      }

      List<Message> initialMessages = [];
      if (activeConsultation != null && activeConsultation.consultationId != null) {
        // Ambil pesan berdasarkan consultation_id
        initialMessages = await ChatService.getMessagesByConsultation(activeConsultation.consultationId!);
      } else {
        // Jika tidak ada konsultasi aktif, ambil pesan umum
        initialMessages = await ChatService.getMessages(widget.doctorId!);
      }

      // Filter dan urutkan pesan
      initialMessages = ChatService.removeDuplicateMessages(initialMessages);
      initialMessages.sort((a, b) {
        DateTime timeA = DateTime.parse(a.timestamp ?? DateTime.now().toIso8601String());
        DateTime timeB = DateTime.parse(b.timestamp ?? DateTime.now().toIso8601String());
        return timeA.compareTo(timeB);
      });

      if (mounted) {
        setState(() {
          _messages = initialMessages;
        });
      }
    } catch (e) {
      print('Gagal memuat riwayat pesan awal: $e');
      // Tetap lanjutkan dan gunakan _loadMessages untuk menampilkan pesan kosong jika perlu
    }

    // Mark messages as read when chat is opened
    if (widget.doctorId != null) {
      ChatService.markMessagesAsReadForUser(widget.doctorId!);
    }

    // Update unread message count in notification tracker
    if (widget.doctorId != null) {
      // Clear any unread notifications for this user
      NotificationTrackerService().markAsRead(widget.doctorId!);
    }
  }

  void _handleNewMessage(Map<String, dynamic> messageData) async {
    try {
      // Cek apakah ini adalah notifikasi penutupan konsultasi
      // Socket.IO server mengirimkan event 'consultation_ended' ke pasien
      String eventType = messageData['event'] ?? messageData['type'] ?? '';
      if (eventType == 'consultation_ended' ||
          (messageData.containsKey('consultation_id') &&
           messageData.containsKey('message') &&
           messageData.containsKey('doctor_name') &&
           messageData['doctor_name'] != null)) {
        // Ini adalah notifikasi bahwa konsultasi telah diakhiri oleh dokter
        setState(() {
          _isConsultationClosed = true;
        });

        // Tampilkan pesan bahwa konsultasi telah diakhiri
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(messageData['message'] ?? 'Konsultasi telah diakhiri oleh dokter'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return; // Kita tidak perlu memproses ini sebagai pesan biasa
      }

      // Ini adalah pesan biasa, bukan notifikasi konsultasi
      final senderId = messageData['sender_id'];
      final receiverId = messageData['receiver_id'];
      final content = messageData['message'];
      final type = messageData['type'] ?? 'text';
      final timestampStr = messageData['timestamp'];
      final consultationId = messageData['consultation_id'];

      // Pastikan _currentUserId sudah diinisialisasi
      if (_currentUserId == null) {
        print('_currentUserId belum diinisialisasi');
        return;
      }

      // Hanya proses pesan jika:
      // 1. Pesan datang dari dokter yang sedang diajak chat (dan bukan dari pengguna saat ini)
      // 2. Atau pesan dikirim ke pengguna saat ini (tapi dari dokter)
      bool isFromDoctor = widget.doctorId != null && senderId == widget.doctorId;
      bool isToCurrentUser = receiverId == _currentUserId;

      if (isFromDoctor && isToCurrentUser) {
        // Ini adalah pesan dari dokter ke pengguna saat ini, tambahkan ke UI
        // Parse timestamp dengan benar
        final timestamp = timestampStr != null ? DateTime.parse(timestampStr) : DateTime.now();

        // Buat pesan baru dari data yang diterima
        final receivedMessage = Message(
          id: messageData['id'],
          senderId: senderId,
          receiverId: receiverId,
          message: content,
          type: type, // Gunakan type dari data
          timestamp: timestampStr,
          isRead: messageData['is_read'],
          senderName: messageData['sender_name'] ?? messageData['sender_username'] ?? 'Unknown',
          isReceived: true, // Penting: tandai bahwa ini pesan diterima
          status: 'received', // Tandai status sebagai diterima
        );

        // Tambahkan langsung ke state tanpa pengecekan duplikat untuk sekarang
        if (mounted) {
          setState(() {
            _messages.add(receivedMessage);
          });
        }

        // Scroll ke pesan terbaru
        _scrollToBottom();
      } else if (senderId == _currentUserId && receiverId == widget.doctorId) {
        // Ini adalah pesan yang dikirim dari pengguna saat ini dan di-echo oleh server WebSocket
        // Di sini kita bisa memperbarui status pesan lokal yang sudah dikirim sebelumnya
        final sentMessageId = messageData['id'];
        final messageIndex = _messages.indexWhere((msg) =>
          msg.senderId == _currentUserId &&
          msg.receiverId == widget.doctorId &&
          msg.message == content &&
          msg.status != 'sent' // Hanya update jika belum dalam status 'sent'
        );

        if (messageIndex != -1 && mounted) {
          setState(() {
            _messages[messageIndex] = _messages[messageIndex].copyWith(
              id: sentMessageId,
              status: 'sent' // Perbarui status menjadi 'sent'
            );
          });
        }
      }
    } catch (e) {
      print('Error handling received message: $e');
    }
  }

  // Handle update status real-time dari WebSocket
  void _handleStatusUpdate(Map<String, dynamic> statusData) {
    if (mounted && widget.doctorId != null) {
      // Cek apakah ini adalah notifikasi penutupan konsultasi
      String eventType = statusData['event'] ?? statusData['type'] ?? '';
      if (eventType == 'consultation_ended' ||
          (statusData.containsKey('consultation_id') &&
           statusData.containsKey('message') &&
           statusData.containsKey('doctor_name') &&
           statusData['doctor_name'] != null)) {
        // Ini adalah notifikasi bahwa konsultasi telah diakhiri oleh dokter
        setState(() {
          _isConsultationClosed = true;
          _messages.clear(); // Bersihkan daftar pesan saat konsultasi ditutup
        });

        // Bersihkan pesan lokal untuk membuat sesi baru yang benar-benar bersih
        if (widget.doctorId != null) {
          ChatService.clearLocalMessagesForUser(widget.doctorId!);
        }

        // Tutup sesi konsultasi aktif
        ConsultationSessionService.closeConsultationSession();

        // Tambahkan konsultasi ini ke daftar konsultasi yang telah ditutup
        // Kita tidak bisa mengakses konsultasi ID langsung dari statusData,
        // jadi kita simpan berdasarkan ID dokter untuk referensi
        // Tapi ini bisa diimplementasikan lebih lengkap sesuai kebutuhan

        // Tampilkan pesan bahwa konsultasi telah diakhiri
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(statusData['message'] ?? 'Konsultasi telah diakhiri oleh dokter'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }

        // Tampilkan popup rating dokter setelah konsultasi diakhiri
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showRatingPopup();
        });

        return;  // Kita hanya menangani notifikasi konsultasi di sini
      }

      // Ini adalah update status biasa (online/offline)
      final userId = statusData['user_id'];
      final isOnline = statusData['is_online'];

      // Hanya update jika ini adalah dokter yang sedang di-chat
      if (userId == widget.doctorId) {
        // Update status dokter secara real-time
        if (_doctorIsOnline != isOnline) {
          setState(() {
            _doctorIsOnline = isOnline;
          });
        }
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // Function to upload image to server
  Future<String> _uploadImage(XFile imageFile) async {
    try {
      // Get auth token
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      if (token == null) {
        print('No auth token found');
        return '';
      }

      // Read file bytes
      List<int> fileBytes = await imageFile.readAsBytes();
      String fileName = imageFile.name;

      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.BASE_URL}/messages/upload'),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Create multipart file
      var multipartFile = http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
        contentType: MediaType('image', imageFile.mimeType?.split('/')[1] ?? 'jpeg'),
      );

      request.files.add(multipartFile);
      request.fields['receiver_id'] = widget.doctorId.toString();
      request.fields['type'] = 'image';

      var response = await request.send();
      var responseString = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        var responseData = json.decode(responseString);
        String? fileUrl = responseData['data']['file_url'] ?? responseData['file_url'];
        return fileUrl ?? '';
      } else {
        print('Upload failed: ${response.statusCode}, ${responseString}');
        return '';
      }
    } catch (e) {
      print('Error uploading image: $e');
      return '';
    }
  }

  // Helper function to get auth token - this replaces the previous sync version
  // We'll update the Image.network widget to use the async version

  // Function to download and save image to local storage
  Future<void> _downloadAndSaveImage(String imageUrl) async {
    try {
      // Get application documents directory
      final directory = await getApplicationDocumentsDirectory();
      final fileName = imageUrl.split('/').last; // Get filename from URL
      final filePath = '${directory.path}/$fileName';

      // Check if file already exists locally
      final file = File(filePath);
      if (await file.exists()) {
        // File already exists, maybe open it directly
        _openImage(filePath);
        return;
      }

      // Download image
      final response = await http.get(Uri.parse(imageUrl),
        headers: {'Authorization': 'Bearer ${await _getTokenAsync()}'});

      if (response.statusCode == 200) {
        // Write the file in local storage
        await file.writeAsBytes(response.bodyBytes);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gambar disimpan di perangkat: $fileName')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal mengunduh gambar')),
          );
        }
      }
    } catch (e) {
      print('Error downloading image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saat menyimpan gambar: $e')),
        );
      }
    }
  }

  // Helper function to get token asynchronously
  Future<String> _getTokenAsync() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  // Helper function to open saved image
  Future<void> _openImage(String filePath) async {
    // For now, just show an alert that file exists
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Gambar Tersimpan'),
          content: Text('Gambar tersimpan di: $filePath'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            )
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    // Hapus listener saat screen di dispose
    ChatService.removeMessageListener(_handleNewMessage);
    ChatService.removeStatusUpdateListener(_handleStatusUpdate); // Hapus listener status update
    _textController.dispose();
    _scrollController.dispose(); // Tambahkan dispose scroll controller

    // Cancel polling timer
    _statusPollingTimer?.cancel();

    // Hapus WebSocket connected callback
    ChatService.clearWebSocketConnectedCallback();

    // Jangan putuskan koneksi WebSocket saat pindah screen
    // Koneksi WebSocket akan putus saat logout atau aplikasi benar-benar ditutup
    // ChatService.disconnect();

    // Tutup sesi chat saat screen dispose
    ChatService.closeChatSession();

    super.dispose();
  }


  Future<void> _loadMessages() async {
    // Load messages dari state lokal saat kembali ke room chat
    // Kita tidak mengambil pesan dari API lagi, hanya menampilkan pesan yang sudah diterima via WebSocket
    try {
      // Jika konsultasi sudah berakhir, tidak perlu menampilkan pesan
      if (_isConsultationClosed) {
        if (mounted) {
          setState(() {
            _messages = [];
          });
        }
        return;
      }

      // Ambil ID konsultasi aktif untuk memfilter pesan
      List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();
      ConsultationModel.Consultation? activeConsultation;
      for (var consultation in activeConsultations) {
        if (consultation.doctor?.user?.id == widget.doctorId) {
          activeConsultation = consultation;
          break;
        }
      }

      if (mounted) {
        setState(() {
          // Gunakan pesan-pesan yang sudah ada di state, hanya filter berdasarkan konsultasi aktif
          if (activeConsultation != null) {
            // Filter pesan hanya yang sesuai dengan konsultasi aktif
            List<Message> filteredMessages = _messages.where((message) {
              // Jika pesan memiliki consultation_id, cocokkan dengan konsultasi aktif
              if (message.toJson().containsKey('consultation_id') && message.toJson()['consultation_id'] != null && activeConsultation?.consultationId != null) {
                return message.toJson()['consultation_id'] == activeConsultation!.consultationId;
              }
              // Jika pesan tidak memiliki consultation_id, tampilkan semua pesan karena mungkin dari sebelum sistem konsultasi
              return true;
            }).toList();

            _messages = ChatService.removeDuplicateMessages(filteredMessages);
          } else {
            // Jika tidak ada konsultasi aktif, tampilkan semua pesan
            _messages = ChatService.removeDuplicateMessages(_messages);
          }

          // Urutkan pesan
          _messages.sort((a, b) {
            DateTime timeA = DateTime.parse(a.timestamp ?? DateTime.now().toIso8601String());
            DateTime timeB = DateTime.parse(b.timestamp ?? DateTime.now().toIso8601String());
            return timeA.compareTo(timeB);
          });
        });
      }
    } catch (e) {
      print('Gagal memfilter pesan saat load: $e');
      if (mounted) {
        setState(() {
          // Jika terjadi error, tampilkan pesan yang ada dengan menghapus duplikat
          _messages = ChatService.removeDuplicateMessages(_messages);

          // Urutkan pesan
          _messages.sort((a, b) {
            DateTime timeA = DateTime.parse(a.timestamp ?? DateTime.now().toIso8601String());
            DateTime timeB = DateTime.parse(b.timestamp ?? DateTime.now().toIso8601String());
            return timeA.compareTo(timeB);
          });
        });
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Muat ulang pesan saat kembali ke layar ini
    // Jika ini adalah navigasi kembali setelah sebelumnya meninggalkan layar ini
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Tambahkan sedikit delay untuk memastikan UI sudah siap
      Future.delayed(Duration(milliseconds: 500), () {
        if (!_isConsultationClosed && mounted) {
          _loadMessages();
        }
      });
    });
  }

  void _handleSendText() {
    // Cek apakah konsultasi sudah ditutup
    if (_isConsultationClosed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sesi konsultasi telah ditutup oleh dokter'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    if (_textController.text.trim().isEmpty) return;

    // Use the existing WebSocket logic to send the message
    _handleSendMessage();
  }

  Future<void> _handleImageSelection() async {
    // Cek apakah konsultasi sudah ditutup
    if (_isConsultationClosed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sesi konsultasi telah ditutup oleh dokter'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        // Upload image to server first
        String imageUrl = await _uploadImage(pickedFile);

        if (imageUrl.isNotEmpty) {
          // Create a local message to show in UI
          final localMessage = Message(
            senderId: _currentUserId,
            receiverId: widget.doctorId,
            message: imageUrl, // Use the uploaded image URL
            type: 'image', // Set message type as image
            timestamp: DateTime.now().toIso8601String(),
            isRead: false,
            status: 'sending',
          );

          // Add to UI temporarily
          if (mounted) {
            setState(() {
              _messages.add(localMessage);
            });
          }

          // Scroll to bottom
          _scrollToBottom();

          // Send via WebSocket
          if (ChatService.isConnected && widget.doctorId != null) {
            ChatService.sendRealTimeMessage(_currentUserId, widget.doctorId, imageUrl, 'image');

            // Update status after sending
            final index = _messages.indexWhere((msg) =>
              msg.senderId == localMessage.senderId &&
              msg.timestamp == localMessage.timestamp &&
              msg.message == localMessage.message
            );
            if (index != -1 && mounted) {
              setState(() {
                _messages[index] = localMessage.copyWith(status: 'sent');
              });
            }
          } else if (widget.doctorId != null) {
            // Save as offline message
            await ChatService.saveOfflineMessage(widget.doctorId!, localMessage);
            if (mounted) {
              setState(() {
                _messages[_messages.length - 1] = localMessage.copyWith(status: 'offline');
              });
            }
          }
        } else {
          print("Failed to upload image");
        }
      }
    } catch (e) {
      print("Error picking or uploading image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan error screen jika doctorId null
    if (widget.doctorId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chat Error'),
        ),
        body: const Center(
          child: Text('Tidak dapat membuka layar chat: Informasi dokter tidak lengkap'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildCustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                _messages.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        controller: _scrollController, // Tambahkan controller
                        // Tidak perlu reverse karena data sudah urut
                        padding: const EdgeInsets.all(10.0),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          // Cek apakah pesan ini dari pengguna saat ini (pasien) atau bukan
                          // Karena pesan dari WebSocket selalu dari lawan bicara,
                          // maka jika pesan memiliki isReceived: true, itu pasti bukan dari kita
                          final isFromCurrentPatient = message.senderId == _currentUserId;
                          final isReceivedViaWebSocket = message.isReceived == true;

                          // Jika pesan diterima dari WebSocket, itu berarti dari lawan bicara (dokter)
                          final isMe = isReceivedViaWebSocket ? false : isFromCurrentPatient;

                          return _ChatBubble(
                            dataMessage: message,
                            isMe: isMe,
                            onImageTap: _downloadAndSaveImage,
                          );
                        },
                      ),
                // --- BANNER NOTIFIKASI SESI DITUTUP OLEH DOKTER ---
                if (_isConsultationClosed)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF9800), // Warna Oranye Background
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // --- ICON STACK (ORANGE DENGAN ICON KALIMAT DITUTUP) ---
                          SizedBox(
                            width: 30,
                            height: 30,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // 1. Icon Kalimat (Belakang)
                                const Icon(
                                  Icons.chat_bubble,
                                  size: 24,
                                  color: Colors.white, // Putih
                                ),
                                // 2. Icon Silang (Depan)
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF9800), // Samakan dengan background banner
                                      shape: BoxShape.circle,
                                      // Border orange tebal agar terlihat "memotong" icon chat
                                      border: Border.all(
                                        color: const Color(0xFFFF9800),
                                        width: 2.0,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 12,
                                      color: Colors.white, // Putih
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // ----------------------------------------

                          const SizedBox(width: 8),

                          Text(
                            "Dokter Telah Menutup Sesi Konsultasi Ini",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        "Mulai konsultasi dengan\n${widget.doctorName}", // Gunakan Nama Dokter Dinamis
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey[400]),
      ),
    );
  }

  PreferredSizeWidget _buildCustomAppBar() {
    // Gunakan status terbaru jika tersedia, jika tidak gunakan dari widget
    bool currentStatus = _doctorIsOnline ?? widget.isOnline;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      toolbarHeight: 70,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,

      // --- BAGIAN INI MEMBUNGKUS JUDUL AGAR BISA DIKLIK ---
      title: InkWell(
        onTap: () {
          // Navigasi ke Profil Dokter
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfilDokterPage(
                doctorId: widget.doctorId,
                doctorName: widget.doctorName ?? 'Dokter',
                doctorRole: widget.doctorRole,
                doctorAvatar: widget.doctorAvatar,
                isOnline: currentStatus,
                doctorSchedules: null, // Jadwal dokter akan diambil dari API di halaman profil jika null
              ),
            ),
          );
        },
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.grey,
                  backgroundImage: widget.doctorAvatar.isNotEmpty ? AssetImage(widget.doctorAvatar) : null,
                  onBackgroundImageError: widget.doctorAvatar.isNotEmpty ? (_, __) {} : null,
                  child: widget.doctorAvatar.isEmpty ? const Icon(Icons.person, color: Colors.white) : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: currentStatus ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.doctorName ?? 'Dokter',
                  style: const TextStyle(
                    color: Color(0xFF1A237E),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.doctorRole,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    bool isInputEnabled = !_isConsultationClosed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isInputEnabled ? Colors.white : Colors.grey[200], // Change background when consultation is closed
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.black, width: 1.2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      enabled: isInputEnabled, // Disable input if consultation is closed
                      decoration: InputDecoration(
                        hintText: isInputEnabled ? "Tulis pesan" : "Sesi telah ditutup",
                        hintStyle: TextStyle(color: isInputEnabled ? Colors.grey : Colors.grey[500], fontFamily: 'InstrumentSans'),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                      onSubmitted: (_) => isInputEnabled ? _handleSendText() : null,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.image_outlined, color: isInputEnabled ? Colors.grey : Colors.grey[500], size: 26),
                    onPressed: isInputEnabled ? _handleImageSelection : null,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: isInputEnabled ? _handleSendText : null,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isInputEnabled ? Color(0xFF2196F3) : Colors.grey[400], // Change color when disabled
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi untuk menangani pengiriman pesan
  Future<void> _handleSendMessage() async {
    // Cek apakah konsultasi sudah ditutup
    if (_isConsultationClosed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sesi konsultasi telah ditutup oleh dokter'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    if (_textController.text.trim().isEmpty || _currentUserId == null || widget.doctorId == null) return;

    final text = _textController.text.trim();
    _textController.clear();

    // Buat pesan lokal untuk ditampilkan di UI sementara
    final localMessage = Message(
      senderId: _currentUserId,
      receiverId: widget.doctorId,
      message: text,
      type: 'text',
      timestamp: DateTime.now().toIso8601String(),
      isRead: false,
      status: 'sending', // Tandai sedang dikirim
    );

    // Tambahkan ke list dan tampilkan di UI
    if (mounted) {
      setState(() {
        _messages.add(localMessage);
      });
    }

    // Scroll ke pesan terbaru
    _scrollToBottom();

    // Kirim pesan melalui WebSocket untuk real-time delivery dan penyimpanan ke database
    try {
      // Kirim melalui WebSocket untuk real-time delivery
      // Socket.IO server akan menyimpan pesan ke database
      if (ChatService.isConnected && widget.doctorId != null) {
        ChatService.sendRealTimeMessage(_currentUserId, widget.doctorId, text, 'text');

        // Update status pesan setelah dikirim melalui WebSocket
        final index = _messages.indexWhere((msg) =>
          msg.senderId == localMessage.senderId &&
          msg.timestamp == localMessage.timestamp &&
          msg.message == localMessage.message
        );
        if (index != -1 && mounted) {
          setState(() {
            _messages[index] = localMessage.copyWith(status: 'sent');
          });
        }
      } else {
        // Simpan sebagai offline message jika WebSocket tidak terhubung
        if (widget.doctorId != null) {
          await ChatService.saveOfflineMessage(widget.doctorId!, localMessage.copyWith(status: 'offline'));
          if (mounted) {
            setState(() {
              _messages[_messages.length - 1] = localMessage.copyWith(status: 'offline');
            });
          }
        }
      }
    } catch (e) {
      print('Gagal mengirim pesan via WebSocket: $e');

      // Simpan sebagai offline message jika ada error
      if (widget.doctorId != null) {
        await ChatService.saveOfflineMessage(widget.doctorId!, localMessage.copyWith(status: 'offline'));
        if (mounted) {
          setState(() {
            _messages[_messages.length - 1] = localMessage.copyWith(status: 'offline');
          });
        }
      }
    }
  }
}

class _ChatBubble extends StatelessWidget {
  final Message dataMessage;
  final bool isMe;
  final Function(String) onImageTap; // Callback untuk tap pada gambar

  const _ChatBubble({
    required this.dataMessage,
    required this.isMe,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final messageContent = dataMessage.message ?? '';
    final isImage = dataMessage.type == 'image';

    DateTime timestamp;
    if (dataMessage.timestamp != null && dataMessage.timestamp!.isNotEmpty) {
      // Parse the ISO 8601 timestamp string - it should handle timezone offset (+07:00) correctly
      try {
        timestamp = DateTime.parse(dataMessage.timestamp!);
        // Since the API returns time in +07:00 format, and the device is in Indonesia timezone,
        // we shouldn't need additional adjustment. The time should already be correct.
        // However, if there's still an issue, we'll skip any manual adjustment for now.
      } catch (e) {
        // Fallback to current time if parsing fails
        timestamp = DateTime.now();
      }
    } else {
      timestamp = DateTime.now();
    }

    final timeString = "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}";

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFC3E7FD) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(0),
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Periksa apakah ini adalah pesan resep
            if (dataMessage.type == 'prescription_link')
              // Tampilkan pesan link resep
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple[200]!, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.medical_services, color: Colors.purple, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Resep Baru Tersedia',
                            style: TextStyle(
                              color: Colors.purple[700],
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Dokter telah membuat resep untuk Anda. Tekan untuk melihat detail resep.',
                      style: TextStyle(
                        color: Colors.purple[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Tombol yang bisa diklik untuk membuka daftar resep
                    InkWell(
                      onTap: () {
                        // Arahkan ke halaman daftar resep
                        // Ini akan menampilkan semua resep yang dibuat untuk pasien ini
                        Navigator.pushNamed(context, '/resep');
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.purple[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.purple[300]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lihat Resep',
                              style: TextStyle(
                                color: Colors.purple[700],
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 12,
                              color: Colors.purple,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (isImage)
              GestureDetector(
                onTap: () {
                  // Callback untuk tap pada gambar
                  onImageTap(messageContent);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: 200, // Maksimal lebar gambar
                      maxHeight: 200, // Maksimal tinggi gambar
                    ),
                    child: Image.network(
                      messageContent, // URL gambar
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: 100,
                          height: 100,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 8, top: 8),
                child: Text(
                  messageContent,
                  style: const TextStyle(color: Colors.black87, fontSize: 15),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4, top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeString,
                    style: TextStyle(color: Colors.grey[600], fontSize: 11),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all, size: 14, color: Colors.blue),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}