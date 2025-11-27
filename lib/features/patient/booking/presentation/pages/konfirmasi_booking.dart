import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'berhasil_booking.dart';

class KonfirmasiPage extends StatelessWidget {
  final Map<String, dynamic>? clinicData;
  final Map<String, dynamic>? doctorData;
  final DateTime? selectedDate;
  final String? selectedTime;
  final List<String>? treatments;
  final String? complaint;

  const KonfirmasiPage({
    super.key,
    this.clinicData,
    this.doctorData,
    this.selectedDate,
    this.selectedTime,
    this.treatments,
    this.complaint,
  });

  @override
  Widget build(BuildContext context) {
    final clinicName = clinicData?['nama'] ?? 'Yharnam Clinic';
    final clinicAddress = clinicData?['alamat'] ?? 'Jl. Disana, belok kiri...';
    final drName = doctorData?['name'] ?? 'dr. Bagas Sumanto';
    final drImage = doctorData?['image'] ?? '';

    final dateStr = selectedDate != null
        ? DateFormat('EEEE d MMMM yyyy', 'id_ID').format(selectedDate!)
        : 'Selasa 10 Oktober 2025';
    final timeStr = selectedTime ?? '11:00-13:00';
    final fullDateTime = "$timeStr, $dateStr";

    final treatmentList =
        treatments ?? ['Pasang Kawat Gigi', 'Kontrol Kawat Gigi'];
    final userComplaint =
        complaint ?? 'Gigi dan gusi saya bengkak dan bernanah';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // --- 1. HEADER BIRU ---
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2158A1), Color.fromARGB(255, 127, 184, 248)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    child: CustomPaint(painter: PolkaDotPainter()),
                  ),
                ),

                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 30,
                      bottom: 25,
                    ),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          "Konfirmasi Booking",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- 2. KONTEN SCROLLABLE ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF4DAFFF), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gambar Klinik
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          clinicData?['image'] ?? 'assets/images/logo.png',
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 150,
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(
                                    Icons.image,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ),

                    // Detail Info
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailItem(
                            icon: Icons.local_hospital_outlined,
                            title: "Nama Klinik",
                            content: clinicName,
                          ),
                          const SizedBox(height: 16),

                          _buildDetailItem(
                            icon: Icons.location_on_outlined,
                            title: "Alamat Klinik",
                            content: clinicAddress,
                          ),
                          const SizedBox(height: 16),

                          _buildDetailItem(
                            icon: Icons.calendar_today_outlined,
                            title: "Tanggal Reservasi",
                            content: fullDateTime,
                          ),
                          const SizedBox(height: 16),

                          _buildDoctorItem(drName, drImage),
                          const SizedBox(height: 16),

                          _buildDetailItem(
                            icon: Icons.healing_outlined,
                            title: "Rencana Perawatan",
                            contentWidget: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: treatmentList
                                  .map(
                                    (t) => Text(
                                      t,
                                      style: const TextStyle(
                                        fontFamily: 'Instrument Sans',
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          _buildDetailItem(
                            icon: Icons.note_add_outlined,
                            title: "Keluhan",
                            content: userComplaint,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- 3. TOMBOL BOOKING (FIXED BOTTOM) ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BookingBerhasilPage(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity, // Agar tombol lebar penuh
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                // --- PERBAIKAN DISINI ---
                // Hapus widget Center(), ganti dengan alignment
                alignment: Alignment.center,
                child: const Text(
                  "Booking",
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                // ------------------------
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    String? content,
    Widget? contentWidget,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: Colors.black),
            const SizedBox(width: 12),
            Expanded(
              child:
                  contentWidget ??
                  Text(
                    content ?? '-',
                    style: const TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 12,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoctorItem(String name, String imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Dokter",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                imageUrl,
                width: 30,
                height: 30,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) =>
                    const Icon(Icons.account_circle, size: 30),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class PolkaDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 2;
    const dotRadius = 3.0;
    const spacing = 20.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        if ((x / spacing + y / spacing) % 2 == 0)
          canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
