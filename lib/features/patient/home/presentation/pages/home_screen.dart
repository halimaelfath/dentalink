// ...existing code...
import 'package:dentalink/features/patient/video/presentation/pages/video_show.dart';
import 'package:flutter/material.dart';
import 'package:dentalink/core/services/article_api_service.dart';
import 'package:dentalink/core/services/video_api_service.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/features/patient/article/presentation/pages/article_show.dart';
import 'package:google_fonts/google_fonts.dart';

double _sectionItemWidth(BuildContext context) {
  final double screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth <= 0) {
    return 0;
  }
  return screenWidth * 0.9;
}

double _sectionViewportFraction(BuildContext context) {
  final double screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth <= 0) {
    return 1;
  }
  final double fraction = _sectionItemWidth(context) / screenWidth;
  return fraction.clamp(0.0, 1.0);
}

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER & DENTA POINT ---
            Column(
              children: [
                // Header dengan background biru dan konten
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const _HeaderBackground(),
                    const SafeArea(child: _HeaderContent()),
                  ],
                ),

                // Denta Point Card di bawah header dengan sedikit overlap
                Transform.translate(
                  offset: const Offset(0, -25),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 21.0),
                    child: const _DentaPointCard(),
                  ),
                ),
              ],
            ),

            // --- MENU DAN PROMOSI ---
            // Jarak dihilangkan agar menu lebih dekat ke kartu Denta Point
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 21.0),
                  child: _MenuButtons(),
                ),
                const SizedBox(height: 24),
                const _PromotionSection(),
                const SizedBox(height: 20),
                const _ArtikelSection(), // <-- Tambahkan section artikel baru
                const SizedBox(height: 20),
                const _VideoEdukasiSection(), // <-- Tambahkan section video baru
                const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//
// 6️⃣ ARTIKEL DENTALINK
//
class _ArtikelSection extends StatefulWidget {
  const _ArtikelSection();

  @override
  State<_ArtikelSection> createState() => _ArtikelSectionState();
}

class _ArtikelSectionState extends State<_ArtikelSection> {
  late Future<List<ArticleModel>> futureArticles;
  final ArticleApiService _apiService = ArticleApiService();

  @override
  void initState() {
    super.initState();
    futureArticles = _apiService.fetchArticles();
  }

  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);

    return Column(
      children: [
        // Header untuk section artikel
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Artikel Dentalink",
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              InkWell(
                onTap: () {
                  // Navigasi ke halaman daftar artikel lengkap
                  Navigator.pushNamed(context, '/artikel');
                },
                child: const Row(
                  children: [
                    Text(
                      "Selengkapnya",
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.blue, size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Daftar artikel yang bisa di-scroll
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            height: 258,
            width: double.infinity,
            child: FutureBuilder<List<ArticleModel>>(
              future: futureArticles,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Tidak ada artikel'));
                }

                final articles = snapshot.data!;
                return PageView.builder(
                  controller: PageController(viewportFraction: viewportFraction),
                  padEnds: false,
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == articles.length - 1 ? 0 : 16,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: _ArtikelCard(
                            width: cardWidth,
                            article: articles[index],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}



// Widget untuk setiap kartu artikel
class _ArtikelCard extends StatefulWidget {
  final double width;
  final ArticleModel article;

  const _ArtikelCard({required this.width, required this.article});

  @override
  State<_ArtikelCard> createState() => _ArtikelCardState();
}

class _ArtikelCardState extends State<_ArtikelCard> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => const Center(child: CircularProgressIndicator()),
        );

        try {
          final detail =
              await ArticleApiService().fetchArticleDetail(widget.article.id);
          if (!mounted) return;
          Navigator.pop(context); // Close dialog
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailArtikelScreen(article: detail),
            ),
          );
        } catch (e) {
          if (!mounted) return;
          Navigator.pop(context); // Close dialog
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Gagal memuat artikel: $e")));
        }
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        width: widget.width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: Colors.grey.shade300, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Artikel dengan Tombol Simpan
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16.0)),
              child: SizedBox(
                width: double.infinity,
                height: 150, // Tinggi gambar (bagian dari total 258)
                child: (widget.article.imageUrl.isNotEmpty)
                    ? Image.network(
                        widget.article.imageUrl,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          width: double.infinity,
                          height: 150,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        height: 150,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported),
                      ),
              ),
            ),
            // Konten Teks
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: widget.article.tags
                        .map((tag) => _ArticleTagChip(label: tag))
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.article.title,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget untuk tag/chip artikel
class _ArticleTagChip extends StatelessWidget {
  final String label;

  const _ArticleTagChip({required this.label});

  // Helper untuk mendapatkan warna berdasarkan label tag
  ({Color background, Color foreground}) _getColors() {
    switch (label) {
      case 'Kesehatan Gigi':
        return (
          background: const Color(0xFFA7F3D0),
          foreground: const Color(0xFF065F46)
        );
      case 'Tips dan Trik':
        return (
          background: const Color(0xFFFDE68A),
          foreground: const Color(0xFFB45309)
        );
      case 'Saran Dokter':
        return (
          background: const Color(0xFFBAE6FD),
          foreground: const Color(0xFF1E3A8A)
        );
      case 'Penyakit':
        return (
          background: const Color(0xFFFECACA),
          foreground: const Color(0xFFB91C1C)
        );
      case 'Lainnya':
        return (
          background: const Color(0xFFDDD6FE),
          foreground: const Color(0xFF5B21B6)
        );
      default:
        return (
          background: Colors.grey.shade100,
          foreground: Colors.grey.shade800
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(20), // Bentuk tabung/kapsul
        border: Border.all(
          color: colors.foreground.withOpacity(0.5),
          width: 1.5, // Outline lebih tebal
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: colors.foreground,
        ),
      ),
    );
  }
}

//
// 7️⃣ VIDEO EDUKASI
//
class _VideoEdukasiSection extends StatefulWidget {
  const _VideoEdukasiSection();

  @override
  State<_VideoEdukasiSection> createState() => _VideoEdukasiSectionState();
}

class _VideoEdukasiSectionState extends State<_VideoEdukasiSection> {
  late Future<List<VideoModel>> futureVideos;
  final VideoApiService _apiService = VideoApiService();

  @override
  void initState() {
    super.initState();
    futureVideos = _apiService.fetchVideos();
  }

  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);

    return Column(
      children: [
        // Header untuk section video
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Video Edukasi",
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/video');
                },
                child: const Row(
                  children: [
                    Text(
                      "Selengkapnya",
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.blue, size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Daftar video yang bisa di-scroll
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            height: 191,
            width: double.infinity,
            child: FutureBuilder<List<VideoModel>>(
              future: futureVideos,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No videos available'),
                  );
                }

                final videos = snapshot.data!;
                return PageView.builder(
                  controller: PageController(viewportFraction: viewportFraction),
                  padEnds: false,
                  itemCount: videos.length,
                  itemBuilder: (context, index) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == videos.length - 1 ? 0 : 16,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: _VideoCard(
                            width: cardWidth,
                            video: videos[index],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}


// Widget untuk setiap kartu video
class _VideoCard extends StatefulWidget {
  final double width;
  final VideoModel video;

  const _VideoCard({required this.width, required this.video});

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  @override
  Widget build(BuildContext context) {
    // GESTURE DETECTOR LUAR (NAVIGASI KE NONTON)
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoTampilPage(video: widget.video),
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
            // --- THUMBNAIL VIDEO ---
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  child: SizedBox(
                    height: 140,
                    child: Image.network(
                      widget.video.thumbnailUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => Container(color: Colors.black),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),

            // --- BAGIAN JUDUL & ICON ---
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Judul
                  Expanded(
                    child: Text(
                      widget.video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


//
// 1️⃣ LATAR BELAKANG HEADER
//
class _HeaderBackground extends StatelessWidget {
  const _HeaderBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 228,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColorDark,
        image: const DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.cover,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
    );
  }
}

//
// 2️⃣ KONTEN HEADER (LOGO & PROFIL)
//
class _HeaderContent extends StatelessWidget {
  const _HeaderContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Nama App
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6.0), // Padding disesuaikan agar background tetap
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 29, // Ukuran logo diperkecil
                  height: 29.0, // Ukuran logo diperkecil
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Graha Dental App",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                      fontFamily: 'InstrumentSans',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Text(
                    "Dentalink",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const Spacer(), // Mendorong ikon ke kanan
              IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/notifications');
                },
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 79,
          ), // Jarak ditambah untuk menurunkan posisi profil
          // Profil Pengguna
          Padding(
            padding: const EdgeInsets.only(left: 9.0),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 24, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Selamat Datang,",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Text(
                        "Username235547",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//
// 3️⃣ KARTU DENTA POINT
//
class _DentaPointCard extends StatelessWidget {
  const _DentaPointCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 106,
      width: MediaQuery.of(context).size.width - 42,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2158A1), Color(0xFF84BCEA)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2158A1).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "DP",
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
            ),
          ),
          const Spacer(),
          Column(
            children: [
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text(
                      "20.000.000.000",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontFamily: 'InstrumentSans',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Denta Point",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontFamily: 'InstrumentSans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/denta-points');
                  },
                  child: Container(
                    height: 21,
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Tukar Poin menjadi Voucher",
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 9,
                            fontFamily: 'InstrumentSans',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blue,
                          size: 10,
                        ),
                      ],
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
// 4️⃣ MENU BUTTONS
//
class _MenuButtons extends StatelessWidget {
  const _MenuButtons();

  @override
  Widget build(BuildContext context) {
    const double spacing = 12.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Gunakan lebar penuh dari parent; tombol akan responsive menggunakan Expanded
        Row(
          children: [
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(
                  Icons.calendar_month_outlined,
                  color: Colors.white,
                  size: 26.0,
                ),
                text: "Booking Klinik",
                onTap: () {
                  Navigator.pushNamed(context, '/booking-klinik');
                },
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  color: Colors.white,
                  size: 26.0,
                ),
                text: "Konsultasi",
                onTap: () {
                  Navigator.pushNamed(context, '/consultation');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(
                  Icons.auto_awesome_outlined, // Ikon "Sparkle" untuk AI
                  color: Colors.white,
                  size: 26.0,
                ),
                text: "Denta AI",
                onTap: () {
                  Navigator.pushNamed(context, '/diagnosis');
                },
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(
                  Icons.school_outlined,
                  color: Colors.white,
                  size: 26.0,
                ),
                text: "Edukasi",
                onTap: () {
                  Navigator.pushNamed(context, '/education');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StyledMenuButton extends StatelessWidget {
  final Widget icon;
  final String text;
  final VoidCallback? onTap;

  const _StyledMenuButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double buttonHeight = 51.0; // Tinggi tombol diperbarui

    return Container(
      height: buttonHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: Colors.blue, // outline biru
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25), // shadow gelap
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Row(
              children: [
                Container(
                  width: buttonHeight, // make icon area square and proportional
                  height: buttonHeight,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(child: icon),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft, // teks ke kiri
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        text,
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.blue, // teks menggunakan warna biru
                          fontWeight: FontWeight.bold,
                          fontSize: 12.0,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//
// 5️⃣ PROMOSI
//
class _PromotionSection extends StatelessWidget {
  const _PromotionSection();

  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);
    // Data dummy untuk gambar promosi, bisa diganti dengan data dari internet nanti
    final List<String> promotionImages = [
      'assets/artikel1.jpg',
      'assets/artikel2.jpg',
      'assets/artikel3.jpg',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            width: 361, // Samakan lebar dengan kotak promosi
            child: Row(
              children: [
                const Text(
                  "Promosi",
                  style: TextStyle(
                    fontSize: 14.0, // Ukuran disamakan dengan teks menu
                    fontWeight: FontWeight.bold,
                    color: Colors.blue, // Warna diubah menjadi biru
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 1.8, // Ketebalan garis
                    color: Colors.blue, // Warna garis diubah menjadi biru
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            height: 149, // Ukuran tinggi diubah sesuai permintaan
            width: double.infinity,
            child: PageView.builder(
              controller: PageController(viewportFraction: viewportFraction),
              padEnds: false,
              itemCount: promotionImages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == promotionImages.length - 1 ? 0 : 16,
                    ),
                    child: SizedBox(
                      width: cardWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                          color: const Color(0xFFD9D9D9),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.0),
                          child: Image.asset(
                            promotionImages[index],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.0),
                                  color: const Color(0xFFD9D9D9),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF2158A1),
                                      Color(0xFF4DAFFF)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.white,
                                    size: 48,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ], // Penutup yang benar untuk Column
    );
  }
}
// ...existing code...