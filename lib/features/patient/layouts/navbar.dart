import 'package:flutter/material.dart';
// Impor halaman home
import '../features/home/presentation/pages/home_screen.dart';
import '../features/prescriptions/presentation/pages/resep_screen.dart';
import '../features/booking/presentation/pages/booking_schedule.dart';
import '../features/notifications/presentation/pages/notification_screen.dart';
import '../features/profile/presentation/pages/profile_screen.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Variabel ini untuk melacak tab mana yang sedang aktif
  int _selectedIndex = 0;

  // Daftar halaman/widget yang akan ditampilkan sesuai tab.
  // Dibuat sebagai instance variable (bukan static) untuk menghindari masalah state.

  // Fungsi yang akan dipanggil saat user menekan tab
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Pindahkan deklarasi daftar widget ke dalam build method.
    // Ini adalah perbaikan kunci untuk masalah 'Duplicate GlobalKey'.
    final List<Widget> widgetOptions = <Widget>[
      const PatientHomeScreen(),
      const ResepDokterPage(),
      const JadwalBookingScreen(),
      const NotificationScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      // Menggunakan IndexedStack untuk menjaga state setiap halaman saat berpindah tab
      body: IndexedStack(index: _selectedIndex, children: widgetOptions),

      // --- BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 90.0,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_outlined, Icons.home, 'Home', 0),
              _buildNavItem(
                Icons.receipt_long_outlined,
                Icons.receipt_long,
                'Resep',
                1,
              ),
              _buildNavItem(
                Icons.calendar_month_outlined,
                Icons.calendar_month,
                'Jadwal',
                2,
              ),
              _buildNavItem(
                Icons.notifications_none_outlined,
                Icons.notifications,
                'Notifikasi',
                3,
              ),
              _buildNavItem(Icons.person_outline, Icons.person, 'Profil', 4),
            ],
          ),
        ),
      ),
    );
  }

  /// Method untuk membangun setiap item navigasi.
  Widget _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final bool isSelected = _selectedIndex == index;

    // Jika item terpilih, tampilkan widget dengan latar belakang gradien.
    if (isSelected) {
      return Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 12.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Colors.blue[400]!,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(activeIcon, color: Colors.white, size: 28.0),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Jika item tidak terpilih, tampilkan widget biasa.
    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black, size: 28.0),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.black, fontSize: 14.0),
            ),
          ],
        ),
      ),
    );
  }
}
