import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'education_models.dart';
import 'package:dentalink/core/services/education_api_service.dart';
import 'article_show.dart';
import 'video_show.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF2158A1)),
        ),
        SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF2158A1)),
        ),
      ],
    );
  }
}

class ArticleCard extends StatelessWidget {
  final ArticleModel data;
  const ArticleCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Tampilkan loading dialog kecil saat fetch detail
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => Center(child: CircularProgressIndicator()),
        );

        try {
          // Fetch konten lengkap (HTML) berdasarkan ID
          ArticleModel detail = await ApiService().fetchArticleDetail(data.id);
          
          Navigator.pop(context); // Tutup loading

          // Pindah ke halaman detail dengan data lengkap
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailArtikelScreen(article: detail),
            ),
          );
        } catch (e) {
          Navigator.pop(context); // Tutup loading jika error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gagal membuka artikel: $e")),
          );
        }
      },
      child: Card(
        // ... (Tampilan UI Card SAMA PERSIS dengan kode sebelumnya) ...
        // ... Pastikan akses variabelnya pakai data.title, data.imageUrl, dll ...
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(14, 20, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  data.imageUrl, 
                  height: 160, 
                  width: double.infinity, 
                  fit: BoxFit.cover,
                  errorBuilder: (c,o,s) => Container(height:160, color:Colors.grey),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: data.tags.map((t) {
                      // Logic warna tag tetap sama
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFFBAE6FD), // Default color
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Color(0xFF1E3A8A)),
                        ),
                        child: Text(t, style: TextStyle(fontSize: 12, color: Colors.black)),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 14),
                  Text(data.title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                  SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        CircleAvatar(radius: 10, backgroundColor: Colors.grey.shade300),
                        SizedBox(width: 8),
                        Text(data.author, style: TextStyle(fontSize: 13))
                      ]),
                      Text(data.date, style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ================= VIDEO CARD (Updated Logic) =================
class VideoCard extends StatelessWidget {
  final VideoModel data;
  const VideoCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Video tidak perlu fetch detail lagi karena ID youtube sudah ada di list
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoTampilPage(video: data),
          ),
        );
      },
      child: Card(
        // ... (UI SAMA PERSIS, gunakan Image.network untuk thumbnail) ...
         elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                  child: Image.network(
                     data.thumbnailUrl, 
                     width: double.infinity, 
                     height: 180, 
                     fit: BoxFit.cover,
                     errorBuilder: (c,o,s) => Container(height:180, color:Colors.black),
                  ),
                ),
                Positioned(
                  bottom: 8, right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.play_arrow, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Text(data.title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}