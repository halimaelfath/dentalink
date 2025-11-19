import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/colors.dart';

class ProfilDokterPage extends StatelessWidget {
  final String? doctorName;
  final String? doctorRole;
  final String? doctorAvatar;
  final bool isOnline;

  const ProfilDokterPage({
    super.key,
    this.doctorName,
    this.doctorRole,
    this.doctorAvatar,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF2158A1),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Profil Dokter',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2158A1),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // --- 1. FOTO PROFIL ---
            Container(
              width: 191,
              height: 191,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: ClipOval(
                child: Image.asset(
                  doctorAvatar ?? 'assets/images/ava.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.person, size: 80, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- 2. INFO DOKTER ---
            Text(
              doctorName ?? 'dr. Bagas Eka Pras',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              doctorRole ?? 'Spesialis Dokter Umum',
              textAlign: TextAlign.center,
              style: GoogleFonts.istokWeb(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // --- 3. STATUS (Gradient Dark -> Light) ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isOnline
                      ? [AppColors.darkBlue, AppColors.lightBlue] // Dark -> Light
                      : [AppColors.darkRed, AppColors.lightRed],   // Dark -> Light
                ),
              ),
              child: Text(
                isOnline ? 'Online' : 'Offline',
                style: GoogleFonts.instrumentSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // --- 4. HEADER JADWAL ---
            Row(
              children: [
                Text(
                  'Jadwal Praktek',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2158A1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- LIST JADWAL ---
            _buildDayScheduleCard("Senin"),
            _buildDayScheduleCard("Selasa"),
            _buildDayScheduleCard("Rabu"),
            _buildDayScheduleCard("Kamis"),
            _buildDayScheduleCard("Jum'at"),
            _buildDayScheduleCard("Sabtu"),

            // Minggu
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF4545),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Minggu",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      "Minggu Tidak Ada Praktek",
                      style: GoogleFonts.instrumentSans(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDayScheduleCard(String day) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Hari
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF2158A1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(11),
                topRight: Radius.circular(11),
              ),
            ),
            child: Text(
              day,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          
          // Isi Jadwal
          _buildTimeRow("14:00 - 16:00", "Revan's Clinic"),
          const Divider(height: 1, color: Colors.grey),
          _buildTimeRow("14:00 - 16:00", "Dentalink\nClinic"),
        ],
      ),
    );
  }

  // --- LAYOUT BARIS (UPDATED: FIXED WIDTH + SPACER) ---
  Widget _buildTimeRow(String time, String clinic) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. KOLOM WAKTU (Lebar Tetap)
          // Kita batasi lebarnya agar selalu konsisten start & end-nya
          SizedBox(
            width: 135, 
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 20, color: Colors.black87),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // 2. SPACER (Jarak Pemisah Otomatis)
          // Ini akan mendorong kolom Klinik ke kanan
          const Spacer(),

          // 3. KOLOM KLINIK (Lebar Tetap)
          // Kita beri lebar tetap juga (misal 160) agar ikon "+" selalu 
          // berada di posisi yang sama secara vertikal, tidak peduli panjang teksnya.
          SizedBox(
            width: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.local_hospital_outlined, size: 20, color: Colors.black87),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    clinic,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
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
}