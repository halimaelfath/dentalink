import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'package:dentalink/features/patient/home/presentation/pages/home_screen.dart';

class ReviewBerhasilPage extends StatefulWidget {
  const ReviewBerhasilPage({super.key});

  @override
  State<ReviewBerhasilPage> createState() => _ReviewBerhasilPageState();
}

class _ReviewBerhasilPageState extends State<ReviewBerhasilPage>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  late AnimationController _sparkleController;
  late Animation<double> _sparkleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Animasi Checkmark (Muncul dari 0 ke 1 dengan efek mental/elastic)
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );

    _scaleController.forward();

    // 2. Animasi Sparkles (Kelap-kelip)
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _sparkleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _sparkleController, curve: Curves.easeInOut),
    );

    _sparkleController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.darkBlue, // Menggunakan Constant (0xFF2158A1)
              AppColors.lightBlue, // Menggunakan Constant (0xFF4DAFFF)
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              // --- KONTEN UTAMA ---
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. Judul
                  Text(
                    'Review Berhasil',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // 2. Subjudul
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Text(
                      'Catatan Konsultasi Dapat dilihat di Tab Jadwal',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // 3. Animasi Icon Centang & Bintang
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Bintang-bintang (Sparkles)
                        Positioned(
                          left: 40,
                          top: 30,
                          child: ScaleTransition(
                            scale: _sparkleAnimation,
                            child: const Icon(
                              Icons.star,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 30,
                          top: 80,
                          child: ScaleTransition(
                            scale: _sparkleAnimation,
                            child: const Icon(
                              Icons.star_border,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 50,
                          bottom: 40,
                          child: ScaleTransition(
                            scale: _sparkleAnimation,
                            child: const Icon(
                              Icons.star,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ),
                        ),

                        // Lingkaran Utama dengan Centang
                        ScaleTransition(
                          scale: _scaleAnimation,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(15),
                              decoration: const BoxDecoration(
                                color: AppColors
                                    .lightBlue, // Menggunakan Constant (0xFF4DAFFF)
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 40,
                                weight: 4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // --- TOMBOL SELESAI ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PatientHomeScreen(),
                        ),
                        (route) => route.isFirst,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors
                          .darkBlue, // Menggunakan Constant (Teks Biru Tua)
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Selesai',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
