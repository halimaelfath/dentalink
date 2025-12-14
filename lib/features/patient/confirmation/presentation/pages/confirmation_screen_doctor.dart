import 'package:flutter/material.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/constants/colors.dart';
// Import Chat Screen agar bisa langsung navigasi
import 'package:dentalink/features/patient/chat/presentation/pages/chat_screen.dart';

/// Fungsi untuk memunculkan Bottom Sheet Konfirmasi
void showConfirmationDoctorSheet(BuildContext context, User doctor) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
    ),
    backgroundColor: Colors.white,
    builder: (BuildContext context) {
      return Padding(
        // Padding responsif terhadap keyboard/system UI
        padding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, MediaQuery.of(context).viewInsets.bottom + 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- 1. ICON CHAT GRADIENT ---
            Container(
              padding: const EdgeInsets.all(8),
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkBlue, AppColors.lightBlue],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcIn,
                child: const Icon(
                  Icons.chat_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
            ),
            
            const SizedBox(height: 24.0),

            // --- 2. TEKS PERTANYAAN ---
            const Text(
              'Apakah Anda Yakin Ingin\nKonsultasi dengan Dokter Ini?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'InstrumentSans',
                color: Colors.black,
                height: 1.2,
              ),
            ),

            const SizedBox(height: 32.0),

            // --- 3. TOMBOL "IYA, LANJUTKAN" (LANGSUNG KE CHAT) ---
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.darkBlue, AppColors.lightBlue],
                ),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: ElevatedButton(
                style: ButtonStyle(
                  elevation: WidgetStateProperty.all(0),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  backgroundColor: WidgetStateProperty.all(Colors.transparent),
                  shadowColor: WidgetStateProperty.all(Colors.transparent),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                  overlayColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
                    if (states.contains(WidgetState.pressed)) {
                      return Colors.white.withValues(alpha: 0.2);
                    }
                    return null;
                  }),
                ),
                onPressed: () async {
                  Navigator.of(context).pop(); // Tutup Popup

                  // --- NAVIGASI LANGSUNG KE ROOM CHAT ---
                  // Kita akan kirim pesan "Halo dok" otomatis setelah pindah ke halaman chat
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        doctorId: doctor.id,
                        doctorName: doctor.name ?? 'Dokter',
                        doctorRole: doctor.specialization ?? 'Spesialis',
                        doctorAvatar: doctor.avatar ?? 'assets/images/ava.jpg',
                        isOnline: doctor.isOnline ?? false,
                        sendOpeningMessage: true, // Tandai bahwa pesan pembukaan harus dikirim
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Iya, lanjutkan',
                  style: TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 15,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12.0),

            // --- 4. TOMBOL "TIDAK, KEMBALI" (GRADIENT TEXT) ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Tutup Popup
                },
                style: ButtonStyle(
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  // Efek tekan (splash) biru muda transparan
                  overlayColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
                    if (states.contains(WidgetState.pressed)) {
                      return AppColors.lightBlue.withValues(alpha: 0.1);
                    }
                    return null;
                  }),
                ),
                // Gunakan ShaderMask untuk membuat Teks Gradient
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.darkBlue, AppColors.lightBlue], // Gradient Warna
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.srcIn,
                  child: const Text(
                    'Tidak, kembali',
                    style: TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: Colors.white, // Warna dasar putih (wajib agar shader terlihat)
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 10.0),
          ],
        ),
      );
    },
  );
}