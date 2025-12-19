import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

// 🔹 Import Model & Service (Pastikan path sesuai)
import '/features/patient/booking/booking_schedule_model/booking_schedule_model.dart';
import '/core/services/booking_schedule_service.dart';
import '/features/patient/layouts/navbar.dart';

// 🔹 Warna tema
const Color blueDark = Color(0xFF2158A1);
const Color blueLight = Color(0xFF4DAFFF);
const Color redCancel = Color.fromARGB(255, 209, 27, 27);
const Color redmuda = Color(0xFFE94242);

Future<void> _openGoogleMaps(double lat, double lng) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
  );

  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint("Gagal buka Maps: $e");
  }
}

class ScheduledDetailBookingScreen extends StatelessWidget {
  final Booking booking;

  const ScheduledDetailBookingScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔹 HEADER GRADIEN
            Container(
              height: 66,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [blueDark, blueLight],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MainPage(initialIndex: 2),
                          ),
                          (route) => false,
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Center(
                          child: Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Detail Booking",
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 🔹 KONTEN UTAMA
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: blueLight, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDetailRow(
                                  icon: Icons.local_hospital_outlined,
                                  title: "Nama Klinik",
                                  subtitle: booking.clinicName,
                                ),
                                const SizedBox(height: 16),
                                _buildDetailRow(
                                  icon: Icons.location_on_outlined,
                                  title: "Alamat Klinik",
                                  subtitle: booking.clinicAddress,
                                ),

                                const SizedBox(height: 8),

                                InkWell(
                                  onTap: () {
                                    _openGoogleMaps(booking.clinicLatitude, booking.clinicLongitude);
                                  },
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.map,
                                        color: blueDark,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        "Buka di Google Maps",
                                        style: GoogleFonts.instrumentSans(
                                          textStyle: const TextStyle(
                                            fontSize: 12,
                                            color: blueDark,
                                            fontWeight: FontWeight.w500,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildDetailRow(
                                  icon: Icons.calendar_today_outlined,
                                  title: "Tanggal Reservasi",
                                  subtitle: '${booking.date} - ${booking.time}',
                                ),
                                const SizedBox(height: 16),
                                _buildDoctorRow(
                                  title: "Dokter",
                                  doctorName: booking.doctorName,
                                ),
                                const SizedBox(height: 16),
                                _buildDetailRow(
                                  icon: Icons.healing,
                                  title: "Rencana Perawatan",
                                  subtitle: booking.treatmentPlan,
                                ),
                                const SizedBox(height: 16),
                                _buildDetailRow(
                                  icon: Icons.note_add_outlined,
                                  title: "Keluhan",
                                  subtitle: booking.complaint,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "Status Booking",
                                  style: GoogleFonts.instrumentSans(
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: blueDark),
                                  ),
                                  child: Text(
                                    _capitalizeFirstLetter(booking.status.name),
                                    style: GoogleFonts.instrumentSans(
                                      textStyle: const TextStyle(
                                        fontSize: 10,
                                        color: blueDark,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 🔹 TOMBOL BATALKAN
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: InkWell(
                  onTap: () {
                    // Panggil fungsi dialog dengan Context Halaman ini
                    _showCancelConfirmationDialog(context);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [redCancel, redmuda],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        "Batalkan",
                        style: GoogleFonts.instrumentSans(
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 LOGIC POPUP KONFIRMASI BATAL
  void _showCancelConfirmationDialog(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext dialogContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(dialogContext).viewInsets.bottom,
            ),
            child: SizedBox(
              height: 430,
              child: Container(
                padding: const EdgeInsets.all(24.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Image.asset(
                      'assets/images/cancel_booking.png',
                      height: 149,
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, _) =>
                          const Icon(Icons.cancel, size: 80, color: Colors.red),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Apakah Anda Yakin Ingin\nMembatalkan Booking Ini?",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // --- TOMBOL "IYA, BATALKAN" ---
                    SizedBox(
                      height: 45,
                      width: double.infinity,
                      child: InkWell(
                        onTap: () async {
                          // 1. Tangkap 'Tools' Navigasi SEBELUM proses async
                          // Ini trik agar tidak kehilangan jejak halaman saat proses berjalan
                          final navigator = Navigator.of(parentContext);
                          final messenger = ScaffoldMessenger.of(parentContext);

                          // 2. Tutup Popup Dialog dulu (Gunakan context dialog)
                          Navigator.pop(dialogContext);

                          // 3. Tampilkan Pesan Loading
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text("Memproses pembatalan..."),
                            ),
                          );

                          // 4. Panggil API
                          try {
                            final success = await BookingService()
                                .cancelBooking(booking.id);

                            if (success) {
                              debugPrint(
                                "✅ Sukses Cancel! Menutup halaman detail...",
                              );
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text("Booking berhasil dibatalkan"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              navigator.pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const MainPage(initialIndex: 2),
                                ),
                                (route) => false,
                              );
                            } else {
                              debugPrint("❌ Gagal Cancel: API return false");
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text("Gagal membatalkan booking"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } catch (e) {
                            debugPrint("❌ Error Exception: $e");
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text("Error: $e"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [redCancel, redmuda],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Iya, batalkan",
                            style: GoogleFonts.instrumentSans(
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // --- TOMBOL "TIDAK" ---
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: TextButton.styleFrom(
                          foregroundColor: redCancel,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          "Tidak, tetap booking",
                          style: GoogleFonts.instrumentSans(
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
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
      },
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.instrumentSans(
            textStyle: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(icon, color: Colors.black),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                subtitle,
                style: GoogleFonts.instrumentSans(
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoctorRow({required String title, required String doctorName}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.instrumentSans(
            textStyle: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: blueLight.withValues(alpha: 0.3),
              child: const Icon(Icons.person, color: blueDark, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                doctorName,
                style: GoogleFonts.instrumentSans(
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
