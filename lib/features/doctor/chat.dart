import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'resep.dart'; // Impor file resep Anda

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

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // Mendapatkan ID pengguna saat ini (dokter)
    _currentUserId = 2; // Ini harus diganti sesuai dengan autentikasi dokter Anda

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
      final timestampStr = messageData['timestamp'];

      // Hanya proses pesan jika dari pasien yang sedang obrolan (senderId adalah ID pasien, bukan dokter)
      if (widget.doctorId != null && senderId == widget.doctorId) {
        // Parse timestamp dengan benar
        final timestamp = timestampStr != null ? DateTime.parse(timestampStr) : DateTime.now();

        // Buat pesan baru dari data yang diterima
        Message receivedMessage = Message(
          id: messageData['id'],
          senderId: senderId,
          receiverId: _currentUserId, // Pesan diterima oleh dokter (currentUser)
          message: content,
          type: messageData['type'] ?? 'text',
          timestamp: timestampStr,
          isRead: messageData['is_read'],
          senderName: messageData['sender_name'] ?? messageData['sender_username'] ?? 'Unknown',
          isReceived: true, // Penting: tandai bahwa ini pesan diterima
          status: 'received', // Tandai status sebagai diterima
        );

        if (mounted) {
          setState(() {
            _messages.add(receivedMessage);
          });
        }

        // Simpan pesan ke lokal
        await ChatService.saveLocalMessage(widget.doctorId!, receivedMessage);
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
    if (_textController.text.trim().isEmpty) return;

    final text = _textController.text.trim();
    _textController.clear();

    // Buat pesan sementara di awal agar bisa diakses di try dan catch
    final temporaryMessage = Message(
      senderId: _currentUserId, // Dokter mengirim pesan
      receiverId: widget.doctorId, // Ke pasien (widget.doctorId sebenarnya adalah ID pasien saat ini)
      message: text,
      type: 'text',
      timestamp: DateTime.now().toIso8601String(),
      isRead: false,
      status: 'sending', // Tandai bahwa pesan sedang dikirim
    );

    setState(() {
      _messages.add(temporaryMessage);
    });

    try {
      // Kirim pesan melalui Socket.IO untuk real-time delivery dan penyimpanan otomatis
      if (ChatService.isConnected) {
        ChatService.sendRealTimeMessage(_currentUserId, widget.doctorId, text, 'text');

        // Update status pesan setelah dikirim melalui WebSocket
        final index = _messages.indexWhere((msg) =>
          msg.senderId == temporaryMessage.senderId &&
          msg.timestamp == temporaryMessage.timestamp &&
          msg.message == temporaryMessage.message
        );
        if (index != -1) {
          setState(() {
            _messages[index] = temporaryMessage.copyWith(status: 'sent');
          });
        }
      } else {
        // Jika WebSocket tidak terhubung, simpan sebagai pesan offline
        await ChatService.saveOfflineMessage(widget.doctorId!, temporaryMessage);
        final index = _messages.indexWhere((msg) =>
          msg.senderId == temporaryMessage.senderId &&
          msg.timestamp == temporaryMessage.timestamp &&
          msg.message == temporaryMessage.message
        );
        if (index != -1) {
          setState(() {
            _messages[index] = temporaryMessage.copyWith(status: 'offline');
          });
        }
      }

      // TIDAK MENYIMPAN KE API LAGI KARENA SUDAH DITANGANI OLEH SOCKET.IO SERVER
    } catch (e) {
      print('Gagal mengirim pesan via WebSocket: $e');
      // Jika gagal, update status pesan
      final index = _messages.indexWhere((msg) =>
        msg.senderId == temporaryMessage.senderId &&
        msg.timestamp == temporaryMessage.timestamp &&
        msg.message == temporaryMessage.message
      );
      if (index != -1) {
        setState(() {
          _messages[index] = temporaryMessage.copyWith(status: 'failed');
        });
      }
    }
  }

  // Fungsi untuk menangani perubahan teks (mengetik)
  void _handleTextChange(String text) {
    // Typing indicators not implemented in server yet
  }

  // --- FUNGSI BUILD ---

  @override
  Widget build(BuildContext context) {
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
                  : ListView.builder(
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
                color: Colors.grey[100],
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
                      onChanged: _handleTextChange,
                      decoration: const InputDecoration(
                        hintText: "Tulis pesan",
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      // Opsional: Kirim pesan saat menekan Enter/Done di keyboard
                      onSubmitted: (_) => _handleSendMessage(),
                    ),
                  ),
                  // Tombol Paperclip (ikon standar)
                  IconButton(
                    icon: Icon(Icons.medical_services, color: Colors.grey[600]),
                    onPressed: () {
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
            decoration: const BoxDecoration(
              color: Color(0xFF2158A1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              onPressed: _handleSendMessage, // <-- Ini memanggil fungsi kirim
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
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFD9EFFF) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: isMe
                    ? const Radius.circular(16)
                    : const Radius.circular(0),
                bottomRight: isMe
                    ? const Radius.circular(0)
                    : const Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  spreadRadius: 1,
                  blurRadius: 1,
                ),
              ],
            ),
            child: IntrinsicWidth(
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 15.0,
                          color: Colors.black,
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                      const SizedBox(height: 5.0),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              time,
                              style: GoogleFonts.instrumentSans(
                                // Changed to Instrument Sans
                                fontSize: 11.0,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w300,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 4),
                              Icon(
                                isSeen ? Icons.done_all : Icons.done,
                                size: 14,
                                color: isSeen ? Colors.blue : Colors.grey[600],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
