import 'package:flutter/material.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    // Setup Animation
    _controller = AnimationController(
  duration: const Duration(seconds: 1), // Durasi satu siklus (besar ke kecil)
      vsync: this,
    )..repeat(reverse: true); // Ulangi bolak-balik (besar-kecil-besar)

    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _loadAuthData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadAuthData() async {
    // Load auth data sebelum navigasi
    await AuthService().loadAuthData();
    
    if (!mounted) return;
    
    // Delay untuk splash screen effect (agak diperlama dikit biar animasinya kelihatan)
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;
    
    // Cek apakah user sudah login
    final authService = AuthService();
    final user = authService.getCurrentUser();
    
    if (user != null && authService.isLoggedIn()) {
      // User sudah login, navigasi langsung ke halaman utama berdasarkan role
      if (user.role == 'doctor' || user.roleName == 'dokter') {
        Navigator.pushReplacementNamed(context, '/doctor-home');
      } else {
        Navigator.pushReplacementNamed(context, '/main');
      }
    } else {
      // User belum login, navigasi ke welcome screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Image.asset(
            'assets/images/logo.png',
            width: 80, // Base width
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
