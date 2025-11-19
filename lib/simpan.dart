import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'artikel.dart' as artikel_widgets;
import 'video.dart' as video_widgets;
import 'edukasi_general.dart';
import 'artikel.dart';
import 'video.dart';

class SimpanPage extends StatelessWidget {
  const SimpanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width - 32;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            _TopHeaderSaved(),
            const SizedBox(height: 12),
            _FilterChipsSaved(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===================== ARTIKEL TERSIMPAN =====================
                    _SectionHeader(
                      title: "Artikel Tersimpan",
                      subtitle: "Kumpulan artikel yang telah kamu simpan",
                    ),
                    const SizedBox(height: 14),

                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: screenWidth,
                          child: artikel_widgets.ArticleCard(
                            imageUrl: 'assets/images/sample1.jpg',
                            title: 'Manfaat Teh Hijau untuk Kesehatan Tubuh',
                            author: 'Admin',
                            date: "7 Januari 2025",
                            tags: ["Tips dan Trik"],
                          ),
                        ),
                        SizedBox(
                          width: screenWidth,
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

                    // ===================== VIDEO TERSIMPAN =====================
                    _SectionHeader(
                      title: "Video Tersimpan",
                      subtitle: "Kumpulan video edukasi yang kamu simpan",
                    ),
                    const SizedBox(height: 14),

                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: screenWidth,
                          child: video_widgets.VideoCard(
                            thumbnail: 'assets/images/windows_xp_wallpaper.jpg',
                            title: 'Gerakan Workout 5 Menit',
                            duration: '08:24',
                            author: 'Admin',
                            date: '12 Maret 2025',
                          ),
                        ),
                        SizedBox(
                          width: screenWidth,
                          child: video_widgets.VideoCard(
                            thumbnail: 'assets/images/windows_xp_wallpaper.jpg',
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
            ),
          ],
        ),
      ),
    );
  }
}

//
// ===========================
// SECTION HEADER
// ===========================
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            color: const Color(0xFF2158A1),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFF2158A1),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

//
// ===========================
// HEADER ATAS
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE + FILTER BUTTON
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Edukasi',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                decoration: const BoxDecoration(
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

          const SizedBox(height: 12),

          // SEARCH BAR
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//
// ===========================
// FILTER CHIPS
// ===========================
class _FilterChipsSaved extends StatefulWidget {
  @override
  State<_FilterChipsSaved> createState() => _FilterChipsSavedState();
}

class _FilterChipsSavedState extends State<_FilterChipsSaved> {
  final List<String> chips = ['Semua', 'Artikel', 'Video', 'Disimpan'];
  int selectedIndex = 3; // Halaman ini = Disimpan

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      children: List.generate(chips.length, (i) {
        final isSelected = i == selectedIndex;

        return GestureDetector(
          onTap: () {
            setState(() => selectedIndex = i);

            switch (chips[i]) {
              case 'Semua':
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => EdukasiGeneralPage()));
                break;

              case 'Artikel':
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => ArtikelPage()));
                break;

              case 'Video':
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => VideoPage()));
                break;

              case 'Disimpan':
                break;
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: isSelected
                ? BoxDecoration(
                    color: const Color(0xFF2158A1),
                    borderRadius: BorderRadius.circular(25),
                  )
                : BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: const Color(0xFF1E3A8A)),
                  ),
            child: Text(
              chips[i],
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF1E3A8A),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        );
      }),
    );
  }
}
