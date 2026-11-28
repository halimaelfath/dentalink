import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dentalink/core/providers/user_provider.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'package:dentalink/core/constants/api_constants.dart';

// Import halaman terkait
import 'identity_screen.dart';
import 'doctor_booking_history.dart';
import 'doctor_schedule.dart';

// Class Pattern Painter (Sama persis dengan Patient)
class DotPatternPainter extends CustomPainter {
  final Color dotColor;
  DotPatternPainter({required this.dotColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    const double dotRadius = 2.5;
    const double spacing = 20;
    for (double x = 0; x <= size.width; x += spacing) {
      for (double y = 0; y <= size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ProfilDokterScreen extends StatefulWidget {
  const ProfilDokterScreen({super.key});

  @override
  State<ProfilDokterScreen> createState() => _ProfilDokterScreenState();
}

class _ProfilDokterScreenState extends State<ProfilDokterScreen> {
  @override
  void initState() {
    super.initState();
    // Panggil fetchDoctorProfile saat screen dimuat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchDoctorProfile();
    });
  }

  // Helper URL Image
  String? _getProfileImageUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '${ApiConstants.baseUrl}/$url'; // Sesuaikan handling slash jika perlu
  }

  // --- DIALOG LOGOUT ---
  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          content: const Text(
            'Apakah anda Yakin ingin Logout\ndari Aplikasi ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2158A1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Colors.black12),
                      ),
                    ),
                    child: const Text('Tidak'),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2158A1),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Ya, Logout'),
                    onPressed: () async {
                      // Tutup Dialog dulu supaya tidak menumpuk
                      Navigator.of(dialogContext).pop();
                      // Tampilkan Loading Indicator sementara (Opsional tapi UX bagus)
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) =>
                            const Center(child: CircularProgressIndicator()),
                      );

                      try {
                        // STEP KRUSIAL: Bersihkan State Provider DULU
                        final userProvider = Provider.of<UserProvider>(
                          context,
                          listen: false,
                        );
                        userProvider.clearUser();

                        // Bersihkan Service Auth & Storage
                        await AuthService().logout();

                        // Navigasi ke Login & HAPUS semua route history
                        if (!context.mounted) return;
                        // Tutup loading indicator
                        Navigator.of(context).pop();

                        // Pindah ke Login
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/login',
                          (Route<dynamic> route) => false,
                        );
                      } catch (e) {
                        debugPrint("Gagal logout: $e");
                        // Tetap paksa pindah ke login jika error
                        if (context.mounted) {
                          Navigator.of(
                            context,
                          ).pushNamedAndRemoveUntil('/login', (_) => false);
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // --- WIDGET: KARTU PROFIL ---
  Widget _buildProfileCard(BuildContext context, dynamic doctor) {
    final user = doctor?.user;
    final String fullName = user?.fullName ?? 'Memuat...';
    final String email = user?.email ?? '-';
    final String? photoUrl = _getProfileImageUrl(user?.profileImage);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: photoUrl != null
                      ? Image.network(
                          photoUrl,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.person,
                                size: 80,
                                color: Colors.grey,
                              ),
                        )
                      : const Icon(Icons.person, size: 80, color: Colors.grey),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: const TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      if (doctor?.specialization != null)
                        Text(
                          doctor!.specialization!,
                          style: const TextStyle(
                            fontFamily: 'Instrument Sans',
                            fontSize: 14,
                            color: Color(0xFF2158A1),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DoctorIdentityScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline, color: Colors.black),
                label: const Text(
                  "Lihat Data Diri",
                  style: TextStyle(color: Colors.black),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Colors.black12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET: MENU AKTIVITAS ---
  Widget _buildActivityMenu(BuildContext context) {
    const titleStyle = TextStyle(
      fontFamily: "Instrument Sans",
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Aktivitas Praktik",
            style: TextStyle(
              fontFamily: "Instrument Sans",
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.calendar_month_outlined,
                    color: Colors.black,
                  ),
                  title: const Text("Jadwal Praktik", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DoctorSchedulePage(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.history, color: Colors.black),
                  title: const Text("Riwayat Pasien", style: titleStyle),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DoctorBookingHistoryPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, provider, child) {
        // Tampilkan loading hanya jika data benar-benar kosong
        if (provider.isLoading && provider.doctor == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: Colors.grey[100],
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              // HEADER STACK (Sama seperti Patient)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 240,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                      ),
                    ),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: DotPatternPainter(dotColor: Colors.white),
                    ),
                  ),
                  Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    child: _buildProfileCard(context, provider.doctor),
                  ),
                ],
              ),
              const SizedBox(height: 80), // Spacer untuk kompensasi stack

              _buildActivityMenu(context),
              const SizedBox(height: 25),

              // MENU AKUN
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Akun",
                      style: TextStyle(
                        fontFamily: "Instrument Sans",
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.lock_outline,
                              color: Colors.black,
                            ),
                            title: const Text(
                              "Ubah Password",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () =>
                                Navigator.pushNamed(context, '/reset-password'),
                          ),
                          InkWell(
                            onTap: () => _showLogoutDialog(context),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(15),
                              bottomRight: Radius.circular(15),
                            ),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFFF44336),
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(15),
                                  bottomRight: Radius.circular(15),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 13,
                              ),
                              child: Row(
                                children: const [
                                  Icon(
                                    Icons.logout_rounded,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Logout",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }
}
