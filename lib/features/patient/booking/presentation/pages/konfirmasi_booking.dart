import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dentalink/core/models/doctor_schedule.dart';
import 'package:dentalink/core/services/booking_service.dart';
import 'berhasil_booking.dart';

class KonfirmasiPage extends StatefulWidget {
  final Map<String, dynamic>? clinicData;
  final Map<String, dynamic>? doctorData;
  final DateTime? selectedDate;
  final String? selectedTime;
  final DoctorSchedule? scheduleData; // Data schedule lengkap dari API
  final List<String>? treatmentNames; // untuk display
  final List<int>? serviceIds; // untuk API
  final String? complaint;

  const KonfirmasiPage({
    super.key,
    this.clinicData,
    this.doctorData,
    this.selectedDate,
    this.selectedTime,
    this.scheduleData,
    this.treatmentNames,
    this.serviceIds,
    this.complaint,
  });

  @override
  State<KonfirmasiPage> createState() => _KonfirmasiPageState();
}

class _KonfirmasiPageState extends State<KonfirmasiPage> {
  bool _isSubmitting = false;

  Future<void> _submitBooking() async {
    if (_isSubmitting) return;

    try {
      final clinic = widget.clinicData ?? {};
      final doctor = widget.doctorData ?? {};
      final date = widget.selectedDate;
      final schedule = widget.scheduleData;
      final serviceIds = widget.serviceIds ?? [];

      if (date == null || schedule == null) {
        throw Exception('Data booking tidak lengkap');
      }

      final clinicId = (clinic['id'] ?? clinic['clinic_id']) as int? ?? 0;
      final doctorId = (doctor['doctorId'] ?? doctor['doctor_id']) as int? ?? 0;

      if (clinicId == 0 || doctorId == 0) {
        throw Exception('ID klinik atau dokter tidak valid');
      }

      setState(() {
        _isSubmitting = true;
      });

      await BookingService.createBooking(
        clinicId: clinicId,
        doctorId: doctorId,
        scheduleId: schedule.scheduleId,
        bookingDate: date,
        serviceIds: serviceIds,
        complaint: widget.complaint,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const BookingBerhasilPage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.clinicData ?? {};
    final doctor = widget.doctorData ?? {};

    final clinicName = clinic['nama'] ?? 'Yharnam Clinic';
    final clinicAddress = clinic['alamat'] ?? 'Jl. Disana, belok kiri...';
    final drName = doctor['name'] ?? 'dr. Bagas Sumanto';
    final drImage = doctor['image'] ?? '';

    final dateStr = widget.selectedDate != null
        ? DateFormat('EEEE d MMMM yyyy', 'id_ID').format(widget.selectedDate!)
        : 'Selasa 10 Oktober 2025';
    final timeStr = widget.selectedTime ?? '11:00-13:00';
    final fullDateTime = "$timeStr, $dateStr";

    final treatmentList = widget.treatmentNames ?? [];
    final userComplaint = widget.complaint ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. BACKGROUND BIRU HEADER (TETAP)
          Container(
            height: 215,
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
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: PolkaDotPainter(),
              ),
            ),
          ),

          // 2. KONTEN UTAMA
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Custom App Bar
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

                const SizedBox(height: 30),

                // --- BAGIAN SCROLLABLE ---
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF4DAFFF), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Icon Klinik (tanpa gambar)
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Container(
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F2FD),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.local_hospital,
                                  size: 56,
                                  color: Color(0xFF2158A1),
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

                                // Hanya tampilkan jika ada pelayanan yang dipilih
                                if (treatmentList.isNotEmpty)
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
                                if (treatmentList.isNotEmpty)
                                  const SizedBox(height: 16),

                                // Hanya tampilkan keluhan jika ada
                                if (userComplaint.isNotEmpty) ...[
                                  _buildDetailItem(
                                    icon: Icons.note_add_outlined,
                                    title: "Keluhan",
                                    content: userComplaint,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. TOMBOL BOOKING (Sticky Bottom - TETAP)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: InkWell(
                  onTap: _isSubmitting ? null : _submitBooking,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity, // Agar tombol lebar penuh
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: _isSubmitting
                          ? const LinearGradient(
                              colors: [Colors.grey, Colors.grey],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            )
                          : const LinearGradient(
                              colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                    ),
                    alignment: Alignment.center,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            "Booking",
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
      ..color = Colors.white.withValues(alpha: 0.15)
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
