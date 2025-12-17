import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'chat.dart'; // Import chat screen untuk navigasi

class HistoryConsultationScreen extends StatefulWidget {
  const HistoryConsultationScreen({super.key});

  @override
  State<HistoryConsultationScreen> createState() => _HistoryConsultationScreenState();
}

class _HistoryConsultationScreenState extends State<HistoryConsultationScreen> {
  List<ConsultationModel.Consultation> _endedConsultations = [];
  List<ConsultationModel.Consultation> _filteredConsultations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEndedConsultations();
  }

  Future<void> _loadEndedConsultations() async {
    try {
      // Ambil konsultasi yang diakhiri dari backend
      final consultations = await ChatService.getEndedConsultations();

      setState(() {
        _endedConsultations = consultations;
        _filteredConsultations = consultations; // Inisialisasi filtered dengan semua data
        _isLoading = false;
      });
    } catch (e) {
      print('Gagal memuat riwayat konsultasi: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Riwayat Konsultasi',
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (query) {
                if (query.isEmpty) {
                  setState(() {
                    _filteredConsultations = _endedConsultations;
                  });
                } else {
                  setState(() {
                    _filteredConsultations = _endedConsultations.where((consultation) {
                      final patientName = consultation.patient?.user?.name ?? '';
                      final consultationId = consultation.consultationId?.toString() ?? '';
                      final date = consultation.updatedAt != null
                          ? DateTime.parse(consultation.updatedAt!).toString()
                          : '';

                      return patientName.toLowerCase().contains(query.toLowerCase()) ||
                             consultationId.contains(query.toLowerCase()) ||
                             date.toLowerCase().contains(query.toLowerCase());
                    }).toList();
                  });
                }
              },
              decoration: InputDecoration(
                hintText: 'Cari riwayat konsultasi...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // List konsultasi
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredConsultations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada riwayat konsultasi',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await _loadEndedConsultations();
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredConsultations.length,
                          itemBuilder: (context, index) {
                            final consultation = _filteredConsultations[index];
                            return _buildConsultationCard(consultation);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationCard(ConsultationModel.Consultation consultation) {
    final patient = consultation.patient?.user;
    final patientId = patient?.id;
    final patientName = patient?.name ?? 'Pasien';
    final createdAt = consultation.createdAt != null
        ? DateTime.tryParse(consultation.createdAt!) ?? DateTime.now()
        : DateTime.now();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          // Navigate to detailed message history for this consultation
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ConsultationDetailsScreen(
                consultation: consultation,
              ),
            ),
          );
        },
        child: Row(
          children: [
            // Avatar placeholder
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF84BCEA),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          patientName,
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "ID: ${consultation.consultationId}",
                        style: GoogleFonts.instrumentSans(
                            fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${createdAt.day}/${createdAt.month}/${createdAt.year}",
                        style: GoogleFonts.instrumentSans(
                            fontSize: 12, color: Colors.grey),
                      ),
                      // Status konsultasi - menunjukkan bahwa konsultasi sudah diakhiri
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          consultation.status?.toUpperCase() ?? 'SELESAI',
                          style: GoogleFonts.instrumentSans(
                              fontSize: 12,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Halaman untuk menampilkan detail konsultasi termasuk pesan-pesan
class ConsultationDetailsScreen extends StatefulWidget {
  final ConsultationModel.Consultation consultation;

  const ConsultationDetailsScreen({super.key, required this.consultation});

  @override
  State<ConsultationDetailsScreen> createState() => _ConsultationDetailsScreenState();
}

class _ConsultationDetailsScreenState extends State<ConsultationDetailsScreen> {
  bool _isLoading = true;
  List<Message> _messages = [];
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadMessagesHistory();
    _getCurrentUserId();

    // Tidak ada perluan untuk menghapus listener WebSocket karena tidak ditambahkan di halaman riwayat
    // WebSocket listener hanya ditambahkan di halaman chat live
  }

  Future<void> _getCurrentUserId() async {
    try {
      // Gunakan fungsi yang tersedia di ChatService untuk mendapatkan user ID
      final userId = await _getCurrentUserIdFromPrefs();
      setState(() {
        _currentUserId = userId;
      });
    } catch (e) {
      print('Error getting current user ID: $e');
    }
  }

  Future<int?> _getCurrentUserIdFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString('user');

    if (userJson != null) {
      final userData = json.decode(userJson);
      return userData['id'] ?? userData['user_id'];
    } else {
      // Jika tidak ada info user di shared preferences, ambil dari API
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
            int? userId = userData['id'] ?? userData['user_id'];
            // Simpan ke shared preferences untuk digunakan nanti
            await prefs.setString('user', json.encode(userData));
            return userId;
          }
        }
      } catch (e) {
        print('Error getting current user ID from API: $e');
      }
    }
    return null;
  }

  Future<void> _loadMessagesHistory() async {
    try {
      // Dapatkan pesan-pesan dari konsultasi tertentu berdasarkan ID
      final messages = await ChatService.getMessagesByConsultation(widget.consultation.consultationId!);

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
    } catch (e) {
      print('Gagal memuat pesan riwayat konsultasi: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final patientName = widget.consultation.patient?.user?.name ?? 'Pasien';

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'Riwayat Chat: $patientName',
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
                  'Konsultasi ID: ${widget.consultation.consultationId}',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tanggal: ${DateTime.parse(widget.consultation.createdAt!).day}/${DateTime.parse(widget.consultation.createdAt!).month}/${DateTime.parse(widget.consultation.createdAt!).year}',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: widget.consultation.status == 'open' ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Status: ${(widget.consultation.status ?? '').toUpperCase()}',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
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
                          final isFromCurrentDoctor = message.senderId == _currentUserId;

                          return _buildMessageBubble(message, isFromCurrentDoctor);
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
                            'Resep Tersedia',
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
                      'Anda telah membuat resep untuk pasien. Tekan untuk melihat detail resep.',
                      style: TextStyle(
                        color: Colors.purple[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Tombol untuk melihat resep
                    InkWell(
                      onTap: () {
                        // Navigasi ke halaman daftar resep dokter
                        // Karena ini dari perspektif dokter, mungkin ingin melihat resep yang telah dibuat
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