import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
// IMPORT FILE KONFIRMASI YANG BARU DIBUAT
import 'confirmation_end.dart'; 

class ChatMessage {
  final String? text;
  final Uint8List? imageBytes;
  final bool isMe;
  final DateTime timestamp;
  final bool isImage;

  ChatMessage({
    this.text,
    this.imageBytes,
    required this.isMe,
    required this.timestamp,
    this.isImage = false,
  });
}

class ChatScreen extends StatefulWidget {
  final String partnerName;
  final String partnerRole;
  final String partnerAvatar;
  final bool isOnline;

  const ChatScreen({
    super.key,
    required this.partnerName,
    required this.partnerRole,
    required this.partnerAvatar,
    required this.isOnline,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  final List<ChatMessage> _messages = [];

  // STATUS SESI (Default Aktif)
  bool _isSessionEnded = false; 

  @override
  void initState() {
    super.initState();
    // Dummy chat awal
    _messages.add(ChatMessage(
      text: "Selamat Pagi Dok",
      isMe: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ));
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSendText() {
    if (_textController.text.trim().isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(
        text: _textController.text.trim(),
        isMe: true,
        timestamp: DateTime.now(),
        isImage: false,
      ));
      _textController.clear();
    });
    _scrollToBottom();
  }

  Future<void> _handleImageSelection() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        final Uint8List bytes = await pickedFile.readAsBytes();
        setState(() {
          _messages.add(ChatMessage(
            imageBytes: bytes,
            isMe: true,
            timestamp: DateTime.now(),
            isImage: true,
          ));
        });
        _scrollToBottom();
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  // --- FUNGSI AKHIRI SESI ---
  void _endSession() {
    setState(() {
      _isSessionEnded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildCustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _ChatBubble(message: message);
              },
            ),
          ),

          // --- BANNER NOTIFIKASI SESI BERAKHIR (MUNCUL JIKA SESI END) ---
          // --- BANNER NOTIFIKASI SESI BERAKHIR ---
          if (_isSessionEnded)
            Container(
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

          // Area Input (Disabled jika sesi berakhir, opsional)
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildCustomAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      toolbarHeight: 70,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.grey,
                backgroundImage: AssetImage(widget.partnerAvatar),
                onBackgroundImageError: (_, __) {},
                child: widget.partnerAvatar.isEmpty ? const Icon(Icons.person, color: Colors.white) : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: widget.isOnline ? Colors.green : Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded( // Gunakan Expanded agar teks tidak menabrak tombol
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.partnerName,
                  style: const TextStyle(
                    color: Color(0xFF1A237E),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.partnerRole,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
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
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.black, width: 1.2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      // Disable input jika sesi berakhir
                      enabled: !_isSessionEnded, 
                      decoration: InputDecoration(
                        hintText: _isSessionEnded ? "Sesi berakhir" : "Tulis pesan",
                        hintStyle: TextStyle(color: Colors.grey, fontFamily: 'InstrumentSans'),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                      onSubmitted: (_) => _handleSendText(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.image_outlined, color: Colors.grey, size: 26),
                    onPressed: _isSessionEnded ? null : _handleImageSelection,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _isSessionEnded ? null : _handleSendText,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _isSessionEnded ? Colors.grey : const Color(0xFF2196F3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}

// ... (Widget _ChatBubble tetap sama, tidak perlu diubah)
class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const _ChatBubble({required this.message});
  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final timeString = "${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}";
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFC3E7FD) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(0),
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(20),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2, offset: const Offset(0, 1))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.isImage && message.imageBytes != null)
              ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.memory(message.imageBytes!, fit: BoxFit.cover))
            else
              Padding(padding: const EdgeInsets.only(left: 12, right: 8, top: 8), child: Text(message.text ?? '', style: const TextStyle(color: Colors.black87, fontSize: 15))),
            Padding(padding: const EdgeInsets.only(right: 8, bottom: 4, top: 2), child: Row(mainAxisSize: MainAxisSize.min, children: [Text(timeString, style: TextStyle(color: Colors.grey[600], fontSize: 11)), if (isMe) ...[const SizedBox(width: 4), const Icon(Icons.done_all, size: 14, color: Colors.blue)]])),
          ],
        ),
      ),
    );
  }
}