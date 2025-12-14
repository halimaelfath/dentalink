import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dentalink/core/models/doctor_schedule.dart';
import 'package:dentalink/core/services/doctor_schedule_service.dart';
import 'pilih_jam_booking.dart';

class PilihDokterScreen extends StatefulWidget {
  final Map<String, dynamic> clinicData;
  final DateTime? selectedDate; // Opsional: tanggal dari halaman sebelumnya

  const PilihDokterScreen({
    super.key,
    required this.clinicData,
    this.selectedDate,
  });

  @override
  State<PilihDokterScreen> createState() => _PilihDokterScreenState();
}

class _PilihDokterScreenState extends State<PilihDokterScreen> {
  bool _isLoading = true;
  String? _error;
  List<DoctorSchedule> _schedules = [];
  late DateTime _currentDate;
  int? _selectedDoctorIndex; // Index dokter yang dipilih (dari grouped list)

  @override
  void initState() {
    super.initState();
    _currentDate = widget.selectedDate ?? DateTime.now();
    _loadSchedules();
  }

  /// Load schedules dari API berdasarkan clinic dan date
  Future<void> _loadSchedules() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _selectedDoctorIndex = null; // Reset selection saat load ulang
    });

    try {
      final clinicId = widget.clinicData['id'] as int;
      final dateString = DateFormat('yyyy-MM-dd').format(_currentDate);

      final result = await DoctorScheduleService.getSchedulesByClinicAndDate(
        clinicId: clinicId,
        date: dateString,
      );

      if (mounted) {
        setState(() {
          _schedules = result;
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

  /// Group jadwal per dokter
  Map<int, List<DoctorSchedule>> get _groupedByDoctor {
    final Map<int, List<DoctorSchedule>> map = {};
    for (final schedule in _schedules) {
      map.putIfAbsent(schedule.doctorId, () => []);
      map[schedule.doctorId]!.add(schedule);
    }
    return map;
  }

  /// Update tanggal dan reload schedules
  Future<void> _updateDate(DateTime newDate) async {
    setState(() {
      _currentDate = newDate;
    });
    await _loadSchedules();
  }

  @override
  Widget build(BuildContext context) {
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

          // 2. KONTEN (LAYOUT BARU)
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- BAGIAN STATIC (TIDAK SCROLL) ---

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
                        "Pilih Dokter",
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
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildClinicInfoCard(),
                ),

                const SizedBox(height: 30),

                // Judul & Tanggal
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      Text(
                        "Pilih Dokter",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2158A1),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Silahkan pilih Dokter Spesialis yang bertugas pada tanggal",
                        style: TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildDateNavigator(),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // --- BAGIAN SCROLLABLE (LIST DOKTER) ---
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? _buildErrorState()
                      : _groupedByDoctor.isEmpty
                      ? _buildEmptyState()
                      : _buildDoctorList(),
                ),
              ],
            ),
          ),

          // 3. TOMBOL SELANJUTNYA (Sticky Bottom - TETAP)
          // 3. TOMBOL SELANJUTNYA (Sticky Bottom - STYLE BARU)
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
                onTap: _selectedDoctorIndex != null && !_isLoading
                    ? () {
                        final grouped = _groupedByDoctor;
                        final doctorEntries = grouped.entries.toList();
                        final selectedDoctor =
                            doctorEntries[_selectedDoctorIndex!];
                        final schedules = selectedDoctor.value;

                        // Convert schedules ke format yang diharapkan oleh PilihJamBookingScreen
                        final doctorData = {
                          'doctorId': selectedDoctor.key,
                          'name': schedules.first.doctorName,
                          'specialty': schedules.first.specialization ?? '',
                          'slots': schedules
                              .map(
                                (s) =>
                                    '${s.startTime.substring(0, 5)} s.d ${s.endTime.substring(0, 5)}',
                              )
                              .toList(),
                          'image': schedules.first.doctorPhoto,
                          'schedules': schedules,
                        };

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PilihJamBookingScreen(
                              clinicData: widget.clinicData,
                              doctorData: doctorData,
                              selectedDate: _currentDate,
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
                    // Logika Warna: Gradasi jika aktif, Abu-abu jika tidak
                    gradient: _selectedDoctorIndex != null
                        ? const LinearGradient(
                            colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: _selectedDoctorIndex != null
                        ? null
                        : Colors.grey[400],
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

  // WIDGET: Kartu Klinik (Sama seperti page sebelumnya)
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
              widget.clinicData['image'] ??
                  'assets/images/logo.png', // Fallback image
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
                  style: TextStyle(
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
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: Date Navigator (< 02 Januari 2025 >)
  Widget _buildDateNavigator() {
    // Format tanggal agar dinamis mengikuti _currentDate
    String formattedDate = DateFormat(
      'dd MMMM yyyy',
      'id_ID',
    ).format(_currentDate);

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 0.1,
        horizontal: 8,
      ), // Padding disesuaikan
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2158A1), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // --- TOMBOL KIRI (HARI SEBELUMNYA) ---
          IconButton(
            onPressed: () {
              _updateDate(_currentDate.subtract(const Duration(days: 1)));
            },
            icon: const Icon(Icons.chevron_left, color: Color(0xFF2158A1)),
            padding: EdgeInsets.zero, // Biar tidak terlalu lebar
            constraints: const BoxConstraints(), // Biar rapat
          ),

          // --- TEKS TANGGAL ---
          Text(
            formattedDate,
            style: const TextStyle(
              fontFamily: 'Instrument Sans',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),

          // --- TOMBOL KANAN (HARI BERIKUTNYA) ---
          IconButton(
            onPressed: () {
              _updateDate(_currentDate.add(const Duration(days: 1)));
            },
            icon: const Icon(Icons.chevron_right, color: Color(0xFF2158A1)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // WIDGET: List Dokter dari API
  Widget _buildDoctorList() {
    final grouped = _groupedByDoctor;
    final doctorEntries = grouped.entries.toList();

    return ListView.separated(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 0, bottom: 100),
      itemCount: doctorEntries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final schedules = doctorEntries[index].value;
        return _buildDoctorCard(index, schedules);
      },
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
              'Gagal memuat data dokter',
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

  // WIDGET: Kartu Dokter
  Widget _buildDoctorCard(int index, List<DoctorSchedule> schedules) {
    final firstSchedule = schedules.first;
    final isSelected = _selectedDoctorIndex == index;

    // Check if all slots are full
    final bool isFull = schedules.every((s) => s.remainingQuota <= 0);

    return GestureDetector(
      onTap: isFull
          ? null
          : () {
              setState(() {
                _selectedDoctorIndex = index;
              });
            },
      child: Opacity(
        opacity: isFull ? 0.6 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isSelected && !isFull
                ? Border.all(color: const Color(0xFF2158A1), width: 2)
                : Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start, // Penting agar foto tetap di atas
            children: [
              // Foto Dokter
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child:
                    firstSchedule.doctorPhoto != null &&
                        firstSchedule.doctorPhoto!.isNotEmpty
                    ? Image.network(
                        firstSchedule.doctorPhoto!,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey[300],
                          child: const Icon(Icons.person, color: Colors.grey),
                        ),
                      )
                    : Container(
                        width: 70,
                        height: 70,
                        color: Colors.grey[300],
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
              ),
              const SizedBox(width: 15),

              // Info Dokter & Jadwal
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstSchedule.doctorName,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isFull ? Colors.grey : Colors.black,
                      ),
                    ),
                    if (firstSchedule.specialization != null &&
                        firstSchedule.specialization!.isNotEmpty)
                      Text(
                        firstSchedule.specialization!,
                        style: TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 13,
                          color: Colors.grey[600],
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
                      ),
                    const SizedBox(height: 8),
                    Divider(height: 1, thickness: 0.5, color: Colors.grey[300]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        // 1. UBAH KE START (Biar nempel ke atas dulu)
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // 2. BERI JARAK DARI ATAS (Atur angka ini untuk naik/turun)
          const SizedBox(height: 60),

          Icon(Icons.event_busy, size: 140, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            "Maaf, tidak ada Dokter Spesialis yang Praktik di tanggal ini. Harap Pilih tanggal lainnya",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Instrument Sans',
              fontWeight: FontWeight.w400,
              fontSize: 13,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// Reuse PolkaDotPainter (Jika belum ada di file terpisah)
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
