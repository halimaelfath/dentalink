import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Diasumsikan file ini sudah tersedia
import 'edit_profile_page.dart';

class UserIdentityScreen extends StatelessWidget {
  const UserIdentityScreen({super.key});

  // Widget untuk bagian Header Custom (Menggantikan AppBar)
  Widget _buildCustomHeader(BuildContext context) {
    // Warna Biru Dominan untuk latar belakang tombol back

    return PreferredSize(
      preferredSize: const Size.fromHeight(60.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // TOMBOL BACK KUSTOM DENGAN TEXT 'KEMBALI'
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 35,
                    height: 29,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: Color(0xFF2158A1),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Detail Akun',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(
                        0xFF2158A1,
                      ), // Mengubah warna text menjadi hitam agar terlihat di background putih
                    ),
                  ),
                ],
              ),
            ),
            // JUDUL DI TENGAH
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: 90,
                  ), // Menyesuaikan agar judul tetap di tengah setelah tombol 'Kembali'
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Data dummy yang akan ditampilkan
    const String namaLengkap = "Tendou Souji";
    const String email = "kabutonouji@gmail.com";
    const String tanggalLahir = "2 Oktober 1990";
    const String jenisKelamin = "Laki - Laki";
    const String nomorTelepon = "0889-5412-074";

    return Scaffold(
      backgroundColor: Colors.white,

      // Mengganti AppBar dengan Widget Kustom
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: _buildCustomHeader(context),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          children: [
            // Bagian Profil (Avatar dan Nama)
            _buildProfileAvatar(context, namaLengkap),
            const SizedBox(height: 45),

            // Field Data Akun
            _buildInfoCard(
              icon: Icons.person_outline,
              label: 'Nama Lengkap',
              value: namaLengkap,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.mail_outline,
              label: 'Email',
              value: email,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal Lahir',
              value: tanggalLahir,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.male_outlined,
              label: 'Jenis Kelamin',
              value: jenisKelamin,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.call_outlined,
              label: 'Nomor Telepon',
              value: nomorTelepon,
            ),
            const SizedBox(height: 80),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    // Shadow yang lebih halus
                    BoxShadow(
                      color: primaryBlue.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFF0066FF), // Biru lebih gelap (kiri)
                      Color(0xFF66BFFF), // Biru lebih terang (kanan)
                    ],
                  ),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditProfilePage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding:
                        EdgeInsets.zero, // penting agar gradient tidak rusak
                  ),
                  child: const Text(
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // Widget untuk bagian Avatar dan Nama
  Widget _buildProfileAvatar(BuildContext context, String name) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 60,
                backgroundImage: NetworkImage(
                  'https://tse2.mm.bing.net/th/id/OIP.i_aE9Z9w4fHYOzJnZPHc1gHaEQ?pid=Api&P=0&h=180',
                ),
                backgroundColor: Colors.grey,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Color(0xFF2158A1),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: Color(0xFF2158A1), width: 3),
                  ),
                  child: const Icon(
                    Icons.photo_camera_outlined,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            name,
            style: const TextStyle(
              fontSize: 20,
              // Nama terlihat sangat tebal (Extra-Bold/Black di UI)
              fontWeight: FontWeight.w600,
              fontFamily: 'Instrument Sans', // Menggunakan Poppins untuk nama
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk Kartu Informasi (Nama, Email, dll)
  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.black, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    // Label terlihat regular
                    fontFamily: 'Instrument Sans',
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    // Value terlihat Semi-Bold
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Instrument Sans',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
