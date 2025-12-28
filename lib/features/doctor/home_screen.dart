import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:dentalink/core/providers/user_provider.dart'; // Import UserProvider
import 'notification.dart';
import 'article.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/services/article_service.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/models/doctor_booking.dart';
import 'package:dentalink/core/services/doctor_booking_service.dart'
    as booking_service;
import 'package:dentalink/features/doctor/booking/doctor_booking_card.dart';
import 'package:dentalink/features/doctor/booking/doctor_booking_detail_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<DoctorHomeScreen> {
  List<DoctorBooking> _bookings = [];
  bool _isLoadingBookings = true;
  String? _bookingErrorMessage;

  @override
  void initState() {
    super.initState();
    _loadTodayBookings();
    
    // Opsional: Pastikan data dokter termuat jika belum ada
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      if (userProvider.doctor == null) {
        userProvider.fetchDoctorProfile();
      }
    });
  }

  Future<void> _loadTodayBookings() async {
    try {
      setState(() {
        _isLoadingBookings = true;
        _bookingErrorMessage = null;
      });

      final bookings =
          await booking_service.DoctorBookingService.getTodayBookings();

      // Sort by queue number
      bookings.sort((a, b) => a.queueNumber.compareTo(b.queueNumber));

      if (mounted) {
        setState(() {
          _bookings = bookings;
          _isLoadingBookings = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _bookingErrorMessage = e.toString();
          _isLoadingBookings = false;
        });
      }
    }
  }

  void _navigateToBookingDetail(int bookingId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorBookingDetailScreen(bookingId: bookingId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 100;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HEADER & JADWAL ---
            Column(
              children: [
                Hero(tag: "header_gradient", child: _buildHeader()),
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: _buildSchedule(),
                ),
              ],
            ),

            // --- ARTIKEL DENTALINK ---
            const SizedBox(height: 12),
            _buildDoctorArticlesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorArticlesSection() {
    // Instance service artikel
    final ArticleApiService apiService = ArticleApiService();
    const double fixedSectionHeight = 360;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Artikel DentaLink',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                InkWell(
                  onTap: () {
                    // Navigasi ke halaman list lengkap Artikel
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ArticleListScreen(),
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Text(
                        "Selengkapnya",
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.blue,
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: fixedSectionHeight,
            width: double.infinity,
            child: FutureBuilder<List<ArticleModel>>(
              future: apiService.fetchArticles(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const Center(child: Text('Tidak ada artikel'));
                }

                final articles = snapshot.data!;
                final int displayCount = articles.length > 3
                    ? 3
                    : articles.length;

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: displayCount,
                  separatorBuilder: (_, index) => const SizedBox(width: 14),
                  itemBuilder: (_, index) {
                    final article = articles[index];
                    return SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: ArticleCard(data: article, showSaveButton: false),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    // Mengambil data nama dokter dari UserProvider
    final userProvider = Provider.of<UserProvider>(context);
    final doctorName = userProvider.doctor?.user?.fullName ?? "Dokter";

    return Container(
      width: MediaQuery.of(context).size.width,
      height: 269,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.fill,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 29,
                      height: 29,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Graha Dental App",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const Text(
                        "DentaLink",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat Datang,',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    doctorName, // Teks ini sekarang dinamis dari Provider
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSchedule() {
    if (_isLoadingBookings) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_bookingErrorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Gagal memuat data booking',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  _bookingErrorMessage!,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadTodayBookings,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_bookings.isEmpty) {
      return _buildEmptyState();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: _bookings.map((booking) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DoctorBookingCard(
              booking: booking,
              onDetailPressed: () =>
                  _navigateToBookingDetail(booking.bookingId),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.hourglass_empty, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'Tidak ada jadwal pasien untuk Anda hari ini',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}