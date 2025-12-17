import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';

class ConsultationDetailHistoryScreen extends StatefulWidget {
  final Map<String, dynamic> consultation;
  final int? consultationId;

  const ConsultationDetailHistoryScreen({super.key, required this.consultation, this.consultationId});

  @override
  State<ConsultationDetailHistoryScreen> createState() => _ConsultationDetailHistoryScreenState();
}

class _ConsultationDetailHistoryScreenState extends State<ConsultationDetailHistoryScreen> {
  List<Message> _messages = [];
  bool _isLoading = true;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadMessagesHistory();
    _getCurrentUserId();
  }

  Future<void> _loadMessagesHistory() async {
    try {
      if (widget.consultationId != null) {
        // Gunakan ID konsultasi untuk mengambil pesan dari konsultasi tertentu
        final messages = await ChatService.getMessagesByConsultation(widget.consultationId!);

        // Hilangkan pesan duplikat berdasarkan ID pesan
        final uniqueMessages = <Message>[];
        final seenIds = <int>{};

        for (final message in messages) {
          // Gunakan message.id jika tersedia, jika tidak gunakan kombinasi dari properti lain untuk identifikasi unik
          if (message.id != null) {
            if (!seenIds.contains(message.id)) {
              uniqueMessages.add(message);
              seenIds.add(message.id!);
            }
          } else {
            // Jika message.id null, buat identifikasi unik berdasarkan kombinasi properti lain
            final messageKey = '${message.senderId}-${message.receiverId}-${message.timestamp}-${message.message}';

            if (!seenIds.contains(messageKey.hashCode)) {
              uniqueMessages.add(message);
              seenIds.add(messageKey.hashCode);
            }
          }
        }

        setState(() {
          _messages = uniqueMessages;
          _isLoading = false;
        });
      } else {
        print('Consultation ID is null, cannot load messages');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Gagal memuat pesan riwayat konsultasi: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userJson = prefs.getString('user');

      if (userJson != null) {
        final userData = json.decode(userJson);
        final int? userId = userData['id'] ?? userData['user_id'];
        setState(() {
          _currentUserId = userId;
        });
      } else {
        // Jika tidak ada info user di shared preferences, ambil dari API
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
            final int? userId = userData['id'] ?? userData['user_id'];
            // Simpan ke shared preferences untuk digunakan nanti
            await prefs.setString('user', json.encode(userData));
            if (mounted) {
              setState(() {
                _currentUserId = userId;
              });
            }
          }
        }
      }
    } catch (e) {
      print('Error getting current user ID: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    final doctorName = widget.consultation['doctor'] ?? 'Dokter Tidak Dikenal';
    final specialty = widget.consultation['specialty'] ?? 'Spesialis';

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'Riwayat Chat: $doctorName',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A237E),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header informasi konsultasi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dokter: $doctorName',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Spesialis: $specialty',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tanggal: ${widget.consultation['date'] ?? 'Tanggal Tidak Diketahui'}',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Area pesan
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_outlined,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tidak Ada Pesan',
                              style: GoogleFonts.instrumentSans(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(10.0),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isFromCurrentPatient = message.senderId == _currentUserId;

                          return _buildMessageBubble(message, isFromCurrentPatient);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message, bool isMe) {
    DateTime? timestamp;
    if (message.timestamp != null && message.timestamp!.isNotEmpty) {
      try {
        timestamp = DateTime.parse(message.timestamp!);
      } catch (e) {
        timestamp = DateTime.now();
      }
    } else {
      timestamp = DateTime.now();
    }

    final timeString = "${timestamp!.hour.toString().padLeft(2, '0')}:${timestamp!.minute.toString().padLeft(2, '0')}";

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
            // Tampilkan pesan sesuai dengan tipenya
            if (message.type == 'prescription_link')
              // Tampilkan pesan resep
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
                    // Tombol untuk melihat resep
                    InkWell(
                      onTap: () {
                        // Navigasi ke halaman daftar resep pasien
                        // Karena pesan resep biasanya menunjukkan bahwa resep telah dibuat untuk pasien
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
            else if (message.type == 'image')
              // Tampilkan gambar jika pesan bertipe image
              Container(
                constraints: BoxConstraints(
                  maxWidth: 200, // Lebar maksimum gambar
                  maxHeight: 200, // Tinggi maksimum gambar
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    message.message ?? '', // URL gambar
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
              )
            else
              // Tampilkan teks jika bukan pesan resep atau gambar
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 8, top: 8),
                child: Text(
                  message.message ?? '',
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