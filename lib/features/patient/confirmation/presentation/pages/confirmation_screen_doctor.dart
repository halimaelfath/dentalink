import 'package:flutter/material.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/constants/colors.dart';
// Import Chat Screen agar bisa langsung navigasi
import 'package:dentalink/features/patient/chat/presentation/pages/chat_screen.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fungsi untuk memunculkan Bottom Sheet Konfirmasi
void showConfirmationDoctorSheet(BuildContext context, User doctor) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
    ),
    backgroundColor: Colors.white,
    builder: (BuildContext sheetContext) {
      return Padding(
        // Padding responsif terhadap keyboard/system UI
        padding: EdgeInsets.fromLTRB(
          24.0,
          32.0,
          24.0,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24.0,
        ),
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
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  backgroundColor: WidgetStateProperty.all(Colors.transparent),
                  shadowColor: WidgetStateProperty.all(Colors.transparent),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                  overlayColor: WidgetStateProperty.resolveWith<Color?>((
                    Set<WidgetState> states,
                  ) {
                    if (states.contains(WidgetState.pressed)) {
                      return Colors.white.withValues(alpha: 0.2);
                    }
                    return null;
                  }),
                ),
                onPressed: () async {
                  // Tutup Popup terlebih dahulu menggunakan sheetContext
                  Navigator.of(sheetContext).pop();

                  // Tampilkan loading indicator menggunakan parent context
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext dialogContext) {
                      return Center(
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text(
                                'Memulai konsultasi...',
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );

                  // Simpan context untuk navigasi (karena akan digunakan di finally)
                  final navigatorContext = Navigator.of(context);

                  // Gunakan flag untuk melacak keberhasilan operasi
                  bool isSuccess = false;

                  try {
                    // Verifikasi token tersedia sebelum membuat konsultasi
                    final SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    final String? token =
                        prefs.getString('access_token') ??
                        prefs.getString('auth_token');

                    if (token == null) {
                      throw Exception(
                        'Token tidak ditemukan. Silakan login ulang.',
                      );
                    }

                    debugPrint(
                      '✅ [Confirmation] Token ditemukan, siap membuat konsultasi',
                    );

                    // Buat konsultasi aktif dengan dokter yang dipilih
                    // Catatan: Konsultasi bisa dibuat tanpa WebSocket terhubung
                    if (doctor.id != null) {
                      debugPrint(
                        '🔄 [Confirmation] Membuat konsultasi dengan dokter ID: ${doctor.id}',
                      );

                      await ChatService.createConsultationWithDoctor(
                        doctor.id!,
                      );

                      debugPrint(
                        '✅ [Confirmation] Konsultasi berhasil dibuat dengan dokter ID: ${doctor.id}',
                      );

                      // Tandai sukses
                      isSuccess = true;
                    } else {
                      throw Exception('Doctor ID is null');
                    }

                    // Coba connect WebSocket (tidak blocking, bisa gagal tanpa masalah)
                    // WebSocket akan otomatis reconnect nanti jika diperlukan
                    if (!ChatService.isConnected) {
                      debugPrint(
                        '🔌 [Confirmation] Mencoba connect WebSocket (non-blocking)...',
                      );
                      ChatService.connectWebSocket().catchError((e) {
                        debugPrint(
                          '⚠️ [Confirmation] WebSocket connection failed (non-critical): $e',
                        );
                        // Tidak throw error, karena konsultasi sudah dibuat
                      });
                    }
                  } catch (e, stackTrace) {
                    debugPrint('❌ [Confirmation] Gagal membuat konsultasi: $e');
                    debugPrint('   Stack trace: $stackTrace');

                    // Tampilkan error message
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Gagal memulai konsultasi: ${e.toString().replaceAll('Exception: ', '')}',
                          ),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 4),
                        ),
                      );
                    }
                  } finally {
                    // TUTUP Loading Dialog (langkah 1)
                    // Selalu tutup dialog loading, baik sukses maupun gagal
                    if (navigatorContext.mounted) {
                      debugPrint('🔄 [Confirmation] Menutup loading dialog...');
                      navigatorContext.pop();
                    }
                  }

                  // NAVIGASI KE CHAT (langkah 2)
                  // Hanya jika sukses, dan dilakukan SETELAH loading dialog ditutup
                  // NAVIGASI KE CHAT (langkah 2)
                  // Gunakan parentContext karena context sheet sudah unmounted
                  if (isSuccess && context.mounted) {
                    debugPrint(
                      '🚀 [Confirmation] Navigasi ke ChatScreen melalui parentContext...',
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          doctorId: doctor.id,
                          doctorName: doctor.name ?? 'Dokter',
                          doctorRole: doctor.specialization ?? 'Spesialis',
                          doctorAvatar:
                              doctor.avatar ?? 'assets/images/ava.jpg',
                          isOnline: doctor.isOnline ?? false,
                          sendOpeningMessage:
                              true, // Tandai bahwa pesan pembukaan harus dikirim
                        ),
                      ),
                    );
                  }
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
            SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop(); // Tutup Popup
                  },
                  style: ButtonStyle(
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    // Efek tekan (splash) biru muda transparan
                    overlayColor: WidgetStateProperty.resolveWith<Color?>((
                      Set<WidgetState> states,
                    ) {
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
                        colors: [
                          AppColors.darkBlue,
                          AppColors.lightBlue,
                        ], // Gradient Warna
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.srcIn,
                    child: const Text(
                      'Tidak, kembali',
                      style: TextStyle(
                        fontFamily: 'InstrumentSans',
                        fontSize: 15,
                        fontWeight: FontWeight.normal,
                        color: Colors
                            .white, // Warna dasar putih (wajib agar shader terlihat)
                      ),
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
