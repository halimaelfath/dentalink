import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'booking_schedule.dart';

// 🔹 Warna tema — sesuai style sebelumnya
const Color blueDark = Color(0xFF2158A1);   // Biru tua
const Color blueLight = Color(0xFF4DAFFF);  // Biru muda
const Color redStatus = Color.fromARGB(255, 209, 27, 27);  // Merah untuk status & tombol

class CanceledDetailBookingScreen extends StatelessWidget {
  final Booking booking;

  const CanceledDetailBookingScreen({super.key, required this.booking});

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
                    // 🔘 IKON KEMBALI — DENGAN BACKGROUND PUTIH TRANSPARAN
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
                    // 📝 JUDUL — PUTIH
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
                                    border: Border.all(color: redStatus),
                                  ),
                                  child: Text(
                                    "Dibatalkan",
                                    style: GoogleFonts.instrumentSans(
                                      textStyle: const TextStyle(
                                        fontSize: 10,
                                        color: redStatus,
                                        fontWeight: FontWeight.bold,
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

            // 🔹 TOMBOL BOOKING ULANG — DI BAWAH, GRADIEN BIRU
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: InkWell(
                  onTap: () {
                    // Aksi booking ulang
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [blueDark, blueLight],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        "Booking Ulang",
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