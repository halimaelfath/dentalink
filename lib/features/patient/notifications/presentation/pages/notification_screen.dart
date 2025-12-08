import 'package:flutter/material.dart';
import 'notification_detail_screen.dart';
import 'package:dentalink/features/patient/booking/presentation/pages/canceled_detail_booking_screen.dart';
import 'package:dentalink/features/patient/booking/presentation/pages/booking_schedule.dart';
import 'package:dentalink/features/patient/booking/booking_schedule_model/booking_schedule_model.dart';

final Booking sampleBooking = Booking(
  id: 1,
  imageUrl: 'assets/Rectangle 898.png',
  clinicName: 'Yharnam Clinic',
  clinicAddress: 'Jl. Disana, belok kiri, belok kanan, lokasi di Kanan Jalan',
  date: '10 Oktober 2025',
  time: '11:00 - 13:00',
  status: BookingStatus.dibatalkan,
  doctorName: 'Dr. Sample',
  treatmentPlan: 'Konsultasi',
  complaint: 'Sakit gigi',
);

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  // Warna utama
  static const Color _primaryBlue = Color(0xFF2158A1);
  static const Color _accentBlue = Color(0xFF4DAFFF);
  static const Color _backgroundColor = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🟦 Background gradasi biru dengan gambar dan lengkungan bawah (sama dengan edukasi)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
                image: const DecorationImage(
                  image: AssetImage('assets/images/frame.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Konten utama
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 55),
                _buildNotificationList(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tombol Kembali
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Kembali',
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
            const SizedBox(height: 16),
            // Header Notifikasi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'InstrumentSans',
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          TextSpan(text: 'Anda memiliki '),
                          TextSpan(
                            text: '2 ',
                            style: TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: 'notifikasi ',
                            style: TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: 'hari ini',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.filter_list,
                    color: Color(0xFF1258E3),
                    size: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: const BoxDecoration(color: Colors.white),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _buildNotificationItem(
              context: context,
              title: 'Berhasil',
              subtitle: 'Booking telah berhasil',
              time: '30 Menit yang lalu',
              hasRedDot: true,
            ),
            Center(
              child: Container(
                width: 300,
                child: const Divider(
                  height: 1,
                  thickness: 0.3,
                  color: Colors.grey,
                ),
              ),
            ),
            _buildNotificationItem(
              context: context,
              title: 'Detail Booking',
              subtitle:
                  'Pemesanan Anda telah dikonfirmasi. Ketuk untuk melihat detail pemesanan',
              time: '15 Menit yang lalu',
              hasRedDot: true,
              iconPath: 'assets/images/Btn-detail_booking.png',
              booking: sampleBooking,
              shouldNavigate: false, // Tidak navigasi kemana-mana
            ),
            Center(
              child: Container(
                width: 300,
                child: const Divider(
                  height: 1,
                  thickness: 0.3,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String time,
    required bool hasRedDot,
    String iconPath = 'assets/images/Btn-back.png',
    Booking? booking,
    bool shouldNavigate = true, // Parameter baru untuk kontrol navigasi
  }) {
    return GestureDetector(
      onTap: () {
        // Hanya navigasi jika shouldNavigate = true
        if (shouldNavigate) {
          if (booking != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CanceledDetailBookingScreen(booking: booking),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationDetail()),
            );
          }
        }
        // Jika shouldNavigate = false, tidak melakukan apa-apa (tetap di halaman ini)
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Image.asset(iconPath, height: 60, width: 60, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: const TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🎨 Pola titik seperti pada gambar biru kiri
class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    const double dotRadius = 2.0;
    const double spacing = 28.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
