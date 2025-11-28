import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Untuk format tanggal
import 'pilih_pelayanan_booking.dart'; // Pastikan import halaman selanjutnya benar

class PilihJamBookingScreen extends StatefulWidget {
  final Map<String, dynamic> clinicData;
  final Map<String, dynamic> doctorData;
  final DateTime selectedDate;

  const PilihJamBookingScreen({
    super.key,
    required this.clinicData,
    required this.doctorData,
    required this.selectedDate,
  });

  @override
  State<PilihJamBookingScreen> createState() => _PilihJamBookingScreenState();
}

class _PilihJamBookingScreenState extends State<PilihJamBookingScreen> {
  // Variabel untuk menyimpan jam yang dipilih
  String? _selectedTimeSlot;

  @override
  Widget build(BuildContext context) {
    // 1. Ambil data 'slots' (Logika dinamis seperti sebelumnya)
    final List<dynamic> rawSlots = widget.doctorData['slots'] ?? [];
    final List<String> timeSlots = rawSlots.map((slot) {
      return slot.toString().replaceAll(' s.d ', '-');
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      // GUNAKAN STACK SEBAGAI ROOT BODY
      body: Stack(
        children: [
          // --- LAYER 1: KONTEN SCROLLABLE (Header + List) ---
          SingleChildScrollView(
            // PENTING: Beri padding bawah yang besar (misal 100-120)
            // agar item paling bawah tidak tertutup tombol saat di-scroll
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER BIRU (RESPONSIF)
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF2158A1),
                        Color.fromARGB(255, 127, 184, 248),
                      ],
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // App Bar
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 16,
                                right: 16,
                                top: 30,
                                bottom: 10,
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
                                    "Pilih Jam Praktek",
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

                            const SizedBox(height: 15),

                            // Kartu Klinik
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _buildClinicInfoCard(),
                            ),

                            const SizedBox(height: 15),

                            // Kartu Dokter
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _buildDoctorInfoCard(),
                            ),

                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. LIST JAM (DI BAWAH HEADER)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      const Text(
                        "Pilih Jam Praktek",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2158A1),
                        ),
                      ),
                      const SizedBox(height: 15),

                      // List Tombol Jam
                      ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true, // Penting agar tidak conflict scroll
                        physics:
                            const NeverScrollableScrollPhysics(), // Scroll ikut parent
                        itemCount: timeSlots.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 15),
                        itemBuilder: (context, index) {
                          return _buildTimeSlotCard(timeSlots[index]);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- LAYER 2: TOMBOL SELANJUTNYA (FIXED / STICKY) ---
          // Gunakan Positioned bottom: 0 agar selalu menempel di bawah layar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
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
                // Di file pilih_jam_booking.dart
                onTap: _selectedTimeSlot != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PilihPelayananScreen(
                              clinicData: widget.clinicData,
                              doctorData: widget.doctorData,
                              // --- KIRIM TANGGAL & JAM DI SINI ---
                              selectedDate: widget.selectedDate,
                              selectedTime: _selectedTimeSlot!,
                            ),
                          ),
                        );
                      }
                    : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: _selectedTimeSlot != null
                        ? const LinearGradient(
                            colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: _selectedTimeSlot != null ? null : Colors.grey[400],
                  ),
                  child: const Center(
                    child: Text(
                      "Selanjutnya",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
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
        ],
      ),
    );
  }

  // WIDGET: Kartu Klinik
  Widget _buildClinicInfoCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              widget.clinicData['image'] ?? 'assets/images/logo.png',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80,
                height: 80,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.clinicData['nama'] ?? 'Nama Klinik',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.clinicData['alamat'] ?? 'Alamat Klinik',
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    color: Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.clinicData['jam'] ?? '07:00-19:00',
                  style: const TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: Kartu Dokter (Info Statis untuk Konteks)
  Widget _buildDoctorInfoCard() {
    // 1. Ambil data slots dari data dokter yang dikirim
    final List<dynamic> slots = widget.doctorData['slots'] ?? [];

    // 2. Fungsi helper untuk menyusun teks (Jam Tebal, 's.d' Tipis)
    List<InlineSpan> buildSlotSpans() {
      List<InlineSpan> spans = [];

      for (int i = 0; i < slots.length; i++) {
        String slot = slots[i].toString();
        // Kita pecah string "07:00 s.d 10:30" menjadi dua bagian
        List<String> parts = slot.split(' s.d ');

        if (parts.length >= 2) {
          // Bagian Jam Awal (Tebal)
          spans.add(
            TextSpan(
              text: parts[0],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
          // Bagian " s.d " (Tipis)
          spans.add(
            const TextSpan(
              text: " s.d ",
              style: TextStyle(fontWeight: FontWeight.w400),
            ),
          );
          // Bagian Jam Akhir (Tebal)
          spans.add(
            TextSpan(
              text: parts[1],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        } else {
          // Fallback jika format beda, tampilkan apa adanya (Tebal)
          spans.add(
            TextSpan(
              text: slot,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        }

        // Tambahkan tanda pemisah "|" jika bukan item terakhir
        if (i < slots.length - 1) {
          spans.add(
            const TextSpan(
              text: " | ",
              style: TextStyle(fontWeight: FontWeight.w400), // Tipis
            ),
          );
        }
      }
      return spans;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              // Atau Image.asset sesuai datamu
              widget.doctorData['image'] ?? '',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 70,
                height: 70,
                color: Colors.grey[300],
                child: const Icon(Icons.person, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.doctorData['name'] ?? 'Nama Dokter',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  widget.doctorData['specialty'] ?? 'Spesialis',
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Divider(height: 1, thickness: 0.5, color: Colors.grey[300]),
                const SizedBox(height: 8),

                // 3. TAMPILKAN HASIL GENERATE TEXT
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 13,
                      color: Colors.black,
                    ),
                    // Panggil fungsi helper tadi di sini
                    children: buildSlotSpans(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: Tombol Pilihan Jam
  Widget _buildTimeSlotCard(String timeSlot) {
    final bool isSelected = _selectedTimeSlot == timeSlot;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTimeSlot = timeSlot;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(
                  color: const Color(0xFF2158A1),
                  width: 2,
                ) // Border Biru jika dipilih
              : Border.all(
                  color: Colors.grey.shade300,
                ), // Border abu jika tidak
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            timeSlot,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              // Jika dipilih: Biru. Jika tidak: Hitam
              color: isSelected ? const Color(0xFF2158A1) : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// PolkaDotPainter (Reuse)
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
        if ((x / spacing + y / spacing) % 2 == 0) {
          canvas.drawCircle(Offset(x, y), dotRadius, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
