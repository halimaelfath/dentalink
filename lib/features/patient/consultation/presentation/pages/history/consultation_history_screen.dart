import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'consultation_detail_history_screen.dart'; // Import halaman detail riwayat

class ConsultationHistoryScreen extends StatefulWidget {
  const ConsultationHistoryScreen({super.key});

  @override
  State<ConsultationHistoryScreen> createState() => _ConsultationHistoryScreenState();
}

class _ConsultationHistoryScreenState extends State<ConsultationHistoryScreen> {
  List<Map<String, dynamic>> consultationHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConsultationHistory();
  }

  Future<void> _loadConsultationHistory() async {
    try {
      // Ambil riwayat konsultasi dari backend
      final consultations = await ChatService.getEndedConsultations(); // Ambil semua konsultasi yang telah diakhiri

      setState(() {
        consultationHistory = consultations.map((consultation) => {
          'doctor': consultation.doctor?.user?.name ?? 'Dokter Tidak Dikenal',
          'specialty': consultation.doctor?.user?.specialization ?? 'Spesialisasi Tidak Diketahui',
          'date': consultation.updatedAt != null ?
            '${DateTime.parse(consultation.updatedAt!).day}/${DateTime.parse(consultation.updatedAt!).month}/${DateTime.parse(consultation.updatedAt!).year}' :
            'Tanggal Tidak Diketahui',
          'avatar': consultation.doctor?.user?.avatar ?? '', // Gunakan avatar dokter
          'consultation_id': consultation.consultationId, // Simpan ID konsultasi untuk akses nanti
          'status': consultation.status,
        }).toList();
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
      backgroundColor: Colors.white,
      appBar: null, // <-- 1. HAPUS APPBAR
      body: SafeArea(
        // <-- 2. TAMBAHKAN SAFEAREAD
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 3. PINDAHKAN TOMBOL KEMBALI KE SINI ---
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF84BCEA),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF2158A1),
                      size: 16,
                    ),
                  ),
                ),
                label: const Text(
                  'Kembali',
                  style: TextStyle(
                    fontFamily: 'Istok Web',
                    fontWeight: FontWeight.w400,
                    color: Colors.blue,
                    fontSize: 20,
                  ),
                ),
                // Style ini penting agar tombolnya rata kiri
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15.0),
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: 1), // Jarak antara tombol dan judul
              // ------------------------------------------

              // BAGIAN 1: JUDUL HALAMAN (SEKARANG AKAN SEJAJAR)
              const Text(
                'Riwayat Konsultasi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D47A1), // Biru gelap
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'Sejarah Konsultasi anda',
                style: TextStyle(
                  fontFamily: 'Instrument Sans',
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 20),

              // BAGIAN 2: SEARCH & FILTER
              _buildSearchAndFilter(),
              const SizedBox(height: 20),

              // BAGIAN 3: DAFTAR RIWAYAT
              Expanded(child: _buildHistoryList()),
            ],
          ),
        ),
      ),
    );
  }

  // ... (fungsi _buildSearchAndFilter dan _buildHistoryList tetap sama)
  // ... (pastikan font di dalamnya sudah kamu sesuaikan juga)
  Widget _buildSearchAndFilter() {
    return Row(
      children: [
        // Search Bar
        Expanded(
          child: TextField(
            style: const TextStyle(
              fontFamily: 'Instrument Sans',
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Search',
              hintStyle: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide(color: Color(0xFF2158A1), width: 2.0),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Tombol Filter
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.filter_list),
          style: IconButton.styleFrom(
            backgroundColor: Colors.blue[50],
            foregroundColor: Colors.blue[800],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
            ),
          ),
        ),
      ],
    );
  }

  // GANTI FUNGSI LAMA DENGAN FUNGSI BARU INI
  Widget _buildHistoryList() {
    return ListView.separated(
      itemCount: consultationHistory.length,
      itemBuilder: (context, index) {
        final item = consultationHistory[index];
        // Kita ganti ListTile dengan Row manual di dalam Card
        return Card(
          color: Colors.white,
          elevation: 2,
          shadowColor: Colors.grey.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          // Kita bungkus dengan InkWell agar tetap bisa di-tap
          child: InkWell(
            onTap: () {
              // Navigasi ke halaman detail riwayat konsultasi
              // Kita perlu mengganti ini agar membuka halaman detail pesan berdasarkan ID konsultasi
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConsultationDetailHistoryScreen(
                    consultation: {
                      'doctor': item['doctor'],
                      'specialty': item['specialty'],
                      'date': item['date'],
                      'avatar': item['avatar'] ?? '',
                    },
                    consultationId: item['consultation_id'], // Tambahkan ID konsultasi untuk mengakses pesan
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(15),
            child: Padding(
              padding: const EdgeInsets.all(
                16.0,
              ), // Padding standar seperti ListTile
              child: Row(
                children: [
                  // 1. AVATAR (Leading)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      item['avatar']!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.person, color: Colors.grey[600]),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 15), // Jarak antara avatar dan teks
                  // 2. KOLOM TEKS (Menggantikan Title, Subtitle, Trailing)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 3. BARIS ATAS (DOKTER & TANGGAL)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Teks Dokter
                            Text(
                              item['doctor']!,
                              style: const TextStyle(
                                fontFamily: 'Instrument Sans',
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            // Teks Tanggal (Sekarang sejajar)
                            Text(
                              item['date']!,
                              style: const TextStyle(
                                fontFamily: 'Instrument Sans',
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 4,
                        ), // Jarak antara baris atas dan bawah
                        // 4. BARIS BAWAH (Spesialis)
                        Text(
                          item['specialty']!,
                          style: const TextStyle(
                            fontFamily: 'Istok Web',
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
    );
  }
}
