import 'package:flutter/material.dart';
import 'education_layout.dart';
import 'education_widgets.dart';
import 'education_models.dart';

class ArtikelPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 1, // Tab Artikel aktif
      body: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        // Jumlah item = header + jumlah artikel + padding bawah
        itemCount: semuaArtikel.length + 2, 
        itemBuilder: (context, index) {
          // Item pertama: Header
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Artikel',
                  subtitle: 'Kumpulan artikel kesehatan gigi & tips singkat',
                ),
                SizedBox(height: 12),
              ],
            );
          }
          
          // Item terakhir: Spacer agar tidak tertutup navigasi bawah (jika ada)
          if (index == semuaArtikel.length + 1) {
            return SizedBox(height: 60);
          }

          // Render Artikel (Index dikurangi 1 karena index 0 dipakai header)
          final artikel = semuaArtikel[index - 1];
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: ArticleCard(data: artikel), // Otomatis bisa diklik!
          );
        },
      ),
    );
  }
}