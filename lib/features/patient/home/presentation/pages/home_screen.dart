// ...existing code...
import 'package:flutter/material.dart';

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
class _ArtikelSection extends StatelessWidget {
  const _ArtikelSection();

  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);
    // Data dummy untuk artikel, bisa diganti dengan data dari internet nanti
    final List<Map<String, dynamic>> articles = [
      {
        'image': 'assets/artikel3.jpg', // Gambar disesuaikan dengan judul
        'title': 'Cara Merawat Gigi Sensitif Agar Tidak Kambuh Lagi',
        'tags': ['Perawatan Gigi', 'Saran Dokter'],
      },
      {
        'image': 'assets/artikel1.jpg', // Gambar disesuaikan dengan judul
        'title': '5 Makanan yang Baik untuk Kesehatan Gusi Anda',
        'tags': ['Nutrisi'],
      },
      {
        'image': 'assets/artikel2.jpg', // Gambar disesuaikan dengan judul
        'title': 'Kapan Waktu yang Tepat untuk Memasang Kawat Gigi?',
        'tags': ['Ortodonti'],
      },
    ];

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
            height: 258, // Tinggi sesuai permintaan
            width: double.infinity,
            child: PageView.builder(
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
            ),
          ),
        ),
      ],
    );
  }
}

// Widget untuk setiap kartu artikel
class _ArtikelCard extends StatelessWidget {
  final double width;
  final Map<String, dynamic> article;

  const _ArtikelCard({required this.width, required this.article});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, '/notification-detail');
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: Colors.grey.shade300, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Artikel
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16.0)),
              child: SizedBox(
                width: double.infinity,
                height: 150, // Tinggi gambar (bagian dari total 258)
                child: Image.asset(
                  article['image']!,
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 150,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_not_supported),
                  ),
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
                    children: (article['tags'] as List<String>)
                        .map((tag) => _ArticleTagChip(label: tag))
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article['title']!,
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
    switch (label.toLowerCase()) {
      case 'perawatan gigi':
        return (
          background: Colors.orange.shade50,
          foreground: Colors.orange.shade800
        );
      case 'saran dokter':
        return (
          background: Colors.blue.shade50,
          foreground: Colors.blue.shade800
        );
      case 'nutrisi':
        return (
          background: Colors.green.shade50,
          foreground: Colors.green.shade800
        );
      case 'ortodonti':
        return (
          background: Colors.purple.shade50,
          foreground: Colors.purple.shade800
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
class _VideoEdukasiSection extends StatelessWidget {
  const _VideoEdukasiSection();

  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);
    // Data dummy untuk video, bisa diganti dengan data dari internet nanti
    final List<Map<String, String>> videos = [
      {
        'image': 'assets/video1.jpg',
        'title': 'Video: Teknik Menyikat Gigi yang Benar',
      },
      {
        'image': 'assets/video2.jpg',
        'title': 'Video: Mengenal Prosedur Scaling Gigi',
      },
      {
        'image': 'assets/video3.jpg',
        'title': 'Video: Apa itu Gigi Bungsu dan Kapan Harus Dicabut?',
      },
    ];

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
                  // TODO: Navigasi ke halaman daftar video lengkap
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
            height: 191, // Tinggi sesuai permintaan
            width: double.infinity,
            child: PageView.builder(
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
            ),
          ),
        ),
      ],
    );
  }
}

// Widget untuk setiap kartu video
class _VideoCard extends StatelessWidget {
  final double width;
  final Map<String, String> video;

  const _VideoCard({required this.width, required this.video});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.grey.shade300, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Thumbnail dengan ikon play
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16.0)),
                child: SizedBox(
                  width: double.infinity,
                  height: 140, // Tinggi gambar (bagian dari total 191)
                  child: Image.asset(
                    video['image']!,
                    width: double.infinity,
                    height: 140,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: double.infinity,
                      height: 140,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.videocam_off_outlined),
                    ),
                  ),
                ),
              ),
              // Ikon Play
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ],
          ),
          // Judul Video
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  video['title']!,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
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