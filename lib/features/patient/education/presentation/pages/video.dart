import 'package:flutter/material.dart';
import 'education_layout.dart';
import 'education_widgets.dart';
import 'education_models.dart';

class SimpanPage extends StatelessWidget {
  const SimpanPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Kita buat data manual disini untuk mensimulasikan data yang "Disimpan"
    // Sesuai dengan konten asli kamu sebelumnya.
    
    final List<ArticleModel> savedArticles = [
      ArticleModel(
        title: 'Manfaat Teh Hijau untuk Kesehatan Tubuh',
        imageUrl: 'assets/images/windows_xp_wallpaper.jpg', // Pastikan asset ini ada
        author: 'Dr. Alif',
        date: '17 Agustus 2025',
        tags: ["Tips dan Trik"],
        content: 'Teh hijau kaya akan antioksidan yang baik untuk...' // Dummy content
      ),
      ArticleModel(
        title: 'Cara Mengurangi Stres dengan Mudah',
        imageUrl: 'assets/images/windows_xp_wallpaper.jpg',
        author: 'Dr. Bowo',
        date: '3 Juni 2023',
        tags: ["Kesehatan"],
        content: 'Stres dapat memicu berbagai penyakit...'
      ),
    ];

    final List<VideoModel> savedVideos = [
      VideoModel(
        title: 'Gerakan Workout 5 Menit',
        thumbnailUrl: 'assets/images/windows_xp_wallpaper.jpg',
        duration: '08:24',
      ),
      VideoModel(
        title: 'Tutorial Napas Dalam untuk Relaksasi',
        thumbnailUrl: 'assets/images/windows_xp_wallpaper.jpg',
        duration: '06:12',
      ),
    ];

    return EdukasiLayout(
      selectedIndex: 3, // Tab Disimpan aktif
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // ===================== ARTIKEL TERSIMPAN =====================
          SectionHeader(
            title: "Artikel Tersimpan",
            subtitle: "Kumpulan artikel yang telah kamu simpan",
          ),
          const SizedBox(height: 14),

          // Menggunakan spread operator (...) untuk menampilkan list
          ...savedArticles.map((artikel) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ArticleCard(data: artikel),
          )),

          const SizedBox(height: 32),

          // ===================== VIDEO TERSIMPAN =====================
          SectionHeader(
            title: "Video Tersimpan",
            subtitle: "Kumpulan video edukasi yang kamu simpan",
          ),
          const SizedBox(height: 14),

          ...savedVideos.map((video) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: VideoCard(data: video),
          )),

          const SizedBox(height: 50),
        ],
      ),
    );
  }
}