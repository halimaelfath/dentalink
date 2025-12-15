import 'package:flutter/material.dart';
import '../../../layouts/navbar.dart'; // Import MainPage untuk navigasi dengan navbar
import '/core/services/booking_schedule_service.dart';
import '/features/patient/booking/booking_schedule_model/booking_schedule_model.dart';
import '/features/patient/booking/presentation/pages/scheduled_detail_booking_screen.dart';

class BookingBerhasilPage extends StatefulWidget {
  const BookingBerhasilPage({super.key});

  @override
  State<BookingBerhasilPage> createState() => _BookingBerhasilPageState();
}

class _BookingBerhasilPageState extends State<BookingBerhasilPage>
    with TickerProviderStateMixin {
  late AnimationController _checkmarkController;
  late Animation<double> _checkmarkScaleAnimation;
  late Animation<double> _checkmarkOpacityAnimation;

  // Animasi untuk lingkaran luar (ripple effect)
  late Animation<double> _outerCircleScaleAnimation;
  late Animation<double> _outerCircleOpacityAnimation;

  late AnimationController _starsController;
  late final List<AnimationController> _starControllers = [];
  late final List<Animation<double>> _starScaleAnimations = [];
  late final List<Animation<double>> _starPositionAnimations = [];
  late final List<Animation<double>> _starOpacityAnimations = [];

  // Animasi sparkle berkelanjutan untuk bintang
  late AnimationController _sparkleController;
  late Animation<double> _sparkleAnimation;

  final BookingService _bookingService = BookingService();
  bool _isFetchingDetail = false;

  // Posisi akhir bintang (keluar dari centang)
  final List<Offset> _starFinalPositions = [
    const Offset(-50, -50), // Top-left
    const Offset(50, -40), // Top-right
    const Offset(-40, 50), // Bottom-left
    const Offset(45, 45), // Bottom-right
  ];

  @override
  void initState() {
    super.initState();

    // 1. Animasi Checkmark - Pop up dari kecil ke besar dengan efek elastic yang lebih dramatis
    _checkmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Animasi scale dari 0 ke 1.2 lalu kembali ke 1.0 untuk efek overshoot
    _checkmarkScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_checkmarkController);

    _checkmarkOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _checkmarkController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Animasi lingkaran luar - efek ripple yang lebih besar
    _outerCircleScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _checkmarkController, curve: Curves.easeOut),
    );

    _outerCircleOpacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 0.3,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.3,
          end: 0.2,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_checkmarkController);

    // 2. Animasi Bintang - Keluar dari centang dengan delay berbeda
    _starsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Buat animasi untuk setiap bintang
    for (int i = 0; i < 4; i++) {
      final starController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800),
      );

      // Scale animation untuk efek pop
      final scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: starController, curve: Curves.elasticOut),
      );

      // Position animation - dari center ke posisi akhir
      final positionAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: starController, curve: Curves.easeOutCubic),
      );

      // Opacity animation
      final opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: starController,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
        ),
      );

      _starControllers.add(starController);
      _starScaleAnimations.add(scaleAnimation);
      _starPositionAnimations.add(positionAnimation);
      _starOpacityAnimations.add(opacityAnimation);

      // Start animasi dengan delay berbeda untuk setiap bintang
      Future.delayed(Duration(milliseconds: 600 + (i * 150)), () {
        if (mounted) {
          starController.forward();
        }
      });
    }

    // Start checkmark animation
    _checkmarkController.forward();

    // 3. Animasi Sparkle berkelanjutan untuk bintang (kelap-kelip)
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _sparkleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _sparkleController, curve: Curves.easeInOut),
    );

    // Start sparkle animation setelah bintang muncul (delay 1.5 detik)
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _sparkleController.repeat(reverse: true);
      }
    });
  }

  Future<void> _goToLatestBookedDetail() async {
    if (_isFetchingDetail) return;
    setState(() {
      _isFetchingDetail = true;
    });

    try {
      final bookings = await _bookingService.getMyBookings();
      final scheduled = bookings
          .where((b) => b.status == BookingStatus.terjadwal)
          .toList();

      if (scheduled.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Belum ada booking berstatus booked")),
          );
        }
        return;
      }

      DateTime? parseDateTime(Booking bk) {
        try {
          final date = DateTime.tryParse(bk.date);
          if (date == null) return null;
          final parts = bk.time.split(':');
          return DateTime(
            date.year,
            date.month,
            date.day,
            int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 0,
            int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0,
          );
        } catch (_) {
          return null;
        }
      }

      Booking pickLatest(Booking a, Booking b) {
        final da = parseDateTime(a);
        final db = parseDateTime(b);
        if (da != null && db != null) {
          return da.isAfter(db) ? a : b;
        }
        return a.id >= b.id ? a : b;
      }

      final latest = scheduled.reduce(pickLatest);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ScheduledDetailBookingScreen(booking: latest),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuka detail booking: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingDetail = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _checkmarkController.dispose();
    _starsController.dispose();
    _sparkleController.dispose();
    for (var controller in _starControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Tidak perlu AppBar, kita pakai full body gradient
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2158A1), // Biru Tua
              Color(0xFF4DAFFF), // Biru Muda
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(), // Dorong konten ke tengah vertikal
                // 1. JUDUL & SUBJUDUL
                const Text(
                  "Booking Berhasil",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Detail Booking Dapat Dilihat di Menu Booking",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 50),

                // 2. IKON CENTANG & HIASAN (Sparkles) dengan Animasi
                SizedBox(
                  height: 200,
                  width: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Bintang-bintang yang keluar dari centang
                      ...List.generate(4, (index) {
                        return AnimatedBuilder(
                          animation: Listenable.merge([
                            _starPositionAnimations[index],
                            _sparkleAnimation,
                          ]),
                          builder: (context, child) {
                            final position = Offset.lerp(
                              Offset.zero,
                              _starFinalPositions[index],
                              _starPositionAnimations[index].value,
                            )!;

                            // Efek sparkle hanya aktif setelah bintang sudah di posisi akhir
                            final sparkleScale =
                                _starPositionAnimations[index].value >= 0.8
                                ? _sparkleAnimation.value
                                : 1.0;

                            return Positioned(
                              left: 100 + position.dx - 12,
                              top: 100 + position.dy - 12,
                              child: FadeTransition(
                                opacity: _starOpacityAnimations[index],
                                child: ScaleTransition(
                                  scale: _starScaleAnimations[index],
                                  child: Transform.scale(
                                    scale: sparkleScale,
                                    child: Icon(
                                      index % 2 == 0
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      size: index == 1
                                          ? 28
                                          : (index == 3 ? 18 : 22),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }),

                      // Lingkaran Luar (Transparan) dengan animasi ripple
                      FadeTransition(
                        opacity: _outerCircleOpacityAnimation,
                        child: ScaleTransition(
                          scale: _outerCircleScaleAnimation,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),

                      // Lingkaran Dalam (Biru Muda Solid) dengan Centang - Animasi Pop Up
                      FadeTransition(
                        opacity: _checkmarkOpacityAnimation,
                        child: ScaleTransition(
                          scale: _checkmarkScaleAnimation,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFF4DAFFF),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 50,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(), // Dorong tombol ke bawah
                // 3. TOMBOL AKSI

                // Tombol: Lihat Detail Booking
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isFetchingDetail
                        ? null
                        : _goToLatestBookedDetail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(
                        0xFF2158A1,
                      ), // Warna teks biru
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isFetchingDetail
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            "Lihat Detail Booking",
                            style: TextStyle(
                              fontFamily: 'Instrument Sans',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // Tombol: Selesai
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // --- NAVIGASI KEMBALI KE MAIN PAGE DENGAN TAB BOOKING AKTIF ---
                      // Menghapus semua history page sebelumnya dan kembali ke MainPage dengan tab booking (index 2)
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainPage(initialIndex: 2),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2158A1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Selesai",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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

// --- PLACEHOLDER PAGE (UNTUK TEMANMU) ---
// Kelas ini cuma buat penanda biar kode kamu gk error.
// Nanti temanmu yg merge bisa menghapus kelas ini dan mengarahkan
// navigasi di atas ke page asli buatan dia.
class PlaceholderDetailPage extends StatelessWidget {
  const PlaceholderDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Booking (Teman)")),
      body: const Center(
        child: Text("Nanti di-merge dengan page buatan teman di sini."),
      ),
    );
  }
}
