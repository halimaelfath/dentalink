import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dentalink/core/models/doctor_booking.dart';
import 'package:dentalink/core/services/doctor_booking_service.dart'
    as booking_service;
import 'package:dentalink/features/doctor/booking/doctor_booking_detail_screen.dart';

class DoctorSchedulePage extends StatefulWidget {
  const DoctorSchedulePage({super.key});

  @override
  State<DoctorSchedulePage> createState() => _DoctorSchedulePageState();
}

class _DoctorSchedulePageState extends State<DoctorSchedulePage> {
  // State variables
  List<DoctorBooking> _allBookings = [];
  List<DoctorBooking> _filteredBookings = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  // Default filter: Terbaru
  String _currentFilter =
      'oldest'; // Options: 'newest', 'oldest', 'today', 'tomorrow'

  @override
  void initState() {
    super.initState();
    _fetchSchedule();
  }

  Future<void> _fetchSchedule() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final bookings =
          await booking_service.DoctorBookingService.getAllBookings();

      if (mounted) {
        setState(() {
          _allBookings = bookings;
          // Terapkan filter default (Terbaru) saat pertama load
          _applyFilterLogic('oldest', bookings);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // Logic inti untuk filter dan sorting
  void _applyFilterLogic(String filterType, List<DoctorBooking> sourceData) {
    List<DoctorBooking> tempBookings = List.from(sourceData);
    DateTime now = DateTime.now();

    // Format tanggal yyyy-MM-dd untuk perbandingan string
    String todayStr = DateFormat('yyyy-MM-dd').format(now);
    String tomorrowStr = DateFormat(
      'yyyy-MM-dd',
    ).format(now.add(const Duration(days: 1)));

    switch (filterType) {
      case 'today':
        tempBookings = sourceData
            .where((b) => b.bookingDate == todayStr)
            .toList();
        // Tetap urutkan by jam jika perlu, atau default queue
        tempBookings.sort((a, b) => a.queueNumber.compareTo(b.queueNumber));
        break;

      case 'tomorrow':
        tempBookings = sourceData
            .where((b) => b.bookingDate == tomorrowStr)
            .toList();
        tempBookings.sort((a, b) => a.queueNumber.compareTo(b.queueNumber));
        break;

      case 'newest':
        // Reset ke semua data, lalu sort DESC
        tempBookings.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
        break;

      case 'oldest':
      default:
        // Reset ke semua data, lalu sort ASC
        tempBookings.sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
        break;
    }

    // Jika ada search query aktif, filter lagi hasilnya
    if (_searchQuery.isNotEmpty) {
      tempBookings = tempBookings.where((booking) {
        final name = booking.patientName?.toLowerCase() ?? '';
        final date = booking.bookingDate.toLowerCase();
        final searchLower = _searchQuery.toLowerCase();
        return name.contains(searchLower) || date.contains(searchLower);
      }).toList();
    }

    setState(() {
      _currentFilter = filterType;
      _filteredBookings = tempBookings;
    });
  }

  // Handler Search Bar
  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    // Re-apply filter saat ini dengan query baru
    _applyFilterLogic(_currentFilter, _allBookings);
  }

  // Handler Navigasi Detail
  void _navigateToDetail(int bookingId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorBookingDetailScreen(bookingId: bookingId),
      ),
    );
  }

  // --- UI Components ---

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Urutkan & Filter',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2158A1),
                ),
              ),
              const SizedBox(height: 16),
              _buildFilterOption('oldest', 'Terlama', Icons.update),
              _buildFilterOption('newest', 'Terbaru', Icons.history),
              const Divider(height: 24),
              _buildFilterOption('today', 'Hari Ini', Icons.today),
              _buildFilterOption('tomorrow', 'Besok', Icons.event),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(String value, String label, IconData icon) {
    final bool isSelected = _currentFilter == value;
    return InkWell(
      onTap: () {
        _applyFilterLogic(value, _allBookings);
        Navigator.pop(context); // Tutup bottom sheet
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? const Color(0xFF4285F4) : Colors.grey[600],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Instrument Sans',
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF4285F4) : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, color: Color(0xFF4285F4), size: 20),
          ],
        ),
      ),
    );
  }

  String _formatDateDisplay(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final days = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];
      final months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatCreatedDate(String? dateTimeString) {
    if (dateTimeString == null) return '-';
    try {
      final date = DateTime.parse(dateTimeString);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.arrow_back_ios,
                          color: Color(0xFF2158A1),
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Kembali',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2158A1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Jadwal Praktik',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2158A1),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Jadwal Praktik anda ke Pasien Dentalink',
                    style: TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 14,
                      color: Color(0xFF7A7A7A),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar & Filter Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: const Color(0xFFBADDFE),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        onChanged: _onSearchChanged,
                        style: const TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Cari pasien...',
                          hintStyle: TextStyle(
                            color: Color(0xFFAAAAAA),
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Color(0xFFAAAAAA),
                            size: 22,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Filter Button
                  GestureDetector(
                    onTap: _showSortBottomSheet,
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        // Ubah warna jika filter aktif (selain default)
                        color: _currentFilter != 'oldest'
                            ? const Color(0xFF4285F4)
                            : const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.filter_list,
                        color: _currentFilter != 'oldest'
                            ? Colors.white
                            : const Color(0xFF4285F4),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Indikator Filter Aktif (Opsional, agar user tahu sedang memfilter)
            if (_currentFilter != 'newest' && _currentFilter != 'oldest')
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Text(
                      'Menampilkan jadwal: ',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      _currentFilter == 'today' ? 'Hari Ini' : 'Besok',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2158A1),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 10),

            // List Content
            Expanded(child: _buildListContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildListContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 10),
            Text(_errorMessage!, textAlign: TextAlign.center),
            TextButton(
              onPressed: _fetchSchedule,
              child: const Text("Coba Lagi"),
            ),
          ],
        ),
      );
    }

    if (_filteredBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 60,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              "Tidak ada jadwal ditemukan",
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      itemCount: _filteredBookings.length,
      itemBuilder: (context, index) {
        final booking = _filteredBookings[index];
        return GestureDetector(
          onTap: () => _navigateToDetail(booking.bookingId),
          child: _buildScheduleCard(booking),
        );
      },
    );
  }

  Widget _buildScheduleCard(DoctorBooking booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(13, 0, 0, 0),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Bagian Atas: Avatar & Nama ---
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  shape: BoxShape.circle,
                  image: booking.patientPhoto != null
                      ? DecorationImage(
                          image: NetworkImage(booking.patientPhoto!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: booking.patientPhoto == null
                    ? const Icon(
                        Icons.person_outline,
                        color: Color(0xFF2158A1),
                        size: 28,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.patientName ?? 'Tanpa Nama',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2158A1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Dibuat pada: ${_formatCreatedDate(booking.createdAt ?? booking.bookingDate)}',
                      style: const TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 11,
                        color: Color(0xFF4A4A4A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: Color(0xFFEEEEEE), thickness: 1.5),
          const SizedBox(height: 12),

          // --- Bagian Bawah: Tanggal, Waktu, Lokasi ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // TANGGAL (Di Kiri)
              Flexible(
                flex: 4,
                child: _buildIconText(
                  Icons.calendar_today_outlined,
                  _formatDateDisplay(booking.bookingDate),
                ),
              ),

              const SizedBox(width: 8),

              // WAKTU (Di Tengah/Kanan dikit)
              Flexible(
                flex: 2,
                child: _buildIconText(
                  Icons.access_time,
                  booking.startTime ?? '-',
                ),
              ),

              const SizedBox(width: 8),

              // KLINIK (Di Kanan)
              Flexible(
                flex: 3,
                child: _buildIconText(
                  Icons.local_hospital_outlined,
                  booking.clinicName ?? 'Dentalink',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconText(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF212121)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Instrument Sans',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4A4A4A),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
