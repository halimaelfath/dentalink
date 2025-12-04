import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dentalink/core/services/auth_service.dart';
// Import Screen yang digunakan
import '../../../consultation/presentation/pages/history/consultation_history_screen.dart';
import '../../../prescriptions/presentation/pages/resep_screen.dart';
import 'identity_screen.dart';
// Asumsikan '/login' dan service AuthService sudah didefinisikan

// Class untuk menggambar pola dot di header
class DotPatternPainter extends CustomPainter {
  final Color dotColor;

  DotPatternPainter({required this.dotColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor
          .withOpacity(0.1) // Sedikit transparan
      ..style = PaintingStyle.fill;

    const double dotRadius = 2.5;
    const double spacing = 20;

    // Menggunakan operator <= (kurang dari atau sama dengan)
    for (double x = 0; x <= size.width; x += spacing) {
      for (double y = 0; y <= size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // --- LOGIC: DIALOG LOGOUT ---
  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          content: const Text(
            'Apakah anda Yakin ingin Logout\ndari Aplikasi ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.only(
            left: 15,
            right: 15,
            bottom: 20,
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Color(0xFF2158A1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        side: BorderSide(color: Colors.black12, width: 1.0),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Tidak, kembali',
                      style: TextStyle(
                        color: Colors.black,
                        fontFamily: "Instrument Sans",
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                ),
                SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2158A1),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Iya, lanjutkan',
                      style: TextStyle(
                        fontFamily: "Instrument Sans",
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () async {
                      Navigator.of(dialogContext).pop();
                      await AuthService().logout();
                      if (!context.mounted) return;
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/login',
                        (Route<dynamic> route) => false,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // --- WIDGET BUILDER: KARTU PROFIL DI DALAM BOX PUTIH ---
  Widget _buildProfileCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          25,
        ), // Padding disesuaikan
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Row Info Profil
            Row(
              children: [
                // Gambar profil
                ClipRRect(
                  borderRadius: BorderRadius.circular(50.0),
                  child: Image.network(
                    'https://tse2.mm.bing.net/th/id/OIP.i_aE9Z9w4fHYOzJnZPHc1gHaEQ?pid=Api&P=0&h=180', // Ganti dengan path gambar Anda
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Tendou Souji',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Gold Membership',
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD4AF37), // Warna emas
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 15), // Jarak antara info profil dan tombol
            // Row Tombol Aksi
            Row(
              children: [
                // Tombol Lihat Profile
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Memastikan tombol tetap bisa diklik dan bernavigasi
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const UserIdentityScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.person_outline,
                        color: Colors.black,
                      ),
                      label: const Text(
                        "Lihat Profile",
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: "Instrument Sans",
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: Colors.black12,
                          width: 1.0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),

                // BADGE EMAS (Container kosong di gambar)
                Expanded(
                  child: Container(
                    height:
                        50, // Sesuaikan tinggi agar sejajar dengan tombol di sebelahnya
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFFFE28A,
                      ), // Warna kuning cerah di gambar
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFFC09B42),
                        width: 1,
                      ), // Border emas
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/gold.png', // Ganti dengan path gambar badge gigi emas Anda
                        height: 40, // Sesuaikan ukuran gambar badge
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET BUILDER: MENU UTAMA (Aktivitas & Reward) ---
  Widget _buildMainMenu(BuildContext context) {
    // Styling teks untuk semua ListTile
    const titleStyle = TextStyle(
      fontFamily: "Instrument Sans",
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: Colors.black,
    );

    // Padding konsisten untuk ListTile
    const listTilePadding = EdgeInsets.symmetric(horizontal: 16.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== SECTION 1 — AKTIVITAS & RIWAYAT =====
          const Text(
            "Aktivitas & Riwayat",
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.calendar_today_outlined,
                    color: Colors.black,
                  ),
                  title: const Text("Riwayat Booking", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () => Navigator.pushNamed(context, '/riwayat-booking'),
                  contentPadding: listTilePadding,
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Colors.black12,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.access_time,
                    color: Colors.black,
                  ), // Ikon jam untuk Riwayat Konsultasi
                  title: const Text("Riwayat Konsultasi", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ConsultationHistoryScreen(),
                      ),
                    );
                  },
                  contentPadding: listTilePadding,
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Colors.black12,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.history_toggle_off,
                    color: Colors.black,
                  ), // Ikon untuk Rekaman Ulasan
                  title: const Text("Rekaman Ulasan", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () => Navigator.pushNamed(context, '/rekaman-ulasan'),
                  contentPadding: listTilePadding,
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Colors.black12,
                ),
                ListTile(
                  leading: const Icon(Icons.receipt_long, color: Colors.black),
                  title: const Text("Riwayat Resep", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ResepDokterPage(),
                    ),
                  );
                },
                  contentPadding: listTilePadding,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // ===== SECTION 2 — KEUNTUNGAN & REWARD =====
          const Text(
            "Keuntungan & Reward",
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.laptop_chromebook,
                    color: Colors.black,
                  ), // Ikon untuk Voucher
                  title: const Text("Voucher Pengguna", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () => Navigator.pushNamed(context, '/vouchers'),
                  contentPadding: listTilePadding,
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Colors.black12,
                ),
                ListTile(
                  leading: Image.asset(
                    'assets/images/Tooth.png', // Ganti dengan path asset gambar gigi Anda
                    width: 24, // Sesuaikan ukuran
                    color: Colors.black, // Beri warna hitam
                  ),
                  title: const Text("Denta Poin Pengguna", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () => Navigator.pushNamed(context, '/denta-points'),
                  contentPadding: listTilePadding,
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),

          // ===== SECTION 3 — KEAMANAN & AKUN (Hanya Judul) =====
          const Text(
            "Keamanan & Akun",
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // --- WIDGET BUILDER: MENU AKSI (Ubah Password & Logout) ---
  Widget _buildActionMenu(BuildContext context) {
    // Styling teks untuk Ubah Password
    const ubahPassStyle = TextStyle(
      fontFamily: "Instrument Sans",
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: Colors.black,
    );
    // Styling teks untuk Logout
    const logoutStyle = TextStyle(
      fontFamily: "Instrument Sans",
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Bagian Ubah Password
            ListTile(
              leading: const Icon(
                Icons.lock_outline,
                color: Colors.black,
              ), // Ikon gembok
              title: const Text("Ubah Password", style: ubahPassStyle),
              trailing: const Icon(Icons.chevron_right, color: Colors.black),
              onTap: () => Navigator.pushNamed(context, '/reset-password'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            ),

            // Bagian Logout (Warna Merah)
            InkWell(
              onTap: () => _showLogoutDialog(context),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF44336), // Warna merah solid
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical:
                      13.0, // Disesuaikan agar ikon dan teks berada di tengah
                ),
                child: Row(
                  children: [
                    const Icon(Icons.logout_rounded, color: Colors.white),
                    const SizedBox(width: 12),
                    const Text("Logout", style: logoutStyle),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk Section Informasi Pribadi 1
  Widget _buildInfoSection1(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.0, 120.0, 20.0, 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8.0, bottom: 12.0),
            child: Text(
              'Informasi Pribadi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildMenuItem(
                  icon: Icons.calendar_today_outlined,
                  title: 'Riwayat Booking',
                  onTap: () {
                    Navigator.pushNamed(context, '/booking-screen');
                  },
                ),
                _buildMenuItem(
                  icon: Icons.history,
                  title: 'Riwayat Konsultasi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ConsultationHistoryScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.history_toggle_off_outlined,
                  title: 'Rekaman Ulasan',
                  onTap: () {
                    Navigator.pushNamed(context, '/rekaman-ulasan');
                  },
                ),
                _buildMenuItem(
                  icon: Icons.note_alt_outlined,
                  title: 'Resep Dokter',
                  onTap: () {
                    Navigator.pushNamed(context, '/resep');
                  },
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.black87),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'InstrumentSans',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.black54),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12.0),
        ),
        if (!isLast)
          const Divider(height: 0, thickness: 0.8, indent: 12, endIndent: 12),
      ],
    );
  }

  // --- WIDGET UTAMA: BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: null,
      body: ListView(
        children: [
          // BAGIAN 1: HEADER PROFIL (BIRU)
          Stack(
            clipBehavior:
                Clip.none, // Memastikan Card bisa keluar dari batas Stack
            children: [
              // 🔹 Header with gradient and dot pattern (Kode dari Anda)
              Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(50),
                    bottomRight: Radius.circular(50),
                  ),
                ),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: DotPatternPainter(dotColor: Colors.white),
                ),
              ),

              // 🔸 KARTU PROFIL (POSISI RELATIF DI DALAM STACK)
              Positioned(
                top: 100, // Geser ke bawah agar terlihat di bagian biru
                left: 0,
                right: 0,
                child: _buildProfileCard(context),
              ),
            ],
          ),

          const SizedBox(
            height: 68,
          ), // Jarak antara kartu putih dengan menu pertama
          // BAGIAN 2: MENU UTAMA (Aktivitas & Reward)
          _buildMainMenu(context),

          // BAGIAN 3: MENU AKSI (Ubah Password & Logout)
          _buildActionMenu(context),

          const SizedBox(height: 25), // Padding di akhir
        ],
      ),
    );
  }
}
