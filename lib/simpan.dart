import 'package:flutter/material.dart';
import 'artikel.dart' as artikel_widgets;
import 'video.dart' as video_widgets;

class SimpanPage extends StatelessWidget {
  const SimpanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Simpan",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// =======================
            /// SECTION ARTIKEL TERSIMPAN
            /// =======================
            const Text(
              "Artikel Tersimpan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: 292,
                  child: artikel_widgets.ArticleCard(
                    imageUrl: 'assets/images/sample1.jpg',
                    title: 'Manfaat Teh Hijau untuk Kesehatan Tubuh',
                    author: 'Admin',
                    
                  ),
                ),
                SizedBox(
                  width: 292,
                  child: artikel_widgets.ArticleCard(
                    imageUrl: 'assets/images/sample2.jpg',
                    title: 'Cara Mengurangi Stres dengan Mudah',
                    author: 'Admin',
                    
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            /// =======================
            /// SECTION VIDEO TERSIMPAN
            /// =======================
            const Text(
              "Video Tersimpan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    SizedBox(
      width: 270,
      child: video_widgets.VideoCard(
        thumbnail: 'assets/images/video1.jpg',
        title: 'Gerakan Workout 5 Menit',
        duration: '08:24',
        author: 'Admin',
        date: '12 Maret 2025',      // ← ditambahkan
      ),
    ),
    SizedBox(
      width: 270,
      child: video_widgets.VideoCard(
        thumbnail: 'assets/images/video2.jpg',
        title: 'Tutorial Napas Dalam untuk Relaksasi',
        duration: '06:12',
        author: 'Admin',
        date: '20 Februari 2025',   // ← ditambahkan
      ),
    ),
  ],
)

          ],
        ),
      ),
    );
  }
}
