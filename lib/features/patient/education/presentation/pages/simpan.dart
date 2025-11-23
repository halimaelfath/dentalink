import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'education_layout.dart';
import 'package:dentalink/core/models/saved_content_model.dart';
import 'package:dentalink/core/services/saved_content_api_service.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/widgets/video_card.dart';

class SimpanPage extends StatefulWidget {
  @override
  State<SimpanPage> createState() => _SimpanPageState();
}

class _SimpanPageState extends State<SimpanPage> {
  late Future<List<SavedContentModel>> _savedFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _savedFuture = SavedContentApiService().fetchSavedContents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 3, // Tab 'Disimpan' aktif
      body: FutureBuilder<List<SavedContentModel>>(
        future: _savedFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Gagal memuat data."));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Belum ada konten yang disimpan."));
          }

          final allSaved = snapshot.data!;
          
          // Filter: Pisahkan Artikel dan Video
          final savedArticles = allSaved.where((i) => i.contentType == 'article').toList();
          final savedVideos = allSaved.where((i) => i.contentType == 'video').toList();

          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // === SECTION ARTIKEL ===
              if (savedArticles.isNotEmpty) ...[
                _buildSectionHeader("Artikel", () {}),
                ...savedArticles.map((item) {
                  // Konversi Detail Map ke ArticleModel
                  final detail = item.detail;
                  final article = ArticleModel(
                    id: item.contentId, // Pakai ID konten asli
                    title: detail['title'],
                    imageUrl: detail['image_url'] ?? '',
                    author: detail['author'] ?? 'Admin',
                    date: detail['info'],
                    tags: [],
                    isSaved: true,
                  );
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Stack(
                      children: [
                        ArticleCard(data: article),
                        // Tombol Hapus (Unsave) Khusus Halaman Ini
                        Positioned(
                          top: 10, right: 10,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 16,
                            child: IconButton(
                              icon: Icon(Icons.delete_outline, color: Colors.red, size: 18),
                              onPressed: () => _confirmUnsave(item.savedId),
                            ),
                          ),
                        )
                      ],
                    ),
                  );
                }).toList(),
                SizedBox(height: 20),
              ],

              // === SECTION VIDEO ===
              if (savedVideos.isNotEmpty) ...[
                _buildSectionHeader("Video", () {}),
                ...savedVideos.map((item) {
                  // Konversi Detail Map ke VideoModel
                  final detail = item.detail;
                  final video = VideoModel(
                    id: item.contentId,
                    title: detail['title'],
                    thumbnailUrl: detail['thumbnail'] ?? '',
                    youtubeId: detail['youtube_id'] ?? '',
                    isSaved: true,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Stack(
                      children: [
                        VideoCard(data: video),
                        Positioned(
                          top: 10, right: 10,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 16,
                            child: IconButton(
                              icon: Icon(Icons.delete_outline, color: Colors.red, size: 18),
                              onPressed: () => _confirmUnsave(item.savedId),
                            ),
                          ),
                        )
                      ],
                    ),
                  );
                }).toList(),
              ],
              
              SizedBox(height: 60),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2158A1))),
          GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Text("See More", style: TextStyle(color: Color(0xFF2158A1), fontWeight: FontWeight.w600)),
                Icon(Icons.chevron_right, color: Color(0xFF2158A1)),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _confirmUnsave(int savedId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Hapus Simpanan"),
        content: Text("Hapus item ini dari koleksi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Batal")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              bool success = await SavedContentApiService().unsaveContent(savedId);
              if (success) _refreshData(); // Refresh list jika berhasil
            }, 
            child: Text("Hapus", style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );
  }
}