import 'package:flutter/material.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _loadAuthData();
  }

  Future<void> _loadAuthData() async {
    // Load auth data sebelum navigasi
    await AuthService().loadAuthData();
    
    if (!mounted) return;
    
    // Delay untuk splash screen effect
    await Future.delayed(const Duration(seconds: 2));
    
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
        child: Image.asset(
          "assets/images/logo.png",
          width: 160,
        ),
      ),
    );
  }
}
