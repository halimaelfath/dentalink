import 'package:flutter/material.dart';
import 'package:dentalink/core/services/article_api_service.dart';
import 'package:dentalink/core/services/video_api_service.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/services/auth_service.dart';

// --- HELPER UNTUK UKURAN CAROUSEL ---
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
  // Callback untuk navigasi dari tombol 'Selengkapnya' atau Menu
  final VoidCallback? onGoToArticles;
  final VoidCallback? onGoToVideos;
  final VoidCallback? onGoToEducation;

  const PatientHomeScreen({
    super.key,
    this.onGoToArticles,
    this.onGoToVideos,
    this.onGoToEducation,
  });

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
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const _HeaderBackground(),
                    const SafeArea(child: _HeaderContent()),
                  ],
                ),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 21.0),
                  child: _MenuButtons(onGoToEducation: onGoToEducation),
                ),
                const SizedBox(height: 24),
                const _PromotionSection(),
                const SizedBox(height: 20),
                
                // Mengirim callback onGoToArticles ke section artikel
                _ArtikelSection(onGoToArticles: onGoToArticles),
                
                const SizedBox(height: 20),

                // Mengirim callback onGoToVideos ke section video
                _VideoEdukasiSection(onGoToVideos: onGoToVideos),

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
// ARTIKEL DENTALINK (API + CAROUSEL STYLE)
//
class _ArtikelSection extends StatefulWidget {
  final VoidCallback? onGoToArticles;
  const _ArtikelSection({this.onGoToArticles});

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

    const double fixedSectionHeight = 390;

    return Column(
      children: [
        // Header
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
                  // Prioritaskan callback dari Home (Navigasi Tab), fallback ke push biasa
                  if (widget.onGoToArticles != null) {
                    widget.onGoToArticles!();
                  } else {
                    Navigator.pushNamed(context, '/artikel');
                  }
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
        
        // Carousel List
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            height: fixedSectionHeight,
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
                final int displayCount = articles.length > 3 ? 3 : articles.length;
                return PageView.builder(
                  controller: PageController(viewportFraction: viewportFraction),
                  padEnds: false,
                  itemCount: displayCount,
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    // Logic Carousel: Align TopCenter + Padding Kanan (kecuali item terakhir)
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == displayCount - 1 ? 0 : 16,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: ArticleCard(data: article),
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

//
// VIDEO EDUKASI (API + CAROUSEL STYLE)
//
class _VideoEdukasiSection extends StatefulWidget {
  final VoidCallback? onGoToVideos;
  const _VideoEdukasiSection({super.key, this.onGoToVideos});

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

    const double fixedSectionHeight = 260;

    return Column(
      children: [
        // Header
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
                  if (widget.onGoToVideos != null) {
                    widget.onGoToVideos!();
                  } else {
                    Navigator.pushNamed(context, '/video');
                  }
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
        // Carousel List Video
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            height: fixedSectionHeight,
            width: double.infinity,
            child: FutureBuilder<List<VideoModel>>(
              future: futureVideos,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No videos available'));
                }

                final videos = snapshot.data!;
                final int displayCount = videos.length > 3 ? 3 : videos.length;

                return PageView.builder(
                  controller: PageController(viewportFraction: viewportFraction),
                  padEnds: false,
                  itemCount: displayCount,
                  itemBuilder: (context, index) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == videos.length - 1 ? 0 : 16,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: VideoCard(data: videos[index]),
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

// LATAR BELAKANG HEADER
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

// KONTEN HEADER (LOGO & PROFIL)
class _HeaderContent extends StatefulWidget {
  const _HeaderContent();
  @override
  State<_HeaderContent> createState() => _HeaderContentState();
}

class _HeaderContentState extends State<_HeaderContent> {
  final AuthService _authService = AuthService();
  String _userName = 'Pengguna';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // Pastikan auth data sudah di-load
    await _authService.loadAuthData();
    
    if (mounted) {
      final user = _authService.getCurrentUser();
      setState(() {
        _userName = user?.name ?? 'Pengguna';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 29,
                  height: 29.0,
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
              const Spacer(),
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
          const SizedBox(height: 79),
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
                      Text(
                        _userName,
                        style: const TextStyle(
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

// KARTU DENTA POINT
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

// MENU BUTTONS
class _MenuButtons extends StatelessWidget {
  final VoidCallback? onGoToEducation;
  const _MenuButtons({this.onGoToEducation});

  @override
  Widget build(BuildContext context) {
    const double spacing = 12.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(Icons.calendar_month_outlined, color: Colors.white, size: 26.0),
                text: "Booking Klinik",
                onTap: () { Navigator.pushNamed(context, '/booking-klinik'); },
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 26.0),
                text: "Konsultasi",
                onTap: () { Navigator.pushNamed(context, '/consultation'); },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(Icons.auto_awesome_outlined, color: Colors.white, size: 26.0),
                text: "Denta AI",
                onTap: () { Navigator.pushNamed(context, '/diagnosis'); },
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: _StyledMenuButton(
                icon: const Icon(Icons.school_outlined, color: Colors.white, size: 26.0),
                text: "Edukasi",
                onTap: () {
                  if (onGoToEducation != null) {
                    onGoToEducation!();
                  }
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
  const _StyledMenuButton({required this.icon, required this.text, required this.onTap});
  @override
  Widget build(BuildContext context) {
    const double buttonHeight = 51.0;
    return Container(
      height: buttonHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.blue, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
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
                  width: buttonHeight,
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
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        text,
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.blue,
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

// PROMOSI
class _PromotionSection extends StatelessWidget {
  const _PromotionSection();
  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);
    final List<String> promotionImages = ['assets/artikel1.jpg', 'assets/artikel2.jpg', 'assets/artikel3.jpg'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            width: 361,
            child: Row(
              children: [
                const Text("Promosi", style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(width: 12),
                Expanded(child: Container(height: 1.8, color: Colors.blue)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            height: 149,
            width: double.infinity,
            child: PageView.builder(
              controller: PageController(viewportFraction: viewportFraction),
              padEnds: false,
              itemCount: promotionImages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(right: index == promotionImages.length - 1 ? 0 : 16),
                    child: SizedBox(
                      width: cardWidth,
                      child: Container(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.0), color: const Color(0xFFD9D9D9)),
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
                                  gradient: const LinearGradient(colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                ),
                                child: const Center(child: Icon(Icons.image_not_supported, color: Colors.white, size: 48)),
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
      ],
    );
  }
}