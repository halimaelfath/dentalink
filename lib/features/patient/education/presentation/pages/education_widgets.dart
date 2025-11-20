import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'education_models.dart'; // Import file data tadi
import 'article_show.dart';
import 'video_show.dart';

// ================= Section Header =================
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

// ================= ARTICLE CARD (PINTAR) =================
class ArticleCard extends StatelessWidget {
  final ArticleModel data; // Menerima object Model

  const ArticleCard({Key? key, required this.data}) : super(key: key);

  Map<String, Map<String, Color>> get tagStyles => {
    'Kesehatan Gigi': {'fill': Color(0xFFA7F3D0), 'stroke': Color(0xFF065F46)},
    'Tips dan Trik': {'fill': Color(0xFFFDE68A), 'stroke': Color(0xFFB45309)},
    'Saran Dokter': {'fill': Color(0xFFBAE6FD), 'stroke': Color(0xFF1E3A8A)},
    'Penyakit': {'fill': Color(0xFFFECACA), 'stroke': Color(0xFFB91C1C)},
    'Lainnya': {'fill': Color(0xFFDDD6FE), 'stroke': Color(0xFF5B21B6)},
  };

  @override
  Widget build(BuildContext context) {
    // LOGIKA NAVIGASI DITANAM DI SINI (SEKALI TULIS UNTUK SELAMANYA)
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailArtikelScreen(
              title: data.title,
              imageUrl: data.imageUrl,
              author: data.author,
              date: data.date,
              tags: data.tags,
              content: data.content,
            ),
          ),
        );
      },
      child: Card(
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
                child: data.imageUrl.startsWith('http')
                    ? Image.network(data.imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover)
                    : Image.asset(data.imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover),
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
                      final style = tagStyles[t] ?? tagStyles['Lainnya']!;
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: style['fill'],
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: style['stroke']!),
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
                      Row(children: [
                        Text(data.date, style: TextStyle(color: Colors.grey, fontSize: 12)),
                        SizedBox(width: 8),
                        Image.asset('assets/icons/save.png', width: 28, height: 28, errorBuilder: (c,o,s) => Icon(Icons.bookmark_border)),
                      ])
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

// ================= VIDEO CARD (PINTAR) =================
class VideoCard extends StatelessWidget {
  final VideoModel data; // Menerima object Model

  const VideoCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoTampilPage(
              title: data.title,
              thumbnailUrl: data.thumbnailUrl,
            ),
          ),
        );
      },
      child: Card(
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
                  child: data.thumbnailUrl.startsWith('http')
                      ? Image.network(data.thumbnailUrl, width: double.infinity, height: 180, fit: BoxFit.cover)
                      : Image.asset(data.thumbnailUrl, width: double.infinity, height: 180, fit: BoxFit.cover),
                ),
                Positioned(
                  bottom: 8, right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(data.duration, style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3)),
                  SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}