import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'scheduled_detail_booking_screen.dart';
import 'completed_detail_booking_screen.dart';
import 'canceled_detail_booking_screen.dart';
import 'list_klinik.dart';

// --- Model Data ---
enum BookingStatus { terjadwal, selesai, dibatalkan }

class Booking {
  final String imageUrl;
  final String clinicName;
  final String address;
  final String date;
  final String time;
  final BookingStatus status;
  final String doctorName;
  final String treatmentPlan;
  final String complaint;

  Booking({
    required this.imageUrl,
    required this.clinicName,
    required this.address,
    required this.date,
    required this.time,
    required this.status,
    required this.doctorName,
    required this.treatmentPlan,
    required this.complaint,
  });
}

// --- LAYAR UTAMA ---
class JadwalBookingScreen extends StatefulWidget {
  const JadwalBookingScreen({super.key});

  @override
  State<JadwalBookingScreen> createState() => _JadwalBookingScreenState();
}

class _JadwalBookingScreenState extends State<JadwalBookingScreen> {
  final List<Booking> _allBookings = [
    Booking(
      clinicName: 'Yharnam Clinic',
      address: 'Jl. Disana, belok kiri, belok kanan, lokasi di Kanan Jalan',
      date: 'Selasa, 10 Oktober 2025',
      time: '09:00',
      status: BookingStatus.terjadwal,
      imageUrl: 'assets/images/Rectangle_64.png',
      doctorName: 'dr. Anisa Putri, Sp.KG',
      treatmentPlan: 'Pembersihan karang gigi',
      complaint: 'Gigi sensitive saat minum dingin',
    ),
    Booking(
      clinicName: 'Yharnam Clinic',
      address: 'Jl. Disana, belok kiri, belok kanan, lokasi di Kanan Jalan',
      date: 'Selasa, 10 Oktober 2025',
      time: '14:00',
      status: BookingStatus.selesai,
      imageUrl: 'assets/images/Rectangle_64.png',
      doctorName: 'dr. Anisa Putri, Sp.KG',
      treatmentPlan: 'Pembersihan karang gigi',
      complaint: 'Gigi sensitive saat minum dingin',
    ),
    Booking(
      clinicName: 'Yharnam Clinic',
      address: 'Jl. Disana, belok kiri, belok kanan, lokasi di Kanan Jalan',
      date: 'Selasa, 10 Oktober 2025',
      time: '11:30',
      status: BookingStatus.dibatalkan,
      imageUrl: 'assets/images/Rectangle_64.png',
      doctorName: 'dr. Anisa Putri, Sp.KG',
      treatmentPlan: 'Pembersihan karang gigi',
      complaint: 'Gigi sensitive saat minum dingin',
    ),
    Booking(
      clinicName: 'Central Clinic',
      address: 'Jl. Tengah Kota No. 123',
      date: 'Rabu, 11 Oktober 2025',
      time: '10:00',
      status: BookingStatus.terjadwal,
      imageUrl: 'assets/images/Rectangle_64.png',
      doctorName: 'dr. Anisa Putri, Sp.KG',
      treatmentPlan: 'Pembersihan karang gigi',
      complaint: 'Gigi sensitive saat minum dingin',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPageIndex = 0;
  int _selectedFilterIndex =
      0; // 0 = Semua, 1 = Terjadwal, 2 = Selesai, 3 = Dibatalkan
  String _searchQuery = '';

  List<Booking> get _filteredBookings {
    List<Booking> filtered = _allBookings;

    if (_selectedFilterIndex != 0) {
      final status = _getStatusFromIndex(_selectedFilterIndex);
      filtered = filtered.where((b) => b.status == status).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (b) =>
                b.clinicName.toLowerCase().contains(query) ||
                b.address.toLowerCase().contains(query) ||
                b.doctorName.toLowerCase().contains(query) ||
                b.treatmentPlan.toLowerCase().contains(query) ||
                b.complaint.toLowerCase().contains(query),
          )
          .toList();
    }

    return filtered;
  }

  BookingStatus _getStatusFromIndex(int index) {
    switch (index) {
      case 1:
        return BookingStatus.terjadwal;
      case 2:
        return BookingStatus.selesai;
      case 3:
        return BookingStatus.dibatalkan;
      default:
        return BookingStatus.terjadwal;
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPageIndex = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildHeaderWithSearch(context),
          const SizedBox(height: 16),
          _buildTabBar(),
          const SizedBox(height: 8),
          _buildTabContent(),
        ],
      ),
    );
  }

  Widget _buildHeaderWithSearch(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(32, 35, 32, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(50),
          bottomRight: Radius.circular(50),
        ),
        image: DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Booking Klinik',
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 37,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        hintText: "Cari booking...",
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 8, right: 4),
                          child: Icon(
                            Icons.search,
                            color: Colors.grey[400],
                            size: 20,
                          ),
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: PopupMenuButton<int>(
                    icon: Icon(
                      Icons.filter_list,
                      color: Colors.grey[400],
                      size: 20,
                    ),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey[300]!),
                    ),
                    onSelected: (int index) {
                      setState(() {
                        _selectedFilterIndex = index;
                        _searchQuery = '';
                      });
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 0,
                        child: _buildFilterItem("Semua", Colors.black),
                      ),
                      PopupMenuItem(
                        value: 1,
                        child: _buildFilterItem("Terjadwal", Color(0xFF2158A1)),
                      ),
                      PopupMenuItem(
                        value: 2,
                        child: _buildFilterItem("Selesai", Color(0xFF84BA1F)),
                      ),
                      PopupMenuItem(
                        value: 3,
                        child: _buildFilterItem(
                          "Dibatalkan",
                          Color(0xFFE94242),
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
    );
  }

  Widget _buildFilterItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.instrumentSans(
            textStyle: TextStyle(fontSize: 14, color: color),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF0F0F0), // abu-abu muda
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize
            .min, // 👈 ini kuncinya! agar tidak stretch ke lebar layar
        children: [
          // 🔹 Tombol 1
          // 🔹 Tombol 1: "Buat Jadwal Booking"
          Container(
            width: 175,
            height: 45,
            child: GestureDetector(
              onTap: () {
                _pageController.animateToPage(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient:
                      _currentPageIndex ==
                          0 // 👈 Tambahkan ini!
                      ? LinearGradient(
                          colors: [Color(0xFF4DAFFF), Color(0xFF2158A1)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    "Buat Jadwal Booking",
                    style: GoogleFonts.instrumentSans(
                      textStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _currentPageIndex == 0
                            ? Colors.white
                            : Color(0xFF2158A1), // ✅ teks putih saat aktif
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 🔹 Tombol 2: "Booking Terjadwal"
          Container(
            width: 175,
            height: 44,
            child: GestureDetector(
              onTap: () {
                _pageController.animateToPage(
                  1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
                setState(() {
                  _selectedFilterIndex = 0;
                  _searchQuery = '';
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: _currentPageIndex == 1
                      ? LinearGradient(
                          colors: [Color(0xFF4DAFFF), Color(0xFF2158A1)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    "Booking Terjadwal",
                    style: GoogleFonts.instrumentSans(
                      textStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _currentPageIndex == 1
                            ? Colors.white
                            : Color(0xFF2158A1),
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

  Widget _buildTab(String label, int index) {
    final bool isSelected = _currentPageIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          if (index == 1) {
            setState(() {
              _selectedFilterIndex = 0;
              _searchQuery = '';
            });
          }
        },
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: isSelected ? null : Color(0xFFF0F0F0),
            gradient: isSelected
                ? LinearGradient(
                    colors: [Color(0xFF4DAFFF), Color(0xFF2158A1)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(20), // ✅ SEMUA SISI BULAT
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.instrumentSans(
                textStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Color(0xFF4DAFFF),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return Expanded(
      child: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentPageIndex = index;
            if (index == 1) {
              _selectedFilterIndex = 0;
              _searchQuery = '';
            }
          });
        },
        children: [
          // Tab 1: Buat Jadwal Booking
          const KlinikListScreen(),
          // Tab 2: Booking Terjadwal
          _buildBookingList(),
        ],
      ),
    );
  }

  Widget _buildBookingList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      itemCount: _filteredBookings.length,
      itemBuilder: (context, index) {
        final booking = _filteredBookings[index];
        return _buildBookingCard(booking);
      },
    );
  }

  Widget _buildBookingCard(Booking booking) {
    Color statusColor = _getStatusColor(booking.status);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: InkWell(
        onTap: () {
          if (booking.status == BookingStatus.selesai) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CompletedDetailBookingScreen(booking: booking),
              ),
            );
          } else if (booking.status == BookingStatus.dibatalkan) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CanceledDetailBookingScreen(booking: booking),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ScheduledDetailBookingScreen(booking: booking),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(13),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Color(0xFF84BCEA), width: 1.0),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 98,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.asset(
                                booking.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.local_hospital,
                                        color: Colors.black,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          booking.clinicName,
                                          style: GoogleFonts.instrumentSans(
                                            textStyle: const TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        color: Colors.black,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          booking.address,
                                          style: GoogleFonts.instrumentSans(
                                            textStyle: const TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 10,
                                            ),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _getStatusChip(booking.status),
                          ],
                        ),
                        const Divider(height: 24),
                        Text(
                          '${booking.date} · ${booking.time}',
                          style: GoogleFonts.instrumentSans(
                            textStyle: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 18,
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getStatusChip(BookingStatus status) {
    String text;
    Color textColor;
    switch (status) {
      case BookingStatus.terjadwal:
        text = 'Terjadwal';
        textColor = Color(0xFF2158A1);
        break;
      case BookingStatus.selesai:
        text = 'Selesai';
        textColor = Color(0xFF84BA1F);
        break;
      case BookingStatus.dibatalkan:
        text = 'Dibatalkan';
        textColor = Color(0xFFE94242);
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(color: textColor),
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.instrumentSans(
          textStyle: TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.terjadwal:
        return Color(0xFF2158A1);
      case BookingStatus.selesai:
        return Color(0xFF84BA1F);
      case BookingStatus.dibatalkan:
        return Color(0xFFE94242);
    }
  }
}
