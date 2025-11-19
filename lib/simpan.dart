import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'artikel.dart' as artikel_widgets;
import 'video.dart' as video_widgets;

class SimpanPage extends StatelessWidget {
  const SimpanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER SAMA SEPERTI EDUKASI ==================
            _TopHeaderSaved(),

            const SizedBox(height: 12),

            // ===================== LIST CONTENT =====================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // SECTION: Artikel Tersimpan
                    Text(
                      "Artikel Tersimpan",
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        color: Color(0xFF2158A1),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Kumpulan artikel yang telah kamu simpan",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Color(0xFF2158A1),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),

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
                            date: "7 Januari 2025",
                            tags: ["Tips dan Trik"],
                          ),
                        ),
                        SizedBox(
                          width: 292,
                          child: artikel_widgets.ArticleCard(
                            imageUrl: 'assets/images/sample2.jpg',
                            title: 'Cara Mengurangi Stres dengan Mudah',
                            author: 'Admin',
                            date: "2 Januari 2025",
                            tags: ["Kesehatan"],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // SECTION: Video Tersimpan
                    Text(
                      "Video Tersimpan",
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        color: Color(0xFF2158A1),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Kumpulan video edukasi yang kamu simpan",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Color(0xFF2158A1),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),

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
                            date: '12 Maret 2025',
                          ),
                        ),
                        SizedBox(
                          width: 270,
                          child: video_widgets.VideoCard(
                            thumbnail: 'assets/images/video2.jpg',
                            title: 'Tutorial Napas Dalam untuk Relaksasi',
                            duration: '06:12',
                            author: 'Admin',
                            date: '20 Februari 2025',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 50),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ===========================
// HEADER SAMA SEPERTI EDUKASI
// ===========================
class _TopHeaderSaved extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 62, 16, 18),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage('assets/images/gradient_design.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.18),
            BlendMode.darken,
          ),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Disimpan",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
