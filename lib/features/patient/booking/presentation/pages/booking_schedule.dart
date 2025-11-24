import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'scheduled_detail_booking_screen.dart';
import 'completed_detail_booking_screen.dart';
import 'canceled_detail_booking_screen.dart';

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

// 🔹 WARNA TEMA — DIBUAT SEBAGAI CONST
const Color blueDark = Color(0xFF2158A1);
const Color blueLight = Color(0xFF4DAFFF);
const Color redCancel = Color.fromARGB(255, 209, 27, 27);
const Color greenStatus = Color(0xFF84BA1F);
const Color greyBackground = Color(0xFFF0F0F0);
const Color greyBorder = Color(0xFF84BCEA);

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
  int _selectedFilterIndex = 0; // 0 = Semua, 1 = Terjadwal, 2 = Selesai, 3 = Dibatalkan
  String _searchQuery = '';

  List<Booking> get _filteredBookings {
    List<Booking> filtered = _allBookings;

    if (_selectedFilterIndex != 0) {
      final status = _getStatusFromIndex(_selectedFilterIndex);
      filtered = filtered.where((b) => b.status == status).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((b) =>
          b.clinicName.toLowerCase().contains(query) ||
          b.address.toLowerCase().contains(query) ||
          b.doctorName.toLowerCase().contains(query) ||
          b.treatmentPlan.toLowerCase().contains(query) ||
          b.complaint.toLowerCase().contains(query)).toList();
    }

    return filtered;
  }

  BookingStatus _getStatusFromIndex(int index) {
    switch (index) {
      case 1: return BookingStatus.terjadwal;
      case 2: return BookingStatus.selesai;
      case 3: return BookingStatus.dibatalkan;
      default: return BookingStatus.terjadwal;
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
    return SafeArea(
      child: Container(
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
      ),
    );
  }

  Widget _buildHeaderWithSearch(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = screenWidth * 0.08;
    final topPadding = (screenHeight * 0.03).clamp(30.0, 50.0);//diedit aja 
    final bottomPadding = (screenHeight * 0.01).clamp(8.0, 10.0);//diedit aja

    return Container(
      height: 199,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding, // kiri
        topPadding,                // atas
        horizontalPadding, // kanan
        bottomPadding,                // bawah
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        image: DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jadwal Booking',
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Anda dapat melihat Jadwal Booking anda disini',
            style: GoogleFonts.instrumentSans(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 24),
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
                      style: GoogleFonts.instrumentSans(
                        textStyle: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        hintText: "Search",
                        hintStyle: GoogleFonts.instrumentSans(
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 4, right: 2),
                          child: Icon(Icons.search, color: Colors.grey[400], size: 20),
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
                    child: Center(
                      child: Icon(
                        Icons.filter_list,
                        color: blueDark,
                        size: 20,
                      ),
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
                      PopupMenuItem(value: 0, child: _buildFilterItem("Semua", Colors.black)),
                      PopupMenuItem(value: 1, child: _buildFilterItem("Terjadwal", blueDark)),
                      PopupMenuItem(value: 2, child: _buildFilterItem("Selesai", greenStatus)),
                      PopupMenuItem(value: 3, child: _buildFilterItem("Dibatalkan", redCancel)),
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
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.instrumentSans(
            textStyle: TextStyle(
              fontSize: 14,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      width: 300,
      decoration: BoxDecoration(
        color: greyBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // 🔹 LAYER BIRU GRADIENT YANG SLIDE
          AnimatedAlign(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: _currentPageIndex == 0
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: Container(
              width: 150,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [blueLight, blueDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // 🔹 TEKS DI ATAS
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 150,
                height: 36,
                child: Center(
                  child: Text(
                    "Buat Jadwal Booking",
                    style: GoogleFonts.instrumentSans(
                      textStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _currentPageIndex == 0 ? Colors.white : blueDark,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 150,
                height: 36,
                child: Center(
                  child: Text(
                    "Booking Terjadwal",
                    style: GoogleFonts.instrumentSans(
                      textStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _currentPageIndex == 1 ? Colors.white : blueDark,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // 🔹 AREA KLIK
          Positioned.fill(
            left: 0,
            right: 175,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                },
              ),
            ),
          ),
          Positioned.fill(
            left: 175,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _pageController.animateToPage(1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  setState(() {
                    _selectedFilterIndex = 0;
                    _searchQuery = '';
                  });
                },
              ),
            ),
          ),
        ],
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
          Center(
            child: Text(
              "Halaman Buat Jadwal Booking\nakan diisi oleh temanmu",
              textAlign: TextAlign.center,
              style: GoogleFonts.instrumentSans(
                textStyle: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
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
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: InkWell(
        onTap: () {
          if (booking.status == BookingStatus.selesai) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => CompletedDetailBookingScreen(booking: booking)));
          } else if (booking.status == BookingStatus.dibatalkan) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => CanceledDetailBookingScreen(booking: booking)));
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ScheduledDetailBookingScreen(booking: booking)));
          }
        },
        borderRadius: BorderRadius.circular(13),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: greyBorder,
              width: 1.0,
            ),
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
                                  // 🔹 Nama klinik + status dalam satu baris
                                  Row(
                                    children: [
                                      Icon(Icons.local_hospital, color: Colors.black, size: 14),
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
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _getStatusChip(booking.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.location_on, color: Colors.black, size: 14),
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
                                          maxLines: 2,
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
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
        textColor = blueDark;
        break;
      case BookingStatus.selesai:
        text = 'Selesai';
        textColor = greenStatus;
        break;
      case BookingStatus.dibatalkan:
        text = 'Dibatalkan';
        textColor = redCancel;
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
        return blueDark;
      case BookingStatus.selesai:
        return greenStatus;
      case BookingStatus.dibatalkan:
        return redCancel;
    }
  }
}