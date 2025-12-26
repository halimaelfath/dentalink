import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'package:dentalink/core/models/schedule.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/services/message_service.dart';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProfilDokterPage extends StatefulWidget {
  final int? doctorId;
  final String? doctorName;
  final String? doctorRole;
  final String? doctorAvatar;
  final bool isOnline;
  final Map<String, List<Schedule>>? doctorSchedules;

  const ProfilDokterPage({
    super.key,
    this.doctorId,
    this.doctorName,
    this.doctorRole,
    this.doctorAvatar,
    this.isOnline = false,
    this.doctorSchedules,
  });

  @override
  State<ProfilDokterPage> createState() => _ProfilDokterPageState();
}

class _ProfilDokterPageState extends State<ProfilDokterPage> {
  Map<String, List<Schedule>>? _schedules;
  bool _isLoading = false;
  bool? _currentDoctorStatus;
  Timer? _statusPollingTimer;

  String? _doctorSpecialization;

  @override
  void initState() {
    super.initState();
    _schedules = widget
        .doctorSchedules; // Gunakan schedules dari parameter jika tersedia
    // Jika tidak ada schedules dari parameter atau jika doctorId tersedia, ambil dari API untuk data terbaru
    if (widget.doctorId != null) {
      _fetchDoctorSchedules();
      _fetchDoctorDetails(); // Fetch detailed doctor information including specialization
    }

    // Ambil status awal dokter
    _currentDoctorStatus = widget.isOnline;

    // Mulai polling status dokter setiap 5 detik
    if (widget.doctorId != null) {
      _statusPollingTimer = Timer.periodic(const Duration(seconds: 5), (
        timer,
      ) async {
        await _updateDoctorStatus();
      });
    }

    // Tambahkan listener untuk update status real-time via WebSocket
    ChatService.addStatusUpdateListener(_handleStatusUpdate);
  }

  // Function to fetch detailed doctor information including specialization
  Future<void> _fetchDoctorDetails() async {
    if (widget.doctorId == null) {
      debugPrint('Error: doctorId is null, cannot fetch doctor details');
      return;
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      if (token == null) {
        debugPrint('No auth token found');
        return;
      }

      // Get detailed doctor information including specialization
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctor/${widget.doctorId}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        setState(() {
          _doctorSpecialization =
              data['specialization'] ??
              data['specialist'] ??
              data['spesialisasi'] ??
              widget.doctorRole ??
              'Spesialis Dokter Umum';
        });
      } else {
        debugPrint(
          'Gagal mengambil detail dokter: ${response.statusCode} - ${response.body}',
        );
        // Use specialization from widget if API call fails
        setState(() {
          _doctorSpecialization = widget.doctorRole ?? 'Spesialis Dokter Umum';
        });
      }
    } catch (e) {
      debugPrint('Error fetching doctor details: $e');
      setState(() {
        _doctorSpecialization = widget.doctorRole ?? 'Spesialis Dokter Umum';
      });
    }
  }

  // Function untuk mengupdate status dokter secara berkala
  Future<void> _updateDoctorStatus() async {
    if (widget.doctorId == null) return;

    try {
      final doctor = await ChatService.getDoctorById(widget.doctorId!);
      if (doctor != null && mounted) {
        // Update status dokter jika berubah
        if (doctor.isOnline != _currentDoctorStatus) {
          setState(() {
            _currentDoctorStatus = doctor.isOnline;
          });
        }
      }
    } catch (e) {
      debugPrint('Gagal mengupdate status dokter: $e');
    }
  }

  // Function untuk mengambil jadwal dokter dari API
  Future<void> _fetchDoctorSchedules() async {
    // Cek apakah kita memiliki doctorId
    if (widget.doctorId == null) {
      debugPrint('Error: doctorId is null, cannot fetch schedules');
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Gunakan MessageService untuk mengambil jadwal dokter dari API
      final fetchedSchedules = await MessageService.getDoctorSchedule(
        widget.doctorId!,
      );

      if (mounted) {
        setState(() {
          _schedules = fetchedSchedules;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching doctor schedules: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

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
                  widget.doctorAvatar ?? 'assets/images/ava.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.person, size: 80, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- 2. INFO DOKTER ---
            Text(
              widget.doctorName ?? 'dr. Bagas Eka Pras',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _doctorSpecialization ??
                  widget.doctorRole ??
                  'Spesialis Dokter Umum',
              textAlign: TextAlign.center,
              style: GoogleFonts.istokWeb(fontSize: 14, color: Colors.black87),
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
                  colors: (_currentDoctorStatus ?? widget.isOnline)
                      ? [
                          AppColors.darkBlue,
                          AppColors.lightBlue,
                        ] // Dark -> Light
                      : [
                          AppColors.darkRed,
                          AppColors.lightRed,
                        ], // Dark -> Light
                ),
              ),
              child: Text(
                (_currentDoctorStatus ?? widget.isOnline)
                    ? 'Online'
                    : 'Offline',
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

            // --- LIST JADWAL DINAMIS ---
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ...[
                'Senin',
                'Selasa',
                'Rabu',
                'Kamis',
                'Jum\'at',
                'Sabtu',
                'Minggu',
              ].map((day) => _buildDayScheduleCard(day)),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDayScheduleCard(String day) {
    // Ambil jadwal untuk hari tertentu dari parameter schedules (bisa dari state lokal atau widget)
    List<Schedule> daySchedules = [];
    final schedules = _schedules ?? widget.doctorSchedules;
    if (schedules != null && schedules.containsKey(day.toLowerCase())) {
      daySchedules = schedules[day.toLowerCase()]!;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
            decoration: BoxDecoration(
              color: daySchedules.isEmpty
                  ? const Color(0xFFFF4545)
                  : const Color(0xFF2158A1),
              borderRadius: const BorderRadius.only(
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

          // Isi Jadwal - Tampilkan jadwal jika tersedia
          if (daySchedules.isNotEmpty)
            ...daySchedules.asMap().entries.map((entry) {
              int index = entry.key;
              Schedule schedule = entry.value;
              return Column(
                children: [
                  _buildTimeRow(schedule.time, schedule.clinic),
                  if (index <
                      daySchedules.length -
                          1) // Tambahkan divider kecuali untuk item terakhir
                    const Divider(height: 1, color: Colors.grey),
                ],
              );
            })
          else
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Tidak Ada Jadwal Praktek",
                style: GoogleFonts.instrumentSans(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- LAYOUT BARIS (FIXED: RESPONSIVE WIDTH + NO OVERFLOW) ---
  Widget _buildTimeRow(String time, String clinic) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. KOLOM WAKTU
          Row(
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

          // 2. SPACER (Jarak Pemisah Otomatis)
          // Ini akan mengisi ruang kosong dan mendorong kolom Klinik ke kanan
          const Spacer(),

          // 3. KOLOM KLINIK (Responsif)
          // Gunakan Flexible agar tidak overflow di layar kecil
          Flexible(
            child: Row(
              children: [
                const Icon(
                  Icons.local_hospital_outlined,
                  size: 20,
                  color: Colors.black87,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    clinic,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Handle update status real-time dari WebSocket
  void _handleStatusUpdate(Map<String, dynamic> statusData) {
    if (mounted && widget.doctorId != null) {
      final userId = statusData['user_id'];
      final isOnline = statusData['is_online'];

      // Hanya update jika ini adalah dokter yang sedang ditampilkan
      if (userId == widget.doctorId) {
        setState(() {
          _currentDoctorStatus = isOnline;
        });
      }
    }
  }

  @override
  void dispose() {
    _statusPollingTimer?.cancel();
    // Hapus listener status update
    ChatService.removeStatusUpdateListener(_handleStatusUpdate);
    super.dispose();
  }
}
