import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dentalink/features/patient/notifications/presentation/controllers/notification_controller.dart'; 
// Pastikan import di atas sesuai struktur folder Anda
import 'notification_detail_screen.dart'; // Aktifkan jika ada
// import 'canceled_detail_booking_screen.dart'; // Aktifkan jika ada

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // Inisialisasi Controller
  final NotificationController _controller = NotificationController();

  @override
  void initState() {
    super.initState();
    // Load data saat layar dibuka
    _controller.loadNotifications();
    // Dengar perubahan data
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
          // Background Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 180,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                image: DecorationImage(
                  // Pastikan gambar ini ada di assets Anda
                  image: AssetImage('assets/images/frame.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          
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
            // 1. Bagian Tombol Kembali
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Row(
                children: const [
                  Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                  SizedBox(width: 4),
                  Text(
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
            
            // 2. Bagian Judul dan Tombol Action (Refresh & Filter)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // A. Kolom Teks Judul & Counter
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
                        ),
                        children: [
                          const TextSpan(text: 'Anda memiliki '),
                          TextSpan(
                            text: '${_controller.unreadCount} ', // Mengambil dari Controller
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(
                            text: 'notifikasi ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: 'baru'),
                        ],
                      ),
                    ),
                  ],
                ),

                // B. Row untuk Tombol Action (Refresh & Filter)
                Row(
                  children: [
                    // --- TOMBOL REFRESH BARU ---
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          // Panggil fungsi load ulang dari controller
                          _controller.loadNotifications(); 
                        },
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2), // Sedikit transparan agar estetik
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                          ),
                          child: const Icon(
                            Icons.refresh, 
                            color: Colors.white, 
                            size: 24
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 12), // Jarak antar tombol

                    // --- TOMBOL FILTER (LAMA) ---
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
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(BuildContext context) {
    // 1. Loading State
    if (_controller.isLoading) {
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }

    // 2. Error State
    if (_controller.error != null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_controller.error!, style: const TextStyle(color: Colors.red)),
              ElevatedButton(
                onPressed: () => _controller.loadNotifications(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Empty State
    if (_controller.notifications.isEmpty) {
      return const Expanded(child: Center(child: Text('Tidak ada notifikasi')));
    }

    // 4. List Data
    return Expanded(
      child: Container(
        color: Colors.white,
        child: RefreshIndicator(
          onRefresh: () => _controller.loadNotifications(),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _controller.notifications.length,
            separatorBuilder: (context, index) => const Divider(
              indent: 24, endIndent: 24, thickness: 0.5,
            ),
            itemBuilder: (context, index) {
              final notification = _controller.notifications[index];

              // --- PARSING DATA SESUAI BACKEND ---
              // Backend menggunakan 'notification_id' sebagai primary key
              final id = notification['notification_id']; 
              final title = notification['title'] ?? 'Info';
              final message = notification['message'] ?? '-';
              
              // Backend menggunakan 'is_read' (0 atau 1)
              final isReadInt = notification['is_read'];
              final bool isRead = (isReadInt == 1 || isReadInt == true);
              
              final createdAt = notification['created_at'];

              // Format Waktu
              String timeStr;
              try {
                final date = DateTime.parse(createdAt);
                final diff = DateTime.now().difference(date);
                if (diff.inMinutes < 60) {
                  timeStr = '${diff.inMinutes} Menit lalu';
                } else if (diff.inHours < 24) {
                  timeStr = '${diff.inHours} Jam lalu';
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
                hasRedDot: !isRead, // Jika belum baca, tampilkan titik merah
                notificationId: id,
                fullNotificationData: notification,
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
    // Parameter baru untuk data lengkap
    Map<String, dynamic>? fullNotificationData, 
  }) {
    return Material( // Bungkus dengan Material agar efek ripple (klik) terlihat
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // 1. Tandai sudah dibaca (Logic Controller)
          if (notificationId != null && hasRedDot) {
            _controller.markAsRead(notificationId);
          }
          
          // 2. Navigasi ke Halaman Detail
          if (fullNotificationData != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NotificationDetail(
                  notification: fullNotificationData, // Kirim data ke sini
                ),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          color: hasRedDot ? Colors.blue.withOpacity(0.05) : Colors.transparent,
          child: Row(
            children: [
              // Icon Notifikasi (Tetap sama)
              Container(
                 width: 50, height: 50,
                 decoration: BoxDecoration(
                   color: Colors.blue.shade50,
                   borderRadius: BorderRadius.circular(12),
                 ),
                 child: const Icon(Icons.notifications_outlined, color: Color(0xFF2158A1)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title, 
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasRedDot)
                          const CircleAvatar(radius: 4, backgroundColor: Colors.red),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'InstrumentSans',
                        fontWeight: hasRedDot ? FontWeight.bold : FontWeight.normal,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time, 
                      style: const TextStyle(color: Colors.grey, fontSize: 12)
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}