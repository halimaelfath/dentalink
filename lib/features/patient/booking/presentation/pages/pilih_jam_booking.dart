import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Untuk format tanggal
import 'package:dentalink/core/models/doctor_schedule.dart';
import 'package:dentalink/core/services/doctor_schedule_service.dart';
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
  // Variabel untuk menyimpan jadwal dari API
  List<DoctorSchedule> _schedules = [];
  bool _isLoading = true;
  String? _error;
  DoctorSchedule? _selectedSchedule;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  /// Fetch jadwal dari API berdasarkan clinic dan date, lalu filter berdasarkan doctor_id
  Future<void> _loadSchedules() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _selectedSchedule = null;
    });

    try {
      final clinicId =
          widget.clinicData['id'] as int? ??
          widget.clinicData['clinic_id'] as int?;

      if (clinicId == null) {
        throw Exception('Clinic ID tidak ditemukan');
      }

      final dateString = DateFormat('yyyy-MM-dd').format(widget.selectedDate);
      final doctorId =
          widget.doctorData['doctorId'] as int? ??
          widget.doctorData['doctor_id'] as int?;

      if (doctorId == null) {
        throw Exception('Doctor ID tidak ditemukan');
      }

      // Fetch semua jadwal untuk klinik dan tanggal tersebut
      final allSchedules =
          await DoctorScheduleService.getSchedulesByClinicAndDate(
            clinicId: clinicId,
            date: dateString,
          );

      if (mounted) {
        setState(() {
          // Filter berdasarkan dokter yang dipilih
          _schedules = allSchedules
              .where((schedule) => schedule.doctorId == doctorId)
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      _isLoading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : _error != null
                          ? _buildErrorState()
                          : _schedules.isEmpty
                          ? _buildEmptyState()
                          : ListView.separated(
                              padding: EdgeInsets.zero,
                              shrinkWrap:
                                  true, // Penting agar tidak conflict scroll
                              physics:
                                  const NeverScrollableScrollPhysics(), // Scroll ikut parent
                              itemCount: _schedules.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 15),
                              itemBuilder: (context, index) {
                                return _buildTimeSlotCard(_schedules[index]);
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
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: InkWell(
                // Di file pilih_jam_booking.dart
                onTap: _selectedSchedule != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PilihPelayananScreen(
                              clinicData: widget.clinicData,
                              doctorData: widget.doctorData,
                              // --- KIRIM TANGGAL & SCHEDULE DATA DI SINI ---
                              selectedDate: widget.selectedDate,
                              selectedTime:
                                  '${_selectedSchedule!.startTime} - ${_selectedSchedule!.endTime}',
                              scheduleData: _selectedSchedule!,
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
                    gradient: _selectedSchedule != null
                        ? const LinearGradient(
                            colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: _selectedSchedule != null ? null : Colors.grey[400],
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
            color: Colors.black.withValues(alpha: 0.1),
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
    // 1. Ambil data slots dari schedules yang sudah di-fetch
    final List<DoctorSchedule> schedules = _schedules;

    // 2. Fungsi helper untuk menyusun teks (Jam Tebal, 's.d' Tipis)
    List<InlineSpan> buildSlotSpans() {
      List<InlineSpan> spans = [];

      for (int i = 0; i < schedules.length; i++) {
        final schedule = schedules[i];
        final start = schedule.startTime.substring(0, 5);
        final end = schedule.endTime.substring(0, 5);

        // Bagian Jam Awal (Tebal)
        spans.add(
          TextSpan(
            text: start,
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
            text: end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );

        // Tambahkan tanda pemisah "|" jika bukan item terakhir
        if (i < schedules.length - 1) {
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
            color: Colors.black.withValues(alpha: 0.1),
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
  Widget _buildTimeSlotCard(DoctorSchedule schedule) {
    final timeLabel =
        '${schedule.startTime.substring(0, 5)} - ${schedule.endTime.substring(0, 5)}';
    final bool isSelected =
        _selectedSchedule?.scheduleId == schedule.scheduleId;
    final bool isFull = schedule.remainingQuota <= 0;

    return GestureDetector(
      onTap: isFull
          ? null
          : () {
              setState(() {
                _selectedSchedule = schedule;
              });
            },
      child: Opacity(
        opacity: isFull ? 0.6 : 1.0,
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
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                timeLabel,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  // Jika dipilih: Biru. Jika tidak: Hitam
                  color: isSelected ? const Color(0xFF2158A1) : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isFull)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Penuh',
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 11,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              else if (schedule.remainingQuota <= 5)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    'Sisa ${schedule.remainingQuota} kuota',
                    style: TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 12,
                      color: Colors.orange[700],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET: Error State
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat jadwal',
              style: TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSchedules,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2158A1),
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET: Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada jadwal tersedia',
              style: TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tidak ada jadwal praktik untuk dokter ini pada tanggal yang dipilih.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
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
