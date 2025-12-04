import 'package:flutter/material.dart';
import '../../../layouts/navbar.dart'; // Import MainPage untuk navigasi dengan navbar

class BookingBerhasilPage extends StatelessWidget {
  const BookingBerhasilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Tidak perlu AppBar, kita pakai full body gradient
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2158A1), // Biru Tua
              Color(0xFF4DAFFF), // Biru Muda
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(), // Dorong konten ke tengah vertikal
                // 1. JUDUL & SUBJUDUL
                const Text(
                  "Booking Berhasil",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Detail Booking Dapat Dilihat di Menu Booking",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 50),

                // 2. IKON CENTANG & HIASAN (Sparkles)
                SizedBox(
                  height: 150,
                  width: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Lingkaran Luar (Transparan)
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Lingkaran Dalam (Biru Muda Solid)
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4DAFFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 50,
                        ),
                      ),
                      // Hiasan Bintang (Sparkles) - Posisi manual biar mirip
                      const Positioned(
                        top: 20,
                        left: 10,
                        child: Icon(
                          Icons.star,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                      const Positioned(
                        bottom: 30,
                        left: 20,
                        child: Icon(
                          Icons.star,
                          color: Colors.white70,
                          size: 15,
                        ),
                      ),
                      const Positioned(
                        top: 40,
                        right: 10,
                        child: Icon(
                          Icons.star,
                          color: Colors.white70,
                          size: 25,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(), // Dorong tombol ke bawah
                // 3. TOMBOL AKSI

                // Tombol: Lihat Detail Booking
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // --- NAVIGASI KE PAGE TEMANMU ---
                      // Ini placeholder. Temanmu yang merge nanti tinggal ganti
                      // 'PlaceholderDetailPage' dengan nama class page buatannya.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PlaceholderDetailPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(
                        0xFF2158A1,
                      ), // Warna teks biru
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Lihat Detail Booking",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Tombol: Selesai
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // --- NAVIGASI KEMBALI KE MAIN PAGE DENGAN TAB BOOKING AKTIF ---
                      // Menghapus semua history page sebelumnya dan kembali ke MainPage dengan tab booking (index 2)
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainPage(initialIndex: 2),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2158A1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Selesai",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- PLACEHOLDER PAGE (UNTUK TEMANMU) ---
// Kelas ini cuma buat penanda biar kode kamu gk error.
// Nanti temanmu yg merge bisa menghapus kelas ini dan mengarahkan
// navigasi di atas ke page asli buatan dia.
class PlaceholderDetailPage extends StatelessWidget {
  const PlaceholderDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Booking (Teman)")),
      body: const Center(
        child: Text("Nanti di-merge dengan page buatan teman di sini."),
      ),
    );
  }
}
