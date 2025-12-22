import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/colors.dart';

void showEndSessionConfirmation(BuildContext context, VoidCallback onConfirm) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
    ),
    backgroundColor: Colors.white,
    builder: (BuildContext context) {
      // Penyebab warning "bottom overflowed by 11 pixel" biasanya karena konten Column terlalu panjang
      // dan tidak muat di tinggi bottom sheet, terutama di layar device yang kecil atau saat keyboard muncul.
      // Solusinya adalah membungkus Column dalam SingleChildScrollView agar konten bisa discroll jika overflow.

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // --- 1. IKON STACK (DIPERTAHANKAN & DIUBAH WARNA) ---
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Ikon Belakang (Send) - Diputar sedikit biar estetik
                      Transform.rotate(
                        angle: 0,
                        child: const Icon(
                          Icons.send, // Sesuai kode pilihanmu
                          size: 80,
                          color: Color(0xFFFF0000), // Merah #FF0000
                        ),
                      ),
                      // Ikon Depan (Silang)
                      Positioned(
                        right: 2,
                        bottom: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: const Icon(
                            Icons.cancel,
                            size: 50,
                            color: Color(0xFFFF0000), // Merah #FF0000
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ----------------------------------------------------
                const SizedBox(height: 24.0),

                // --- 2. TEKS PERTANYAAN (Poppins Bold 20) ---
                Text(
                  'Apakah Anda Ingin Mengakhiri\nSesi Konsultasi Dengan Pasien?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 32.0),

                // --- 3. TOMBOL "YA, AKHIRI" (GRADIENT) ---
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    // Gradient: Dark Red -> #FF383C
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors
                            .darkRed, // Pastikan ada di colors.dart (misal 0xFFBA311F)
                        Color(0xFFFF383C), // Merah Terang
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      elevation: WidgetStateProperty.all(0),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      backgroundColor: WidgetStateProperty.all(
                        Colors.transparent,
                      ),
                      shadowColor: WidgetStateProperty.all(Colors.transparent),
                      foregroundColor: WidgetStateProperty.all(Colors.white),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    child: Text(
                      'Ya, Akhiri',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12.0),

                // --- 4. TOMBOL "TIDAK" (TEXT #FF383C) ---
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Tidak, lanjutkan konsultasi',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        color: const Color(0xFFFF383C), // Warna Text
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
