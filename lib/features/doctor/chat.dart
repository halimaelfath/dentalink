import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'resep.dart'; // Impor file resep Anda
import 'confirmation_end.dart'; // Import the confirmation file

// --- WIDGET UTAMA HALAMAN CHAT (DOKTER) ---
class ChatScreen extends StatefulWidget {
  final int? doctorId; // NOTE: For doctor view, this is the PATIENT's ID that doctor is chatting with
  final String? doctorName; // NOTE: For doctor view, this is the PATIENT's name

  const ChatScreen({super.key, this.doctorId, this.doctorName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  int? _currentUserId; // Doctor's ID
  bool _isLoading = true;
  bool _isSessionEnded = false; // Track if session has ended

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // Cek apakah doctorId ada - jika tidak ada, tampilkan error
    if (widget.doctorId == null) {
      print('Error: doctorId (patient ID) is null, cannot start chat session');
      setState(() {
        _isLoading = false;
      });
      // Tidak lanjutkan inisialisasi
      return;
    }

    // Mendapatkan ID pengguna saat ini (dokter)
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

    // Pastikan WebSocket terkoneksi
    try {
      await ChatService.connectWebSocket();
      print('WebSocket connected successfully for doctor');
    } catch (e) {
      print('Failed to connect WebSocket for doctor: $e');
    }

    // Buka sesi chat dengan pasien (widget.doctorId sebenarnya adalah ID pasien)
    try {
      await ChatService.openChatSession(widget.doctorId!, widget.doctorName ?? 'Unknown');
      print('Chat session opened with patient ID: ${widget.doctorId}');
    } catch (e) {
      print('Failed to open chat session: $e');
    }

    // Mendapatkan riwayat pesan
    try {
      final messages = await ChatService.getCombinedMessages(widget.doctorId!); // widget.doctorId adalah ID pasien
      setState(() {
        _messages = messages;
        _isLoading = false;
      });
    } catch (e) {
      print('Gagal memuat pesan: $e');
      setState(() {
        _isLoading = false;
      });
    }

    // Mendengarkan pesan real-time dengan pendekatan listener
    ChatService.addMessageListener(_handleNewMessage);
  }

  void _handleNewMessage(Map<String, dynamic> messageData) async {
    try {
      final senderId = messageData['sender_id'];
      final receiverId = messageData['receiver_id'];
      final content = messageData['message'];
      final type = messageData['type'] ?? 'text';
      final timestampStr = messageData['timestamp'];

      // Pastikan _currentUserId sudah diinisialisasi
      if (_currentUserId == null) {
        print('_currentUserId belum diinisialisasi');
        return;
      }

      // Hanya proses pesan jika itu dari pasien yang sedang diajak chat (dan bukan dari pengguna saat ini)
      // Atau pesan dikirim ke pengguna saat ini (tapi dari pasien)
      final isFromPatient = widget.doctorId != null && senderId == widget.doctorId;
      final isToCurrentUser = receiverId == _currentUserId;

      if (isFromPatient && isToCurrentUser) {
        // Ini adalah pesan dari pasien ke dokter, tambahkan ke UI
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

        // Cek apakah pesan ini sudah ada di daftar (untuk mencegah duplikasi)
        bool messageExists = _messages.any((msg) =>
          msg.id != null && messageData['id'] != null && msg.id == messageData['id'] ||
          (msg.message == content && msg.timestamp == timestampStr)
        );

        if (!messageExists) {
          if (mounted && !_isSessionEnded) {
            setState(() {
              _messages.add(receivedMessage);
            });
          }

          // Simpan pesan ke lokal
          await ChatService.saveLocalMessage(widget.doctorId!, receivedMessage);
        }
      } else if (senderId == _currentUserId && receiverId == widget.doctorId) {
        // Ini adalah pesan yang dikirim dari dokter ke pasien dan di-echo oleh server WebSocket
        // Di sini kita bisa memperbarui status pesan lokal yang sudah dikirim sebelumnya
        final sentMessageId = messageData['id'];
        final messageIndex = _messages.indexWhere((msg) =>
          msg.senderId == _currentUserId &&
          msg.receiverId == widget.doctorId &&
          msg.message == content &&
          msg.status != 'sent' // Hanya update jika belum dalam status 'sent'
        );

        if (messageIndex != -1 && mounted && !_isSessionEnded) {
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

  @override
  void dispose() {
    // Hapus listener saat screen di dispose
    ChatService.removeMessageListener(_handleNewMessage);
    _textController.dispose();
    _scrollController.dispose();

    // Jangan putuskan koneksi WebSocket saat pindah screen
    // Koneksi WebSocket akan putus saat logout atau aplikasi benar-benar ditutup
    // ChatService.disconnect();

    // Tutup sesi chat saat screen dispose
    ChatService.closeChatSession();

    super.dispose();
  }

  // Fungsi untuk menangani pengiriman pesan - sekarang hanya fokus ke WebSocket
  Future<void> _handleSendMessage() async {
    if (_textController.text.trim().isEmpty || widget.doctorId == null || _isSessionEnded || _currentUserId == null) return;

    final text = _textController.text.trim();
    _textController.clear();

    // Buat pesan lokal untuk ditampilkan di UI sementara
    final localMessage = Message(
      senderId: _currentUserId, // Dokter mengirim pesan
      receiverId: widget.doctorId, // Ke pasien (widget.doctorId sebenarnya adalah ID pasien saat ini)
      message: text,
      type: 'text',
      timestamp: DateTime.now().toIso8601String(),
      isRead: false,
      status: 'sending', // Tandai sedang dikirim
    );

    // Tambahkan ke list dan tampilkan di UI
    if (mounted && !_isSessionEnded) {
      setState(() {
        _messages.add(localMessage);
      });
    }

    // Simpan pesan ke lokal
    if (widget.doctorId != null) {
      await ChatService.saveLocalMessage(widget.doctorId!, localMessage);
    }

    // Scroll ke pesan terbaru
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    // Kirim melalui WebSocket untuk real-time delivery dan penyimpanan otomatis
    if (ChatService.isConnected && widget.doctorId != null) {
      ChatService.sendRealTimeMessage(_currentUserId, widget.doctorId, text, 'text');

      // Update status pesan setelah dikirim melalui WebSocket
      final index = _messages.indexWhere((msg) =>
        msg.senderId == localMessage.senderId &&
        msg.timestamp == localMessage.timestamp &&
        msg.message == localMessage.message
      );
      if (index != -1 && mounted && !_isSessionEnded) {
        setState(() {
          _messages[index] = localMessage.copyWith(status: 'sent');
        });
      }
    } else if (widget.doctorId != null) {
      // Jika WebSocket tidak terhubung, simpan sebagai pesan offline
      await ChatService.saveOfflineMessage(widget.doctorId!, localMessage);
      if (mounted && !_isSessionEnded) {
        setState(() {
          _messages[_messages.length - 1] = localMessage.copyWith(status: 'offline');
        });
      }
    }

    // TIDAK MENYIMPAN KE API LAGI KARENA SUDAH DITANGANI OLEH SOCKET.IO SERVER
  }

  // Fungsi untuk menangani perubahan teks (mengetik)
  void _handleTextChange(String text) {
    // Typing indicators not implemented in server yet
  }

  // --- FUNGSI AKHIRI SESI ---
  void _endSession() {
    setState(() {
      _isSessionEnded = true;
    });
  }

  // --- FUNGSI BUILD ---

  @override
  Widget build(BuildContext context) {
    // Tampilkan error screen jika doctorId null
    if (widget.doctorId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chat Error'),
        ),
        body: const Center(
          child: Text('Tidak dapat membuka layar chat: Informasi pasien tidak lengkap'),
        ),
      );
    }

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F6F6),
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            // 1. Area List Chat
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      children: [
                        ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(10.0),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            // Cek apakah pesan ini dari dokter saat ini atau bukan
                            // Karena pesan dari WebSocket selalu dari lawan bicara,
                            // maka jika pesan memiliki isReceived: true, itu pasti bukan dari kita
                            final isFromCurrentDoctor = message.senderId == _currentUserId;
                            final isReceivedViaWebSocket = message.isReceived == true;

                            // Jika pesan diterima dari WebSocket, itu berarti dari lawan bicara (pasien)
                            final isMe = isReceivedViaWebSocket ? false : isFromCurrentDoctor;

                            return ChatBubble(
                              key: ValueKey(
                                _messages[index],
                              ), // Tambahkan key untuk performa
                              text: message.message ?? '',
                              time: message.timestamp ?? '',
                              isMe: isMe,
                              isSeen: message.isRead ?? false,
                            );
                          },
                        ),
                        // --- BANNER NOTIFIKASI SESI BERAKHIR ---
                        if (_isSessionEnded)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF3B30), // Warna Merah Background
                                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // --- ICON STACK (PUTIH, TANPA ROTASI) ---
                                  SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // 1. Icon Send (Belakang)
                                        const Icon(
                                          Icons.send,
                                          size: 24,
                                          color: Colors.white, // Putih
                                        ),
                                        // 2. Icon Silang (Depan)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFF3B30), // Samakan dengan background banner
                                              shape: BoxShape.circle,
                                              // Border merah tebal agar terlihat "memotong" icon send
                                              border: Border.all(
                                                color: const Color(0xFFFF3B30),
                                                width: 2.0,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.cancel,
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
                                    "Anda Telah Mengakhiri Sesi Konsultasi Ini",
                                    style: GoogleFonts.instrumentSans(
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
            // 2. Area Input Teks
            _buildTextComposer(),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1.0,
      scrolledUnderElevation: 1.0,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF555555), size: 24),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFE0E0E0),
            child: Icon(Icons.person, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.doctorName ?? 'Pasien',
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    // Perbaikan GoogleFonts
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2158A1),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF4DAFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Online",
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      // Perbaikan GoogleFonts
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // --- TOMBOL AKHIRI SESI ---
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: SizedBox(
              height: 32,
              child: ElevatedButton(
                onPressed: _isSessionEnded
                    ? null // Disabled jika sudah berakhir
                    : () {
                        // Panggil Popup Konfirmasi dari file confirmation_end.dart
                        showEndSessionConfirmation(context, _endSession);
                      },
                style: ElevatedButton.styleFrom(
                  // Warna Merah jika aktif, Abu-abu jika nonaktif
                  backgroundColor: _isSessionEnded ? Colors.grey : const Color(0xFFFF3B30),
                  disabledBackgroundColor: Colors.grey.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  elevation: 0,
                ),
                child: Text(
                  'Akhiri',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(height: 1.0, color: Colors.grey[300]),
      ),
    );
  }

  Widget _buildTextComposer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      color: Colors.white,
      child: Row(
        children: [
          // 'Pill' with black border
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _isSessionEnded ? Colors.grey[200] : Colors.grey[100], // Change background when session ends
                borderRadius: BorderRadius.circular(30.0),
                border: Border.all(color: Colors.black, width: 1.0),
              ),
              child: Row(
                children: [
                  // --- PERBAIKAN TOMBOL KIRIM ---
                  Expanded(
                    // 1. PASTIKAN TIDAK ADA 'const' DI SINI
                    child: TextField(
                      controller:
                          _textController, // 2. PASTIKAN CONTROLLER TERHUBUNG
                      onChanged: _isSessionEnded ? null : _handleTextChange, // Disable listener when session ends
                      enabled: !_isSessionEnded, // Disable input jika sesi berakhir
                      decoration: InputDecoration(
                        hintText: _isSessionEnded ? "Sesi berakhir" : "Tulis pesan",
                        hintStyle: TextStyle(color: Colors.grey, fontFamily: 'InstrumentSans'), // Use consistent font
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      // Opsional: Kirim pesan saat menekan Enter/Done di keyboard
                      onSubmitted: (_) => _isSessionEnded ? null : _handleSendMessage(),
                    ),
                  ),
                  // Tombol Paperclip (ikon standar)
                  IconButton(
                    icon: Icon(Icons.medical_services, color: _isSessionEnded ? Colors.grey : Colors.grey[600]),
                    onPressed: _isSessionEnded ? null : () {
                      _showAksiDokterPopup(context);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          // Tombol Kirim
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _isSessionEnded ? Colors.grey : const Color(0xFF2158A1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              onPressed: _isSessionEnded ? null : _handleSendMessage, // <-- Ini memanggil fungsi kirim
            ),
          ),
        ],
      ),
    );
  }

  // --- POPUP AlertDialog SESUAI GAMBAR TERAKHIR ---
  void _showAksiDokterPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          backgroundColor: Colors.white,
          contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context); // Tutup popup
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation1, animation2) =>
                          const PrescriptionScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
                icon: Icon(Icons.medical_services, color: Colors.white),
                label: Text(
                  "Buat Resep",
                  style: GoogleFonts.poppins(
                    // Perbaikan GoogleFonts
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4DAFFF),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- WIDGET KUSTOM UNTUK GELEMBUNG CHAT ---
// (Menggunakan struktur asli Anda + perbaikan GoogleFonts)
class ChatBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe;
  final bool isSeen;

  const ChatBubble({
    super.key,
    required this.text,
    required this.time,
    required this.isMe,
    this.isSeen = false,
  });

  @override
  Widget build(BuildContext context) {
    DateTime timestamp;
    if (time != null && time.isNotEmpty) {
      // Parse the ISO 8601 timestamp string - it should handle timezone offset (+07:00) correctly
      try {
        timestamp = DateTime.parse(time);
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

    // Format the time - DateTime.parse with timezone info should handle conversion automatically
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
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 8, top: 8),
              child: Text(
                text,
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