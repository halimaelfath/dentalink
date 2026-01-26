import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../home/presentation/pages/home_screen.dart';
import '../consultation/presentation/pages/consultation_screen.dart';
import '../booking/presentation/pages/booking_schedule.dart';
import '../education/presentation/pages/education_root.dart'; // PENTING: Gunakan Root, bukan General
import '../profile/presentation/pages/profile_screen.dart';
import '../../../core/services/notification_tracker_service.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;

  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Variabel untuk melacak tab navbar utama
  late int _selectedIndex;

  // Variabel untuk melacak tab di dalam halaman Edukasi (0: General, 1: Artikel, dll)
  int _educationTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  // Fungsi yang dipanggil saat user menekan tab di bawah
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      // Jika user klik tab Edukasi (index 3) secara manual, reset ke sub-tab awal (General)
      if (index == 3) {
        _educationTabIndex = 0;
      }
    });
  }

  // Fungsi Khusus: Dipanggil dari Home untuk pindah ke Artikel
  void _goToEducationArticles() {
    setState(() {
      _selectedIndex = 3; // Pindah Navbar ke Edukasi
      _educationTabIndex = 1; // Pindah Tab Dalam ke Artikel
    });
  }

  // Fungsi Khusus: Dipanggil dari Home untuk pindah ke Video
  void _goToEducationVideos() {
    setState(() {
      _selectedIndex = 3; // Pindah Navbar ke Edukasi
      _educationTabIndex = 2; // Pindah Tab Dalam ke Video
    });
  }

  @override
  Widget build(BuildContext context) {
    // Daftar halaman
    final List<Widget> widgetOptions = <Widget>[
      // Index 0: Home
      PatientHomeScreen(
        onGoToArticles:
            _goToEducationArticles, // Pass fungsi callback ke Article
        onGoToVideos: _goToEducationVideos, // Pass fungsi callback ke Video
        onGoToEducation: () =>
            _onItemTapped(3), // Pass fungsi callback ke Education
        onGoToConsultation: () =>
            _onItemTapped(1), // Pass fungsi callback ke Konsultasi
      ),

      const ConsultationScreen(), // Index 1: Konsultasi

      const JadwalBookingScreen(), // Index 2: Booking
      // Index 3: Edukasi
      EducationRootPage(initialTabIndex: _educationTabIndex),

      const ProfileScreen(), // Index 4: Profil
    ];

    return Scaffold(
      // Menggunakan IndexedStack untuk menjaga state halaman saat berpindah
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
                // Menggunakan withValues agar kompatibel dengan versi Flutter baru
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
              _buildNavItemWithToothIcon('Konsultasi', 1),
              _buildNavItem(
                Icons.calendar_month_outlined,
                Icons.calendar_month,
                'Booking',
                2,
              ),
              _buildNavItem(Icons.school_outlined, Icons.school, 'Edukasi', 3),
              _buildNavItem(Icons.person_outline, Icons.person, 'Profil', 4),
            ],
          ),
        ),
      ),
    );
  }

  /// Method untuk membangun item navigasi dengan icon bubble chat.
  Widget _buildNavItemWithToothIcon(String label, int index) {
    return Consumer<NotificationTrackerService>(
      builder: (context, notificationService, child) {
        final bool isSelected = _selectedIndex == index;
        bool showRedDot = notificationService.hasUnreadConsultations;

        // Jika item terpilih, tampilkan widget dengan latar belakang gradien.
        if (isSelected) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 6.0,
                vertical: 8.0,
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 10.0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/navbar/tooth.png',
                            width: 24.0,
                            height: 24.0,
                            color: Colors.white,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.error,
                                color: Colors.white,
                                size: 20.0,
                              );
                            },
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.0,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Show red dot if there are unread messages
                    if (showRedDot)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        // Jika item tidak terpilih, tampilkan widget biasa dengan icon gigi outline.
        return Expanded(
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: () => _onItemTapped(index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/navbar/tooth_outline.png',
                      width: 24.0,
                      height: 24.0,
                      color: Colors.black,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.error,
                          color: Colors.black,
                          size: 24.0,
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14.0,
                        ),
                        maxLines: 1,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              // Show red dot if there are unread messages
              if (showRedDot)
                Positioned(
                  right: 20,
                  top: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 8.0),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 10.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(activeIcon, color: Colors.white, size: 24.0),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.black, size: 28.0),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(color: Colors.black, fontSize: 14.0),
                maxLines: 1,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
