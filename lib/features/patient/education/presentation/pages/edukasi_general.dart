import 'package:flutter/material.dart';
import 'education_layout.dart';
import 'education_widgets.dart';
import 'education_models.dart';

class EdukasiGeneralPage extends StatelessWidget {
  const EdukasiGeneralPage({super.key});

  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 0,
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          SectionHeader(title: 'Artikel', subtitle: 'Kumpulan artikel kesehatan gigi & tips singkat'),
          SizedBox(height: 12),
          
          // Mengambil 2 artikel pertama saja untuk halaman depan
          ...semuaArtikel.take(2).map((artikel) => Column(
            children: [
              ArticleCard(data: artikel), // Cukup panggil ini, onTap sudah otomatis jalan
              SizedBox(height: 14),
            ],
          )),

          SizedBox(height: 10), // Jarak antar section
          
          SectionHeader(title: 'Video Edukasi', subtitle: 'Kumpulan video singkat dari channel terpercaya'),
          SizedBox(height: 12),
          
          // Mengambil 2 video pertama saja
          ...semuaVideo.take(2).map((video) => Column(
            children: [
              VideoCard(data: video), // Cukup panggil ini
              SizedBox(height: 12),
            ],
          )),

          SizedBox(height: 60),
        ],
      ),
    );
  }
}