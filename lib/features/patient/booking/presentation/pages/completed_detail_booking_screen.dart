import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// 🔹 Import Model Data yang Benar
import '/features/patient/booking/booking_schedule_model/booking_schedule_model.dart';
import '/features/patient/layouts/navbar.dart';
import '/features/patient/booking/presentation/pages/booking_review_page.dart';
import '/core/services/booking_schedule_service.dart';

// 🔹 Warna tema
const Color blueDark = Color(0xFF2158A1);
const Color blueLight = Color(0xFF4DAFFF);

class CompletedDetailBookingScreen extends StatefulWidget {
  final Booking booking;

  const CompletedDetailBookingScreen({super.key, required this.booking});

  @override
  State<CompletedDetailBookingScreen> createState() =>
      _CompletedDetailBookingScreenState();
}

class _CompletedDetailBookingScreenState
    extends State<CompletedDetailBookingScreen> {
  late Booking _booking;
  bool _shouldRefresh = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  bool get _isReviewed =>
      _booking.reviewedAt != null && _booking.reviewedAt!.isNotEmpty;

  Future<void> _navigateToReview() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingReviewPage(booking: _booking),
      ),
    );

    // Jika review berhasil dikirim, refresh data booking
    if (result == true && mounted) {
      // Refresh booking data dari API
      await _refreshBookingData();
    }
  }

  Future<void> _refreshBookingData() async {
    try {
      // Fetch booking data dari API
      final bookingService = BookingService();
      final bookings = await bookingService.getMyBookings();

      // Cari booking yang sesuai dengan ID
      final updatedBooking = bookings.firstWhere(
        (b) => b.id == _booking.id,
        orElse: () => _booking,
      );

      if (mounted) {
        setState(() {
          _booking = updatedBooking;
          _shouldRefresh = true; // Mark untuk return true saat pop
        });
      }
    } catch (e) {
      // Jika error, tetap update state lokal sebagai fallback
      if (mounted) {
        setState(() {
          _booking = Booking(
            id: _booking.id,
            clinicName: _booking.clinicName,
            clinicAddress: _booking.clinicAddress,
            clinicLatitude: _booking.clinicLatitude,
            clinicLongitude: _booking.clinicLongitude,
            date: _booking.date,
            time: _booking.time,
            status: _booking.status,
            doctorName: _booking.doctorName,
            treatmentPlan: _booking.treatmentPlan,
            complaint: _booking.complaint,
            rating: _booking.rating,
            review: _booking.review,
            reviewedAt: DateTime.now().toIso8601String(),
            doctorSpecialization: _booking.doctorSpecialization,
            doctorAvatar: _booking.doctorAvatar,
          );
          _shouldRefresh = true; // Mark untuk return true saat pop
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Return true jika review berhasil dikirim untuk trigger refresh list
        if (_shouldRefresh) {
          Navigator.of(context).pop(true);
          return false; // Prevent default pop
        }
        return true; // Allow default pop
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // 🔹 HEADER GRADIEN
              Container(
                height: 66,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [blueDark, blueLight],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MainPage(initialIndex: 2),
                            ),
                            (route) => false,
                          );
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Center(
                            child: Icon(
                              Icons.chevron_left,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Detail Booking",
                        style: GoogleFonts.poppins(
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 KONTEN UTAMA
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: blueLight, width: 1.0),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Gambar Klinik
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 16,
                                left: 16,
                                right: 16,
                              ),
                            ),
                            // Detail
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildDetailRow(
                                    icon: Icons.local_hospital_outlined,
                                    title: "Nama Klinik",
                                    subtitle: _booking.clinicName,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildDetailRow(
                                    icon: Icons.location_on_outlined,
                                    title: "Alamat Klinik",
                                    subtitle: _booking.clinicAddress,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildDetailRow(
                                    icon: Icons.date_range,
                                    title: "Tanggal Reservasi",
                                    subtitle:
                                        '${_booking.date} - ${_booking.time}',
                                  ),
                                  const SizedBox(height: 16),

                                  _buildDoctorRow(
                                    title: "Dokter",
                                    doctorName: _booking.doctorName,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildDetailRow(
                                    icon: Icons.healing,
                                    title: "Rencana Perawatan",
                                    subtitle: _booking.treatmentPlan,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildDetailRow(
                                    icon: Icons.note_add_outlined,
                                    title: "Keluhan",
                                    subtitle: _booking.complaint,
                                  ),
                                  const SizedBox(height: 16),

                                  // Review Section (jika sudah direview)
                                  if (_isReviewed) ...[
                                    const Divider(),
                                    const SizedBox(height: 16),
                                    Text(
                                      "Ulasan Anda",
                                      style: GoogleFonts.instrumentSans(
                                        textStyle: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Rating Stars
                                    Row(
                                      children: List.generate(5, (index) {
                                        return Icon(
                                          index < (_booking.rating ?? 0)
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: index < (_booking.rating ?? 0)
                                              ? Colors.orange
                                              : Colors.grey,
                                          size: 20,
                                        );
                                      }),
                                    ),
                                    if (_booking.review != null &&
                                        _booking.review!.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          _booking.review!,
                                          style: GoogleFonts.instrumentSans(
                                            textStyle: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                  ],

                                  // Status Booking
                                  Text(
                                    "Status Booking",
                                    style: GoogleFonts.instrumentSans(
                                      textStyle: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFF84BA1F),
                                      ),
                                    ),
                                    child: Text(
                                      "Selesai",
                                      style: GoogleFonts.instrumentSans(
                                        textStyle: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF84BA1F),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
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
                ),
              ),

              // 🔹 TOMBOL BERI RATING (hanya muncul jika belum direview)
              if (!_isReviewed)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 16.0,
                  ),
                  child: SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: InkWell(
                      onTap: _navigateToReview,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [blueDark, blueLight],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "Beri Rating",
                            style: GoogleFonts.instrumentSans(
                              textStyle: const TextStyle(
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
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.instrumentSans(
            textStyle: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(icon, color: Colors.black),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                subtitle,
                style: GoogleFonts.instrumentSans(
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoctorRow({required String title, required String doctorName}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.instrumentSans(
            textStyle: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: blueLight.withValues(alpha: 0.3),
              child: const Icon(Icons.person, color: blueDark, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                doctorName,
                style: GoogleFonts.instrumentSans(
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
