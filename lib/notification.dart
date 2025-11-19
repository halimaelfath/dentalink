import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  // Warna utama
  static const Color _primaryBlue = Color(0xFF2158A1);
  static const Color _accentBlue = Color(0xFF4DAFFF);
  static const Color _backgroundColor = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🟦 Background gradasi biru dengan titik-titik dan lengkungan bawah
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(40),
                ),
                image: const DecorationImage(
                image: AssetImage('assets/images/frame.png'),
                fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Konten utama
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 55),
                _buildNotificationList(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        margin: const EdgeInsets.only(top: 40), 
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
  
            children: [
              const Text(
                'Notifikasi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                  children: [
                    TextSpan(text: 'Anda memiliki '),
                    TextSpan(
                      text: '2 ',
                      style: TextStyle(
                        color: Color(0xFF2158A1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: 'notifikasi ',
                      style: TextStyle(
                        color: Color(0xFF2158A1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: 'hari ini',
                      style: TextStyle(
                        color: Colors.white, // balik ke putih biasa
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.filter_list,
              color: Color(0xFF1258E3),
              size: 24,
            ),
          ),
        ],
      ),
      ), 
    );
  }

  Widget _buildNotificationList() {
    return Expanded(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _buildNotificationItem(
              title: 'Berhasil',
              subtitle: 'Booking telah berhasil',
              time: '30 Menit yang lalu',
              hasRedDot: true,
            ),
            Center(
              child: Container(
                width: 300,
                child: const Divider(
                  height: 1,
                  thickness: 0.3,
                  color: Colors.grey,
                ),
              ),
            ),
            _buildNotificationItem(
              title: 'Rangkuman Pemesanan',
              subtitle: 'Laporan Pemesanan',
              time: '3 Jam yang lalu',
              hasRedDot: true,
            ),
            Center(
              child: Container(
                width: 300,
                child: const Divider(
                  height: 1,
                  thickness: 0.3,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required String title,
    required String subtitle,
    required String time,
    required bool hasRedDot,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Image.asset(
            'assets/images/Btn-back.png',
            height: 60,
            width: 60,
             fit: BoxFit.contain,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
          color: Colors.black.withOpacity(0.2), // warna shadow
          blurRadius: 6, // lembutnya shadow
          spreadRadius: 1, // lebar sebaran
          offset: const Offset(0, -2), // arah ke atas
        ),
      ],
    ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem('assets/group_194.png', 0),
          _buildNavItem('assets/group_193.png', 1),
          _buildNavItem('assets/group_192.png', 2),
          _buildNavItem('assets/group_191.png', 3), // Aktif
          _buildNavItem('assets/group_190.png', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(String imagePath, int index) {
    final isActive = index == 3;
    return GestureDetector(
      onTap: () {
        debugPrint('Navigate to index: $index');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 8),
        child: Image.asset(
          imagePath,
          height: 60,
          width: 60,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.error_outline,
              color: isActive ? _primaryBlue : Colors.grey,
              size: 60,
            );
          },
        ),
      ),
    );
  }
}

// 🎨 Pola titik seperti pada gambar biru kiri
class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    const double dotRadius = 2.0;
    const double spacing = 28.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}