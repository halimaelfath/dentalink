import 'package:flutter/material.dart';

class ConsultationHistoryDetailScreen extends StatelessWidget {
  final String doctorName;
  final String doctorImage;

  const ConsultationHistoryDetailScreen({
    Key? key,
    required this.doctorName,
    required this.doctorImage,
  }) : super(key: key);

  // Widget untuk pesan keluar (di sisi pengguna) - Tidak Berubah
  Widget _buildOutgoingMessage(String message, String time, bool isRead) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: Color(0xFFB5CADD),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(width: 4),
                if (isRead)
                  const Icon(
                    Icons.done_all,
                    size: 16,
                    color: Color(0xFF2158A1),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk pesan masuk (dari dokter) - Tidak Berubah
  Widget _buildIncomingMessage(String message, String time) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFB5CADD), width: 1),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Pembatas Sesi Berakhir (Full-width, dengan padding yang lebih besar)
  Widget _buildSessionEndedSeparator() {
    return Container(
      width: double.infinity, // Ambil lebar penuh
      // Padding vertikal dibuat lebih besar (mirip padding header)
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18, // Padding vertikal ditingkatkan dari 12 menjadi 18
      ),
      decoration: const BoxDecoration(
        color: Colors.white, // Background putih murni
      ),
      child: const Text(
        'Sesi Konsultasi Anda Telah Berakhir.',
        style: TextStyle(
          fontFamily: 'Instrument Sans',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
        textAlign: TextAlign.center, // Pusatkan teks
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background chat
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header (Contoh perbandingan padding: horizontal 16, vertical 12)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 35,
                      height: 35,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Profile Photo
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE3F2FD),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        doctorImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            size: 35,
                            color: Color(0xFF4DAFFF),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Doctor Name
                  Expanded(
                    child: Text(
                      doctorName,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2158A1),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Chat Messages Area
            Expanded(
              child: ListView(
                // Hapus padding horizontal di ListView agar strip pembatas menyentuh tepi
                // Tapi kita tetap butuh padding vertikal di ListView
                padding: const EdgeInsets.only(
                  top: 16,
                  bottom: 0,
                  left: 16,
                  right: 16,
                ),
                children: [
                  // Contoh pesan-pesan chat
                  _buildOutgoingMessage('Selamat Pagi Dok', '11:43', true),
                  const SizedBox(height: 12),
                  _buildIncomingMessage('Selamat Pagi juga Kak', '11:45'),
                  const SizedBox(height: 12),
                  _buildOutgoingMessage(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore.',
                    '11:46',
                    true,
                  ),
                  const SizedBox(height: 12),
                  _buildOutgoingMessage(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                    '11:46',
                    true,
                  ),
                  const SizedBox(height: 12),
                  _buildIncomingMessage(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
                    '11:47',
                  ),
                  const SizedBox(height: 12),
                  _buildOutgoingMessage(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                    '11:47',
                    true,
                  ),

                  const SizedBox(height: 24),

                  // Pembatas Sesi Berakhir (Full-width strip)
                  // Kita akan menggunakan Padding khusus untuk strip ini agar ia bisa keluar dari padding ListView
                ],
              ),
            ),

            // PENTING: Pindahkan Pembatas Sesi Berakhir keluar dari ListView
            // agar bisa benar-benar Full-Width tanpa dipengaruhi padding ListView.
            _buildSessionEndedSeparator(),
          ],
        ),
      ),
    );
  }
}
