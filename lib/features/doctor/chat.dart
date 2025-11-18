import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'resep.dart'; // Impor file resep Anda

// --- WIDGET UTAMA HALAMAN CHAT ---
class ChatScreen extends StatefulWidget {
  final int? doctorId;
  final String? doctorName;

  const ChatScreen({super.key, this.doctorId, this.doctorName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  Stream<Message>? _messageStream;
  int? _currentUserId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // Mendapatkan ID pengguna saat ini
    _currentUserId = 2; // Ini harus diganti sesuai dengan autentikasi dokter Anda

    // Mendapatkan riwayat pesan
    try {
      final messages = await ChatService.getMessages(widget.doctorId!);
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
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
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

      // Beri tahu pasien bahwa dokter sedang mengetik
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
                        final isMe = message.senderId == _currentUserId;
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
          // Meninggalkan room chat saat meninggalkan layar
          ChatService.leaveChatRoom('chat_${widget.doctorId}_$_currentUserId');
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
