import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan Anda sudah menambahkan package 'intl' di pubspec.yaml

class NotificationDetail extends StatelessWidget {
  // 1. Variabel untuk menampung data yang dikirim dari halaman list
  final Map<String, dynamic> notification;

  // 2. Wajibkan data 'notification' diisi saat memanggil class ini
  const NotificationDetail({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    // Helper untuk format tanggal
    String formattedDate = notification['created_at'] ?? '-';
    try {
      final date = DateTime.parse(notification['created_at']);
      formattedDate = DateFormat('dd MMMM yyyy, HH:mm').format(date);
    } catch (e) {
      // Jika error parsing atau library intl belum ada, gunakan string asli
      formattedDate = notification['created_at'] ?? '-';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        toolbarHeight: 60.0,
        leading: Center(
          child: Container(
            width: 29,
            height: 29,
            margin: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF84BCEA),
              borderRadius: BorderRadius.circular(5.0),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFF2158A1),
              ),
              onPressed: () => Navigator.pop(context),
              iconSize: 18.0,
            ),
          ),
        ),
        title: const Text(
          'Detail Notifikasi', // Judul umum
          style: TextStyle(
            color: Color(0xFF2158A1),
            fontSize: 20,
            fontWeight: FontWeight.w400,
            fontFamily: 'Istok Web',
          ),
        ),
        titleSpacing: 7.0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF4DAFFF)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Judul Dinamis (Dari API)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      notification['title'] ?? 'Info', // Mengambil title dari API
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2158A1),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 50,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2158A1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              // 🔹 Info Dinamis
              buildInfoRow('Tanggal', formattedDate),
              const SizedBox(height: 8),
              buildInfoRow('Tipe', notification['type'] ?? 'System'),

              const SizedBox(height: 24),
              
              // 🔹 Pesan Utama Dinamis (Dari API)
              Text(
                notification['message'] ?? 'Tidak ada pesan detail.',
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  fontSize: 14, // Sedikit diperbesar agar terbaca
                  color: Color(0xFF000000),
                  height: 1.6,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Instrument Sans',
                  letterSpacing: 0.2,
                ),
              ),

              const SizedBox(height: 40),
              
              // Footer Tetap (Boleh tetap statis)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Best Regards,',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF000000),
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Instrument Sans',
                    ),
                  ),
                  Text(
                    'DentaLink',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4DAFFF),
                      fontFamily: 'Instrument Sans',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF000000),
              fontWeight: FontWeight.w600,
              fontFamily: 'Instrument Sans',
              letterSpacing: 0.2,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            fontSize: 12,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontFamily: 'Instrument Sans',
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontFamily: 'Instrument Sans',
            ),
          ),
        ),
      ],
    );
  }

  // Widget buildDetailRow dihapus karena data detail spesifik (nama dokter, klinik)
  // biasanya tidak ada di tabel notifikasi sederhana, kecuali dikirim via JSON 'data' khusus.
  // Untuk saat ini kita tampilkan Title & Message saja agar aman dan tidak error.
}