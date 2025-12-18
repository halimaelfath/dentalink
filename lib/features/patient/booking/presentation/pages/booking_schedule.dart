// ignore_for_file: sort_child_properties_last
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// 🔹 Import Model & Service (Sesuaikan path jika perlu)
import '/features/patient/booking/booking_schedule_model/booking_schedule_model.dart';
import '/core/services/booking_schedule_service.dart';

// 🔹 Import Halaman Detail
import 'scheduled_detail_booking_screen.dart';
import 'completed_detail_booking_screen.dart';
import 'canceled_detail_booking_screen.dart';
import 'list_klinik.dart';

// 🔹 WARNA TEMA
const Color blueDark = Color(0xFF2158A1);
const Color blueLight = Color(0xFF4DAFFF);
const Color redCancel = Color.fromARGB(255, 209, 27, 27);
const Color greenStatus = Color(0xFF84BA1F);
const Color greyBackground = Color(0xFFF0F0F0);
const Color greyBorder = Color(0xFF84BCEA);

class JadwalBookingScreen extends StatefulWidget {
  final int initialIndex;
  const JadwalBookingScreen({super.key, this.initialIndex = 0});

  @override
  State<JadwalBookingScreen> createState() => _JadwalBookingScreenState();
}

class _JadwalBookingScreenState extends State<JadwalBookingScreen> {
  // 🔹 LOGIC VARIABLES
  final BookingService _bookingService = BookingService();
  List<Booking> _bookings = [];
  bool _isLoading = true;

  // 🔹 UI VARIABLES
  late final PageController _pageController;
  late int _currentPageIndex;
  int _selectedFilterIndex = 0; // 0=Semua, 1=Terjadwal, 2=Selesai, 3=Batal
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentPageIndex = widget.initialIndex.clamp(0, 1);
    _pageController = PageController(initialPage: _currentPageIndex);

    if (_currentPageIndex == 1) {
      _fetchBookings(); // Ambil data jika langsung ke tab Booking Terjadwal
    }

    _pageController.addListener(() {
      setState(() {
        _currentPageIndex = _pageController.page?.round() ?? 0;
      });
    });

    // Add listener untuk search controller
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // 🔹 FUNGSI AMBIL DATA API
  Future<void> _fetchBookings() async {
    // Jangan set loading true jika ini adalah refresh (tarik ke bawah)
    if (_bookings.isEmpty) {
      setState(() => _isLoading = true);
    }

    try {
      final data = await _bookingService.getMyBookings();
      if (mounted) {
        setState(() {
          _bookings = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        debugPrint("Error fetching bookings: $e");
        // Opsional: Tampilkan snackbar error
      }
    }
  }

  // 🔹 FUNGSI FILTER DATA
  List<Booking> get _filteredBookings {
    List<Booking> filtered = _bookings;

    // Filter berdasarkan Tab
    if (_selectedFilterIndex != 0) {
      final status = _getStatusFromIndex(_selectedFilterIndex);
      filtered = filtered.where((b) => b.status == status).toList();
    }

    // Filter berdasarkan Search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase().trim();
      filtered = filtered
          .where(
            (b) =>
                (b.clinicName.isNotEmpty &&
                    b.clinicName.toLowerCase().contains(query)) ||
                (b.clinicAddress.isNotEmpty &&
                    b.clinicAddress.toLowerCase().contains(query)) ||
                (b.doctorName.isNotEmpty &&
                    b.doctorName.toLowerCase().contains(query)) ||
                (b.treatmentPlan.isNotEmpty &&
                    b.treatmentPlan.toLowerCase().contains(query)),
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,
      backgroundColor: Colors.white,
      body: Column(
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

  // 🔹 HEADER & SEARCH BAR
  Widget _buildHeaderWithSearch(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = screenWidth * 0.08;
    final topPadding = (screenHeight * 0.03).clamp(30.0, 50.0) + MediaQuery.of(context).padding.top;
    final bottomPadding = (screenHeight * 0.01).clamp(8.0, 10.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topPadding,
        horizontalPadding,
        bottomPadding,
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
          const SizedBox(height: 10),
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
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.trim();
                        });
                      },
                      style: GoogleFonts.instrumentSans(
                        textStyle: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        hintText: "Search",
                        hintStyle: GoogleFonts.instrumentSans(
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 4, right: 2),
                          child: Icon(
                            Icons.search,
                            color: Colors.grey[400],
                            size: 20,
                          ),
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                color: Colors.grey[400],
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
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
                      child: Icon(Icons.filter_list, color: blueDark, size: 20),
                    ),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey[300]!),
                    ),
                    onSelected: (int index) {
                      setState(() {
                        _selectedFilterIndex = index;
                        _searchController.clear();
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
                        child: _buildFilterItem("Terjadwal", blueDark),
                      ),
                      PopupMenuItem(
                        value: 2,
                        child: _buildFilterItem("Selesai", greenStatus),
                      ),
                      PopupMenuItem(
                        value: 3,
                        child: _buildFilterItem("Dibatalkan", redCancel),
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

  // 🔹 TAB BAR CUSTOM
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
                gradient: const LinearGradient(
                  colors: [blueLight, blueDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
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
          Positioned.fill(
            left: 0,
            right: 150,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _pageController.animateToPage(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            left: 150,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _pageController.animateToPage(
                    1,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                  setState(() {
                    _selectedFilterIndex = 0;
                    _searchController.clear();
                    _searchQuery = '';
                    _fetchBookings();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 TAB CONTENT
  Widget _buildTabContent() {
    return Expanded(
      child: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentPageIndex = index;
            if (index == 1) {
              _selectedFilterIndex = 0;
              _searchController.clear();
              _searchQuery = '';
              _fetchBookings();
            }
          });
        },
        children: [
          // Tab 1: Buat Jadwal Booking
          const KlinikListScreen(),
          // Tab 2: List Booking (Data API)
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: blueDark))
              : _bookings.isEmpty
              ? Center(
                  child: Text(
                    "Belum ada riwayat booking",
                    style: GoogleFonts.instrumentSans(color: Colors.grey),
                  ),
                )
              : _buildBookingList(),
        ],
      ),
    );
  }

  Widget _buildBookingList() {
    // 🔹 PULL TO REFRESH
    return RefreshIndicator(
      onRefresh: _fetchBookings,
      color: blueDark,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        itemCount: _filteredBookings.length,
        itemBuilder: (context, index) {
          final booking = _filteredBookings[index];
          return _buildBookingCard(booking);
        },
      ),
    );
  }

  // 🔹 CARD ITEM
  Widget _buildBookingCard(Booking booking) {
    Color statusColor = _getStatusColor(booking.status);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: InkWell(
        onTap: () async {
          // 🔹 Logic Navigasi ke Detail
          bool? shouldRefresh;

          if (booking.status == BookingStatus.selesai) {
            shouldRefresh = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CompletedDetailBookingScreen(booking: booking),
              ),
            );
          } else if (booking.status == BookingStatus.dibatalkan) {
            shouldRefresh = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CanceledDetailBookingScreen(booking: booking),
              ),
            );
          } else {
            shouldRefresh = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ScheduledDetailBookingScreen(booking: booking),
              ),
            );
          }

          // 🔹 Refresh list jika ada perubahan di detail page
          if (shouldRefresh == true) {
            _fetchBookings();
          }
        },
        borderRadius: BorderRadius.circular(13),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: greyBorder, width: 1.0),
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
                              // 🔹 GAMBAR DARI HELPER (Support Network + Asset)
                              child: SizedBox(
                                width: 60,
                                height: 60,
                                child: _buildImage(booking.imageUrl),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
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
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _getStatusChip(booking.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        color: Colors.black,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          booking.clinicAddress,
                                          style: GoogleFonts.instrumentSans(
                                            textStyle: const TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 10,
                                            ),
                                          ),
                                          maxLines: 2,
                                        ),
                                      ),
                                    ],
                                  ),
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

  // 🔹 HELPER MENAMPILKAN GAMBAR
  Widget _buildImage(String imagePath) {
    // Cek apakah URL valid dari internet
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Jika gagal, pakai default asset
          return Image.asset(
            'assets/images/Rectangle_64.png',
            fit: BoxFit.cover,
          );
        },
      );
    } else {
      // Jika path lokal atau dummy
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported),
          );
        },
      );
    }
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
