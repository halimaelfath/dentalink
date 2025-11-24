import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dentalink/core/services/auth_service.dart';
import '../../../consultation/presentation/pages/history/consultation_history_screen.dart';
import 'identity_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Letakkan fungsi ini di dalam class ProfileScreen
  // (Misalnya, letakkan setelah method _buildBottomNavBar)

  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User harus menekan tombol!
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          // Membuat sudut pop up melengkung
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),

          // Teks utama di tengah
          content: const Text(
            'Apakah anda Yakin ingin Logout\ndari Aplikasi ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          // Mengatur perataan tombol
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.only(
            left: 15,
            right: 15,
            bottom: 20,
          ),

          // Daftar tombol aksi
          actions: <Widget>[
            // Tombol "Tidak, kembali"
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFB9B9B9),
                foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Tidak, kembali',
                style: TextStyle(
                  fontFamily: "Instrument Sans",
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                ),
              ),
              onPressed: () {
                // Tutup dialog
                Navigator.of(dialogContext).pop();
              },
            ),

            const SizedBox(width: 10), // Jarak antar tombol
            // Tombol "Iya, lanjutkan"
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Iya, lanjutkan',
                style: TextStyle(
                  fontFamily: "Instrument Sans",
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                ),
              ),
              onPressed: () async {
                // Tutup dialog
                Navigator.of(dialogContext).pop();
                // Logout dari AuthService
                await AuthService().logout();
                // Navigasi ke login page dan hapus semua route sebelumnya
                if (!context.mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: null,
      body: ListView(
        children: [
          // BAGIAN 1: HEADER PROFIL (BIRU dengan white card overlap)
          _buildProfileHeader(context),

          // BAGIAN 2: INFORMASI PRIBADI SECTION 1
          _buildInfoSection1(context),

          // BAGIAN 3: INFORMASI PRIBADI SECTION 2
          _buildInfoSection2(context),

          // BAGIAN 4: INFORMASI PRIBADI SECTION 3
          _buildInfoSection3(context),
        ],
      ),
    );
  }

  // Widget untuk Header Profil (Bagian Biru dengan white card overlap)
  Widget _buildProfileHeader(BuildContext context) {
    return Stack(
      children: [
        // Blue background dengan pola titik
        Container(
          height: 200,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/gradient_design.png'),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(25),
              bottomRight: Radius.circular(25),
            ),
          ),
        ),
        // White card yang overlap
        Positioned(
          top: 100,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Profile picture di kiri
                    const CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(
                        'https://picsum.photos/seed/a042581f/200',
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Nama dan membership di kanan
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Yosan Sonjaya',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Gold Membership',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFFFB800), // Yellow/Gold color
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Button Lihat Profile dan gambar gold membership SVG
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UserIdentityScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_outline, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Lihat Profile',
                              style: TextStyle(
                                fontFamily: 'InstrumentSans',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Gold membership SVG image
                    SvgPicture.asset(
                      'assets/profile/gold_membership.svg',
                      width: 136,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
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

  // Widget untuk Section Informasi Pribadi 2
  Widget _buildInfoSection2(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
                  icon: Icons.local_offer_outlined,
                  title: 'Voucher Pengguna',
                  onTap: () {
                    Navigator.pushNamed(context, '/vouchers');
                  },
                ),
                _buildMenuItem(
                  icon: Icons.star_outline,
                  title: 'Denta Poin Pengguna',
                  customIcon: Image.asset(
                    'assets/images/Tooth.png',
                    width: 21,
                    height: 21,
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, '/denta-points');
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

  // Widget untuk Section Informasi Pribadi 3
  Widget _buildInfoSection3(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
                  icon: Icons.lock_outline,
                  title: 'Ubah Password',
                  onTap: () {
                    Navigator.pushNamed(context, '/reset-password');
                  },
                ),
                // Logout button (red)
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'Logout',
                            style: TextStyle(
                              fontFamily: "Instrument Sans",
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget untuk menu item
  Widget _buildMenuItem({
    IconData? icon,
    required String title,
    required VoidCallback onTap,
    Widget? customIcon,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: customIcon ??
              Icon(
                icon,
                color: Colors.black87,
                size: 24,
              ),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'InstrumentSans',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: Colors.black87,
          ),
          onTap: onTap,
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 0.5,
            color: Colors.grey.shade200,
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }

  // Bottom navigation dihapus; navigasi global disediakan oleh MainPage
}
