import 'package:dentalink/features/patient/booking/presentation/pages/canceled_detail_booking_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'booking_schedule.dart';

// 🔹 Warna tema — sesuai style sebelumnya
const Color blueDark = Color(0xFF2158A1);
const Color blueLight = Color(0xFF4DAFFF);
const Color redCancel = Color.fromARGB(255, 209, 27, 27);
const Color redmuda = Color(0xFFE94242); // warna tombol batalkan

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
            // 🔹 HEADER GRADIEN (atas → bawah, tinggi 66, rounded bawah)
            Container(
              height: 66,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [blueDark, blueLight],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 36,
                        height: 36,
                        child: const Center(
                          child: Icon(Icons.chevron_left, color: Colors.white, size: 30),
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

            // 🔹 JARAK ANTARA HEADER DAN KARTU
            const SizedBox(height: 16),

            // 🔹 KONTEN UTAMA — BISA DI-SCROLL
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
                          // Gambar Klinik
                          Padding(
                            padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.asset(booking.imageUrl, fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          // Detail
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
                                  subtitle: booking.address,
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

                                // Status Booking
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
                                    border: Border.all(
                                      color: blueDark,
                                    ),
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

            // 🔹 TOMBOL BATALKAN RESERVASI — DI BAWAH, TIDAK SCROLL
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: InkWell(
                  onTap: () {
                    _showCancelConfirmationDialog(context);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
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

  // 🔹 SAMA PERSIS DENGAN STYLE SEBELUMNYA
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

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  // 🔹 POPUP KONFIRMASI PEMBATALAN — DENGAN FOTO (BUKAN IKON)
  void _showCancelConfirmationDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 0,
            right: 0,
            top: 0,
          ),
          child: SizedBox(
            height: 426,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 20),
                  Image.asset(
                    'assets/images/cancel_booking.png',
                    height: 149,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),

                  // 🔹 TEKS KONFIRMASI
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

                  // 🔹 TOMBOL "IYA, BATALKAN"
                  SizedBox(
                    height: 42,
                    width: double.infinity,
                    child: InkWell( // Mengganti ElevatedButton dengan InkWell
                      onTap: () {
                        Navigator.pop(context); // tutup popup
                        // TODO: Tambahkan logika pembatalan (API, navigasi, dll)
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Booking berhasil dibatalkan")),
                        );
                      },
                      borderRadius: BorderRadius.circular(10), // Radius sudut untuk efek klik
                      child: Container( // Wadah untuk menerapkan Gradien
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 8), // Padding disesuaikan agar tinggi 42
                        decoration: BoxDecoration(
                          gradient: LinearGradient( // GRADIENT DITEMPATKAN DI SINI
                            colors: [redCancel, redmuda],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10), // Bentuk/radius sudut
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

                  // 🔹 TOMBOL "TIDAK, TETAP BOOKING" — HANYA TEKS
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: redCancel,
                        padding: const EdgeInsets.symmetric(vertical: 16),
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
        );
      },
    );
  }

  Widget _buildDoctorRow({
    required String title,
    required String doctorName,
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
            CircleAvatar(
              radius: 12,
              backgroundColor: blueLight.withOpacity(0.3),
              child: Icon(Icons.person, color: blueDark, size: 20),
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
}