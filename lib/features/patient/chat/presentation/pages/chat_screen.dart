import 'package:flutter/material.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// --- LAYAR CHAT (PASIEN) ---
// Kita gunakan StatefulWidget untuk mengelola TextEditingController
class ChatScreen extends StatefulWidget {
  final int? doctorId; // NOTE: For patient view, this is the DOCTOR's ID that patient is chatting with
  final String? doctorName; // NOTE: For patient view, this is the DOCTOR's name

  const ChatScreen({super.key, this.doctorId, this.doctorName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  List<Message> _messages = [];
  int? _currentUserId; // Patient's ID
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // Ambil ID pengguna saat ini dari shared preferences - sesuaikan dengan auth service Anda
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString('user');
    if (userJson != null) {
      final userData = json.decode(userJson);
      _currentUserId = userData['id'];
    } else {
      // Jika tidak ada info user, coba dari auth service
      _currentUserId = 1; // Default untuk testing
    }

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

    // Mendapatkan riwayat pesan (gabungan dari API, lokal, dan offline)
    try {
      final messages = await ChatService.getCombinedMessages(widget.doctorId!); // widget.doctorId adalah ID dokter
      setState(() {
        _messages = messages;
      });
    } catch (e) {
      print('Gagal memuat pesan: $e');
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

      // Hanya proses pesan jika dari pengguna yang sama dengan yang sedang obrolan
      if (widget.doctorId != null && senderId == widget.doctorId) {
        // Parse timestamp dengan benar
        final timestamp = timestampStr != null ? DateTime.parse(timestampStr) : DateTime.now();

        // Buat pesan baru dari data yang diterima
        final receivedMessage = Message(
          id: messageData['id'],
          senderId: senderId,
          receiverId: _currentUserId, // Pesan diterima oleh currentUser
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

        // Scroll ke pesan terbaru
        _scrollToBottom();
      }
    } catch (e) {
      print('Error handling received message: $e');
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

  @override
  void dispose() {
    // Hapus listener saat screen di dispose
    ChatService.removeMessageListener(_handleNewMessage);
    _textController.dispose();
    _scrollController.dispose(); // Tambahkan dispose scroll controller

    // Jangan putuskan koneksi WebSocket saat pindah screen
    // Koneksi WebSocket akan putus saat logout atau aplikasi benar-benar ditutup
    // ChatService.disconnect();

    // Tutup sesi chat saat screen dispose
    ChatService.closeChatSession();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background abu-abu muda seperti di desain
      backgroundColor: const Color(0xFFF5F5F5),

      // --- APPBAR KUSTOM (Poin 1) ---
      appBar: _buildCustomAppBar(),

      body: Column(
        children: [
          // --- AREA CHAT YANG BISA SCROLL (Poin 3) ---
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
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
                        message: message,
                        isMe: isMe,
                      );
                    },
                  ),
          ),

          // --- AREA INPUT TEKS (Poin 4) ---
          _buildTextInputArea(),
        ],
      ),
    );
  }

  // --- WIDGET UNTUK APPBAR KUSTOM ---
  PreferredSizeWidget _buildCustomAppBar() {
    return AppBar(
      elevation: 1.0,
      backgroundColor: const Color(0xFFF5F5F5), // Samakan dgn background
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black54),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      titleSpacing: 0,
      title: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/profil-dokter');
        },
        child: Row(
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
                  widget.doctorName ?? 'Dokter',
                  style: TextStyle(
                    color: Color(0xFF2158A1), // Warna biru sesuai permintaan
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontFamily:
                        'Poppins', // Gunakan font Poppins sesuai permintaan
                  ),
                ),
                // Chip "Online" - nanti bisa diupdate berdasarkan status dokter
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color(0xFF4DAFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Online',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily:
                          'InstrumentSans', // Gunakan font Instrument Sans sesuai permintaan
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        // Tombol "Review Dokter"
        TextButton(
          onPressed: () {
            Navigator.pushNamed(context, '/review');
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey, // Efek ripple
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Row(
            children: [
              Text(
                'Review Dokter',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontFamily:
                      'InstrumentSans', // Gunakan font Instrument Sans sesuai permintaan
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black87),
            ],
          ),
        ),
      ],
    );
  }

  // --- WIDGET UNTUK AREA INPUT TEKS ---
  Widget _buildTextInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      color: Colors.white, // Latar belakang area input putih
      child: SafeArea(
        child: Row(
          children: [
            // --- TextField ---
            Expanded(
              child: TextField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: 'Tulis pesan',
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5), // Warna field abu-abu
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 16.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none, // Tanpa border
                  ),
                ),
                onSubmitted: (_) => _handleSendMessage(),
              ),
            ),
            const SizedBox(width: 10),

            // --- Tombol Kirim ---
            GestureDetector(
              onTap: _handleSendMessage,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFF2158A1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi untuk menangani pengiriman pesan - sekarang hanya fokus ke WebSocket
  Future<void> _handleSendMessage() async {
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

    // Simpan pesan ke lokal
    await ChatService.saveLocalMessage(widget.doctorId!, localMessage);

    // Scroll ke pesan terbaru
    _scrollToBottom();

    // Kirim melalui WebSocket untuk real-time delivery dan penyimpanan otomatis
    if (ChatService.isConnected) {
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
      // Jika WebSocket tidak terhubung, simpan sebagai pesan offline
      await ChatService.saveOfflineMessage(widget.doctorId!, localMessage);
      if (mounted) {
        setState(() {
          _messages[_messages.length - 1] = localMessage.copyWith(status: 'offline');
        });
      }
    }

    // TIDAK MENYIMPAN KE API LAGI KARENA SUDAH DITANGANI OLEH SOCKET.IO SERVER
  }
}

// --- WIDGET UNTUK BUBBLE CHAT (Poin 2) ---
class _ChatBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _ChatBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Rata kanan jika pengirim (isMe), rata kiri jika penerima
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        constraints: BoxConstraints(
          // Atur lebar maksimum bubble
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          // Warna bubble
          color: isMe ? const Color(0xFFD0E6FF) : Colors.white,
          // --- Trik "Ekor" Bubble ---
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe
                ? const Radius.circular(16)
                : const Radius.circular(0), // Ekor di kiri bawah
            bottomRight: isMe
                ? const Radius.circular(0) // Ekor di kanan bawah
                : const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // --- Teks Pesan ---
            Text(
              message.message ?? '',
              style: const TextStyle(color: Colors.black87, fontSize: 16),
            ),
            const SizedBox(height: 4),
            // --- Waktu & Status ---
            Row(
              mainAxisSize: MainAxisSize.min, // Agar row tidak selebar bubble
              children: [
                Text(
                  message.timestamp ?? '',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all, // Icon centang dua
                    color: Colors.blue,
                    size: 16,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}