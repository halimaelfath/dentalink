import 'package:flutter/material.dart';

// --- DEFINISI WARNA KUSTOM DARI PALET ---
const Color primaryBlue = Color(0xFF2158A1); // Biru Tua (Gradient Start)
const Color lightBlue = Color(0xFF4DAFFF); // Biru Muda (Gradient End)
const Color redDot = Colors.red; // Asumsi warna merah cerah untuk titik notifikasi

// --- DATA MODEL UNTUK NOTIFIKASI ---
class NotificationItem {
  final String title;
  final String detail;
  final String status;
  // Karena ikon notifikasi di list tampak sama, kita bisa gunakan placeholder/path string
  final String iconAsset; 
  final Color dotColor; 

  NotificationItem({
    required this.title,
    required this.detail,
    required this.status,
    required this.iconAsset,
    required this.dotColor,
  });
}

// --- DATA DUMMY ---
final List<NotificationItem> dummyNotifications = [
  NotificationItem(
    title: "Berhasil",
    detail: "Booking telah berhasil",
    status: "30 Menit yang lalu",
    iconAsset: 'assets/notification_icon_list.png', // Ganti dengan path ikon list Anda
    dotColor: redDot,
  ),
  NotificationItem(
    title: "Rangkuman Pemesanan",
    detail: "Laporan Pemesanan",
    status: "3 Jam yang lalu",
    iconAsset: 'assets/notification_icon_list.png',
    dotColor: Colors.transparent, 
  ),
];

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  // --- KUMPULAN DEFINISI STYLE TEKS BERDASARKAN PERMINTAAN FONT ---
  // Catatan: 'Poppins' digunakan sebagai placeholder untuk 'Instrument Sans' di bawah ini,
  // KECUALI untuk _headerTitleStyle.
  
  // 1. Notifikasi (Poppins, Bold, Size 30)
  TextStyle get _headerTitleStyle => const TextStyle(
        fontFamily: 'Poppins', 
        color: Colors.white,
        fontWeight: FontWeight.bold, // Poppins-Bold.ttf
        fontSize: 30,
      );

  // 2. Anda memiliki 2 notifikasi hari ini (Instrument Sans, mixed/Regular, 14)
  TextStyle get _headerSubtitleStyle => const TextStyle(
        fontFamily: 'Poppins', // GANTI dengan 'Instrument Sans' jika sudah ada
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w400, // Regular
      );

  // 3. Berhasil, Rangkuman Pemesanan (Instrument Sans, Regular, 14)
  TextStyle get _notificationTitleStyle => const TextStyle(
        fontFamily: 'Poppins', // GANTI dengan 'Instrument Sans' jika sudah ada
        fontWeight: FontWeight.w400, // Regular
        fontSize: 14,
        color: Colors.black,
      );
      
  // 4. Booking telah berhasil, Laporan Pemesanan (Instrument Sans, Medium, 14)
  TextStyle get _notificationDetailStyle => const TextStyle(
        fontFamily: 'Poppins', // GANTI dengan 'Instrument Sans' jika sudah ada
        fontWeight: FontWeight.w500, // Medium (Asumsi W500)
        fontSize: 14,
        color: Colors.black,
      );
      
  // 5. 30 menit yang lalu, 3 jam yg lalu (Instrument Sans, Regular, 14)
  TextStyle get _notificationStatusStyle => const TextStyle(
        fontFamily: 'Poppins', // GANTI dengan 'Instrument Sans' jika sudah ada
        fontWeight: FontWeight.w400, // Regular
        fontSize: 14,
        color: Color(0xFF667085), // Warna abu-abu yang lebih akurat dari palet
      );

  // 6. Notifikasi Bottom Nav (Instrument Sans, Medium, 13)
  TextStyle _navLabelStyle(bool isActive) => TextStyle(
        fontFamily: 'Poppins', // GANTI dengan 'Instrument Sans' jika sudah ada
        fontWeight: FontWeight.w500, // Medium
        fontSize: 13,
        color: isActive ? primaryBlue : Colors.grey.shade600,
      );


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(200.0), 
        child: _buildHeader(context),
      ),
      body: _buildNotificationList(),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // --- WIDGET HEADER DENGAN GRADIENT ---
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        gradient: LinearGradient(
          colors: [primaryBlue, lightBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Notifikasi", style: _headerTitleStyle), // Poppins Bold 30
              // Ikon Filter (Frame 1597879869 (1).png)
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Image.asset(
                    'assets/Frame 1597879869 (1).png', // Path Ikon Filter
                    width: 20, 
                    height: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Anda memiliki 2 notifikasi hari ini",
            style: _headerSubtitleStyle, // Instrument Sans Regular 14
          ),
          const SizedBox(height: 40), 
        ],
      ),
    );
  }

  // --- WIDGET DAFTAR NOTIFIKASI ---
  Widget _buildNotificationList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dummyNotifications.length,
      itemBuilder: (context, index) {
        final item = dummyNotifications[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 24.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titik Status (Merah)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, right: 16.0),
                child: CircleAvatar(
                  radius: 4,
                  backgroundColor: item.dotColor,
                ),
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Notifikasi (Putih di dalam kotak abu-abu)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300)
                      ),
                      child: Image.asset(
                        item.iconAsset, 
                        width: 24,
                        height: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Teks Notifikasi
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Baris 1: Judul dan Waktu
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: _notificationTitleStyle), // Instrument Sans Regular 14
                              Text(item.status, style: _notificationStatusStyle), // Instrument Sans Regular 14
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Baris 2: Detail
                          Text(
                            item.detail,
                            style: _notificationDetailStyle, // Instrument Sans Medium 14
                          ),
                          const Divider(height: 24), // Pembatas antar notifikasi
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET BOTTOM NAVIGATION BAR ---
  Widget _buildBottomNavBar() {
    const int currentIndex = 3; 

    return Container(
      height: 97, 
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem('assets/Group 194.png', 0, currentIndex, "Home"),
          _buildNavItem('assets/Group 193.png', 1, currentIndex, "List"),
          _buildNavItem('assets/Group 192.png', 2, currentIndex, "Calendar"),
          _buildNavItem('assets/Group 191.png', 3, currentIndex, "Notifikasi"),
          _buildNavItem('assets/Group 190.png', 4, currentIndex, "Profile"),
        ],
      ),
    );
  }

  // --- WIDGET ITEM NAVIGASI BAWAH (Mendukung Image Asset) ---
  Widget _buildNavItem(
      String assetPath, int index, int currentIndex, String label) {
    final bool isActive = index == currentIndex;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 50,
          width: 75,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: isActive
                ? const LinearGradient(
                    colors: [primaryBlue, lightBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null, 
          ),
          child: Center(
            child: Image.asset(
                    assetPath,
                    width: 28,
                    height: 28,
                    // Karena ikon non-aktif (Home, List, Calendar, Profile) sudah hitam/outline di asset,
                    // dan ikon aktif (Notifikasi) sudah putih di asset Group 191.png.
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: _navLabelStyle(isActive), // Instrument Sans Medium 13
        ),
      ],
    );
  }
}