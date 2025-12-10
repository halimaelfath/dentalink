import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'notification_detail_screen.dart';
import 'package:dentalink/features/patient/booking/presentation/pages/canceled_detail_booking_screen.dart';
import 'package:dentalink/features/patient/booking/presentation/pages/booking_schedule.dart';
import 'package:dentalink/controllers/notification_controller.dart';

final Booking sampleBooking = Booking(
  imageUrl: 'assets/Rectangle 898.png',
  clinicName: 'Yharnam Clinic',
  address: 'Jl. Disana, belok kiri, belok kanan, lokasi di Kanan Jalan',
  date: '10 Oktober 2025',
  time: '11:00 - 13:00',
  status: BookingStatus.dibatalkan,
);

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationController _controller = NotificationController();

  // Warna utama
  static const Color _primaryBlue = Color(0xFF2158A1);
  static const Color _accentBlue = Color(0xFF4DAFFF);
  static const Color _backgroundColor = Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _controller.loadNotifications();
    _controller.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🟦 Background gradasi biru dengan titik-titik dan lengkungan bawah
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
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'InstrumentSans',
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          const TextSpan(text: 'Anda memiliki '),
                          TextSpan(
                            text: '${_controller.unreadCount} ',
                            style: const TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text: 'notifikasi ',
                            style: TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text: 'baru',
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
    if (_controller.isLoading) {
      return const Expanded(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_controller.error != null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _controller.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _controller.loadNotifications(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller.notifications.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text('Tidak ada notifikasi'),
        ),
      );
    }

    return Expanded(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: RefreshIndicator(
          onRefresh: () => _controller.loadNotifications(),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🟦 Background gradasi biru dengan titik-titik dan lengkungan bawah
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
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'InstrumentSans',
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          const TextSpan(text: 'Anda memiliki '),
                          TextSpan(
                            text: '${_controller.unreadCount} ',
                            style: const TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text: 'notifikasi ',
                            style: TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text: 'baru',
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
    if (_controller.isLoading) {
      return const Expanded(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_controller.error != null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _controller.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _controller.loadNotifications(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller.notifications.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text('Tidak ada notifikasi'),
        ),
      );
    }

    return Expanded(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: RefreshIndicator(
          onRefresh: () => _controller.loadNotifications(),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _controller.notifications.length,
            separatorBuilder: (context, index) => Center(
              child: Container(
                width: 300,
                child: const Divider(
                  height: 1,
                  thickness: 0.3,
                  color: Colors.grey,
                ),
              ),
            ),
            itemBuilder: (context, index) {
              final notification = _controller.notifications[index];
              // Adjust keys based on your actual API response
              final title = notification['title'] ?? notification['type'] ?? 'Notifikasi';
              final message = notification['message'] ?? notification['data']?['message'] ?? 'Tidak ada pesan';
              final createdAt = notification['created_at'] ?? DateTime.now().toIso8601String();
              final isRead = notification['read_at'] != null;
              
              String timeStr = '';
              try {
                final date = DateTime.parse(createdAt);
                final now = DateTime.now();
                final diff = now.difference(date);
                if (diff.inMinutes < 60) {
                  timeStr = '${diff.inMinutes} Menit yang lalu';
                } else if (diff.inHours < 24) {
                  timeStr = '${diff.inHours} Jam yang lalu';
                } else {
                  timeStr = DateFormat('dd MMM yyyy').format(date);
                }
              } catch (e) {
                timeStr = 'Baru saja';
              }

              return _buildNotificationItem(
                context: context,
                title: title,
                subtitle: message,
                time: timeStr,
                hasRedDot: !isRead,
                notificationId: notification['id'],
                shouldNavigate: true,
              );
            },
          ),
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
    int? notificationId,
    String iconPath = 'assets/images/Btn-back.png',
    Booking? booking,
    bool shouldNavigate = true, // Parameter baru untuk kontrol navigasi
  }) {
    return GestureDetector(
      onTap: () {
        if (notificationId != null && hasRedDot) {
          _controller.markAsRead(notificationId);
        }

        // Hanya navigasi jika shouldNavigate = true
        if (shouldNavigate) {
          if (booking != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CanceledDetailBookingScreen(
                  booking: booking,
                ),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationDetail(),
              ),
            );
          }
        }
        // Jika shouldNavigate = false, tidak melakukan apa-apa (tetap di halaman ini)
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        color: hasRedDot ? Colors.blue.withOpacity(0.05) : Colors.transparent,
        child: Row(
          children: [
            Image.asset(
              iconPath,
              height: 60,
              width: 60,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.notifications, size: 40, color: Colors.blue),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      if (hasRedDot)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 14,
                      fontWeight: hasRedDot ? FontWeight.bold : FontWeight.w600,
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