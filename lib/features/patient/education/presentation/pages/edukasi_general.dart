import 'package:flutter/material.dart';
import 'education_layout.dart';
import 'package:dentalink/core/widgets/section_header.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/services/article_api_service.dart';
import 'package:dentalink/core/services/video_api_service.dart';

class EdukasiGeneralPage extends StatefulWidget {
  const EdukasiGeneralPage({super.key});

  @override
  State<EdukasiGeneralPage> createState() => _EdukasiGeneralPageState();
}

class _EdukasiGeneralPageState extends State<EdukasiGeneralPage> {
  late Future<List<ArticleModel>> _articlesFuture;
  late Future<List<VideoModel>> _videosFuture;

  @override
  void initState() {
    super.initState();
    // Panggil API saat halaman dibuka
    _articlesFuture = ArticleApiService().fetchArticles();
    _videosFuture = VideoApiService().fetchVideos();
  }

  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 0,
      body: SingleChildScrollView( // Gunakan scrollview biasa
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === ARTIKEL SECTION ===
            SectionHeader(title: 'Artikel', subtitle: 'Update kesehatan gigi terbaru'),
            SizedBox(height: 12),

            FutureBuilder<List<ArticleModel>>(
              future: _articlesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text("Gagal memuat artikel: ${snapshot.error}");
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Text("Belum ada artikel.");
                }

                // Ambil 3 artikel pertama saja untuk halaman Home
                final articles = snapshot.data!.take(3).toList();

                return Column(
                  children: articles.map((artikel) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: ArticleCard(data: artikel),
                  )).toList(),
                );
              },
            ),

            SizedBox(height: 24),

            // === VIDEO SECTION ===
            SectionHeader(title: 'Video Edukasi', subtitle: 'Tontonan bermanfaat'),
            SizedBox(height: 12),

            FutureBuilder<List<VideoModel>>(
              future: _videosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text("Gagal memuat video");
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Text("Belum ada video.");
                }

                final videos = snapshot.data!.take(3).toList();

                return Column(
                  children: videos.map((video) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: VideoCard(data: video),
                  )).toList(),
                );
              },
            ),
            
            SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}