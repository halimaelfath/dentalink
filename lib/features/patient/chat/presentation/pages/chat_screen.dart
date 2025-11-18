import 'package:flutter/material.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';

// --- LAYAR CHAT ---
// Kita gunakan StatefulWidget untuk mengelola TextEditingController
class ChatScreen extends StatefulWidget {
  final int? doctorId;
  final String? doctorName;

  const ChatScreen({super.key, this.doctorId, this.doctorName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  List<Message> _messages = [];
  Stream<Message>? _messageStream;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // Mendapatkan ID pengguna saat ini
    _currentUserId = 1; // Ini harus diganti sesuai dengan autentikasi Anda

    // Mendapatkan riwayat pesan
    try {
      final messages = await ChatService.getMessages(widget.doctorId!);
      setState(() {
        _messages = messages;
      });
    } catch (e) {
      print('Gagal memuat pesan: $e');
    }

    // Mendengarkan pesan real-time
    _messageStream = ChatService.messageStream;
    _messageStream?.listen(_handleNewMessage);

    // Bergabung ke room chat
    ChatService.joinChatRoom('chat_${widget.doctorId}_$_currentUserId');
  }

  void _handleNewMessage(Message newMessage) {
    if (mounted) {
      setState(() {
        _messages.add(newMessage);
      });

      // Tampilkan notifikasi
      // NotificationService.showChatNotification(newMessage);
    }
  }

  @override
  void dispose() {
    // Meninggalkan room chat
    ChatService.leaveChatRoom('chat_${widget.doctorId}_$_currentUserId');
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
                    // Tidak perlu reverse karena data sudah urut
                    padding: const EdgeInsets.all(10.0),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      // Cek apakah pesan ini dari pengguna saat ini atau bukan
                      final isMe = message.senderId == _currentUserId;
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
          // Meninggalkan room chat saat meninggalkan layar
          ChatService.leaveChatRoom('chat_${widget.doctorId}_$_currentUserId');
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

  // Fungsi untuk menangani pengiriman pesan
  Future<void> _handleSendMessage() async {
    if (_textController.text.trim().isEmpty) return;

    final text = _textController.text.trim();
    _textController.clear();

    try {
      // Tampilkan pesan sementara di UI
      final temporaryMessage = Message(
        senderId: _currentUserId,
        receiverId: widget.doctorId,
        message: text,
        type: 'text',
        timestamp: DateTime.now().toIso8601String(),
        isRead: false,
      );

      setState(() {
        _messages.add(temporaryMessage);
      });

      // Kirim pesan melalui layanan chat
      final sentMessage = await ChatService.sendMessage(
        widget.doctorId!,
        text,
        'text'
      );

      // Update pesan dengan data dari server
      setState(() {
        _messages[_messages.length - 1] = sentMessage;
      });

      // Beri tahu dokter bahwa pasien sedang mengetik
      ChatService.stopTyping(widget.doctorId);
    } catch (e) {
      print('Gagal mengirim pesan: $e');
      // Jika gagal, hapus pesan sementara
      setState(() {
        _messages.removeLast();
      });
    }
  }

  // Fungsi untuk menangani perubahan teks (mengetik)
  void _handleTextChange(String text) {
    if (text.isNotEmpty) {
      ChatService.startTyping(widget.doctorId);
    } else {
      ChatService.stopTyping(widget.doctorId);
    }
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
