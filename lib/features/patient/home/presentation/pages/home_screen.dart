import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dentalink/core/providers/user_provider.dart';
import 'package:dentalink/core/services/article_service.dart';
import 'package:dentalink/core/services/video_service.dart';
import 'package:dentalink/core/services/banner_service.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:dentalink/core/models/banner_model.dart';
import 'package:dentalink/core/widgets/banner_card.dart';
import '../../../profile/presentation/pages/identity_screen.dart';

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
  final VoidCallback? onGoToConsultation;

  const PatientHomeScreen({
    super.key,
    this.onGoToArticles,
    this.onGoToVideos,
    this.onGoToEducation,
    this.onGoToConsultation,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          // Trigger refresh for UserProvider (Profile & Points)
          await Provider.of<UserProvider>(
            context,
            listen: false,
          ).fetchUserProfile();
          // Note: Other sections (Banner, Articles, Videos) handle their own state
          // and might need their own refresh logic if they weren't using FutureBuilders with internal state.
          // But refreshing the main User Profile is usually what's critical for points.
        },
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // Ensure scroll works even if content is short
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER & DENTA POINT ---
              Column(
                children: [
                  // ... content ...
                  // Menggunakan Container agar background mengikuti tinggi konten (Respnsif)
                  Container(
                    width: double.infinity,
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
                    child: const SafeArea(
                      bottom: false,
                      child: Padding(
                        // Padding bawah ekstra untuk memberi ruang overlap kartu DentaPoint
                        padding: EdgeInsets.only(bottom: 60),
                        child: _HeaderContent(),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -40), // Naikkan kartu lebih tinggi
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
                    child: _MenuButtons(
                      onGoToEducation: onGoToEducation,
                      onGoToConsultation: onGoToConsultation,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _BannerSection(),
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
      ),
    );
  }
}

// BANNER
class _BannerSection extends StatefulWidget {
  const _BannerSection();

  @override
  State<_BannerSection> createState() => _BannerSectionState();
}

class _BannerSectionState extends State<_BannerSection> {
  late Future<List<BannerModel>> futureBanners;
  final BannerApiService _apiService = BannerApiService();

  @override
  void initState() {
    super.initState();
    futureBanners = _apiService.fetchBanners();
  }

  @override
  Widget build(BuildContext context) {
    final double cardWidth = _sectionItemWidth(context);
    final double viewportFraction = _sectionViewportFraction(context);

    const double fixedSectionHeight = 180;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 21.0),
          child: SizedBox(
            width: 361,
            child: Row(
              children: [
                const Text(
                  "Banner",
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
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
            height: fixedSectionHeight,
            width: double.infinity,
            child: FutureBuilder<List<BannerModel>>(
              future: futureBanners,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No banners available.'));
                }

                final banners = snapshot.data!;
                return PageView.builder(
                  controller: PageController(
                    viewportFraction: viewportFraction,
                  ),
                  padEnds: false,
                  itemCount: banners.length,
                  itemBuilder: (context, index) {
                    final banner = banners[index];
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == banners.length - 1 ? 0 : 16,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: BannerCard(data: banner),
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

    const double fixedSectionHeight = 360;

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
                    Icon(Icons.arrow_forward_ios, color: Colors.blue, size: 12),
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
                final int displayCount = articles.length > 3
                    ? 3
                    : articles.length;
                return PageView.builder(
                  controller: PageController(
                    viewportFraction: viewportFraction,
                  ),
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
                          child: ArticleCard(
                            data: article,
                            showSaveButton: true,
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

//
// VIDEO EDUKASI (API + CAROUSEL STYLE)
//
class _VideoEdukasiSection extends StatefulWidget {
  final VoidCallback? onGoToVideos;
  const _VideoEdukasiSection({this.onGoToVideos});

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

    const double fixedSectionHeight = 280;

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
                    Icon(Icons.arrow_forward_ios, color: Colors.blue, size: 12),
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
                  controller: PageController(
                    viewportFraction: viewportFraction,
                  ),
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

// KONTEN HEADER (LOGO & PROFIL)
class _HeaderContent extends StatefulWidget {
  const _HeaderContent();
  @override
  State<_HeaderContent> createState() => _HeaderContentState();
}

class _HeaderContentState extends State<_HeaderContent> {
  @override
  void initState() {
    super.initState();
    // Load data via Provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      if (userProvider.patient == null) {
        userProvider.fetchUserProfile();
      }
    });
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const UserIdentityScreen()),
    ).then((_) {
      // Refresh user data when returning from profile
      if (mounted) {
        Provider.of<UserProvider>(context, listen: false).fetchUserProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Helper cek URL valid
    bool isValidUrl(String? url) {
      return url != null && url.isNotEmpty && url.startsWith('http');
    }

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final userName = userProvider.userName;
        final userProfileImage = userProvider.userProfileImage;
        final isLoading = userProvider.isLoading;

        return Padding(
          padding: const EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LOGO & NOTIFIKASI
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
                          color: Colors.white.withValues(alpha: 0.9),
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

              const SizedBox(height: 80),

              // FOTO PROFIL & NAMA (MENGGUNAKAN DATA DARI USER PROVIDER)
              InkWell(
                onTap: _navigateToProfile, // Panggil fungsi navigasi di sini
                borderRadius: BorderRadius.circular(30), // Efek klik membulat
                child: Padding(
                  padding: const EdgeInsets.only(left: 9.0),
                  child: Row(
                    children: [
                      // FOTO PROFIL
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          image: (!isLoading && isValidUrl(userProfileImage))
                              ? DecorationImage(
                                  image: NetworkImage(userProfileImage!),
                                  fit: BoxFit.cover,
                                  onError: (exception, stackTrace) {
                                    debugPrint(
                                      "Gagal load gambar home: $exception",
                                    );
                                  },
                                )
                              : null,
                        ),
                        child: isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(10.0),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : (isValidUrl(userProfileImage)
                                  ? null
                                  : const Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.blue,
                                    )),
                      ),

                      const SizedBox(width: 20),

                      // NAMA USER
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Selamat Datang,",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 15,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            isLoading
                                ? Container(
                                    width: 100,
                                    height: 20,
                                    margin: const EdgeInsets.only(top: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.3,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  )
                                : Text(
                                    userName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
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
              ),
            ],
          ),
        );
      },
    );
  }
}

// KARTU DENTA POINT
// KARTU DENTA POINT (UPDATED: Layout Fix + Service Integration)
class _DentaPointCard extends StatelessWidget {
  const _DentaPointCard();

  String _formatCurrency(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, provider, child) {
        final points = provider.patient?.points ?? 0;
        final isLoading = provider.isLoading && provider.patient == null;

        return Container(
          constraints: const BoxConstraints(minHeight: 116),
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
                color: const Color(0xFF2158A1).withValues(alpha: 0.3),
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
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatCurrency(points),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontFamily: 'InstrumentSans',
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "Denta Point",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                                fontFamily: 'InstrumentSans',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),

              // ---------------------------------------------
              const SizedBox(height: 10),

              // Tombol Tukar Poin
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () async {
                    await Navigator.pushNamed(context, '/denta-points');
                    // Refresh global user data (Provider) saat kembali
                    if (context.mounted) {
                      context.read<UserProvider>().fetchUserProfile();
                    }
                  },
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          "Tukar Poin menjadi Voucher",
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 11,
                            fontFamily: 'InstrumentSans',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blue,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// MENU BUTTONS
class _MenuButtons extends StatelessWidget {
  final VoidCallback? onGoToEducation;
  final VoidCallback? onGoToConsultation;
  const _MenuButtons({this.onGoToEducation, this.onGoToConsultation});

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
                  if (onGoToConsultation != null) {
                    onGoToConsultation!();
                  } else {
                    Navigator.pushNamed(context, '/consultation');
                  }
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
                  Icons.auto_awesome_outlined,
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
  const _StyledMenuButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });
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
            color: Colors.black.withValues(alpha: 0.25),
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
