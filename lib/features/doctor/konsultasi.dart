import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/widgets/custom_bottom_navigation_bar.dart';

// --- IMPORT FILE CHAT ---
import 'chat.dart'; 

// Sesuaikan import halaman lain
import 'home_screen.dart';
import 'notification.dart';
import 'profil_dokter.dart';
import 'dokter_artikel.dart';

class Konsultasi extends StatefulWidget {
  const Konsultasi({super.key});

  @override
  State<Konsultasi> createState() => _KonsultasiState();
}

class _KonsultasiState extends State<Konsultasi> with SingleTickerProviderStateMixin {
  bool isConsultationOnline = true;

  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  Timer? _hideTimer;
  bool _showNotification = false;

  final List<Map<String, dynamic>> _dummyPatients = [
    {
      'id': '1', 'name': 'Jonathan Joel', 'message': 'Dok, gawat!! gigi saya copot', 'avatar': 'assets/images/ava_jonathan.jpg', 'time': 'Baru Saja', 'unreadCount': 1,
    },
    {
      'id': '2', 'name': 'Wowok Sumowok', 'message': 'Selamat Pagi Dok, saya sakit, saya perlu...', 'avatar': 'assets/images/ava_wowok.jpg', 'time': '21/10/2025', 'unreadCount': 21,
    },
    {
      'id': '3', 'name': 'Ohim', 'message': 'Dok, saya ditikung', 'avatar': 'assets/images/ava_ohim.jpg', 'time': '21/10/2025', 'unreadCount': 0,
    },
    {
      'id': '4', 'name': 'ESP32', 'message': 'Board at COM3 not Available', 'avatar': 'assets/images/ava_esp32.jpg', 'time': '21/10/2025', 'unreadCount': 0,
    },
  ];

  List<Map<String, dynamic>> _filteredPatients = [];
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _filteredPatients = _dummyPatients;
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _opacityAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _toggleStatus(bool value) {
    setState(() {
      isConsultationOnline = value;
      _showNotification = true;
    });
    _hideTimer?.cancel();
    _animationController.forward();
    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        _animationController.reverse().then((_) => setState(() => _showNotification = false));
      }
    });
  }

  void _filterPatients(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredPatients = _dummyPatients;
      } else {
        _filteredPatients = _dummyPatients.where((patient) => patient['name'].toLowerCase().contains(query.toLowerCase())).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: Column(
        children: [
          // --- HEADER AREA ---
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // 1. Background & Konten Header
              Container(
                width: double.infinity,
                height: 200,
                margin: const EdgeInsets.only(bottom: 25),
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/Gradient_Dot.png'),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
                    child: Column(
                      // --- UPDATE 1: ALIGN START (Rata Kiri) ---
                      crossAxisAlignment: CrossAxisAlignment.start, 
                      children: [
                        
                        // --- NOTIFIKASI STATUS (Tetap di Tengah biar rapi) ---
                        Center(
                          child: SizedBox(
                            height: 36,
                            child: _showNotification
                                ? FadeTransition(
                                    opacity: _opacityAnimation,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
                                      ),
                                      child: RichText(
                                        text: TextSpan(children: [
                                          TextSpan(text: 'Status Konsultasi ', style: GoogleFonts.instrumentSans(color: const Color(0xFF2158A1), fontWeight: FontWeight.bold, fontSize: 12)),
                                          TextSpan(text: isConsultationOnline ? 'ONLINE' : 'OFFLINE', style: GoogleFonts.instrumentSans(color: isConsultationOnline ? const Color(0xFF4DAFFF) : Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                                        ]),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                        
                        const SizedBox(height: 20),

                        // --- JUDUL & TOGGLE ---
                        // --- UPDATE 2: Rata Kiri (Start) ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start, 
                          children: [
                            Text(
                              'Konsultasi',
                              style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            
                            // Toggle Switch
                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: isConsultationOnline,
                                onChanged: _toggleStatus,
                                activeColor: const Color(0xFF4DAFFF),
                                activeTrackColor: Colors.white,
                                inactiveThumbColor: Colors.red,
                                inactiveTrackColor: Colors.white.withOpacity(0.9),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. Search Bar (Posisi tetap)
              Positioned(
                bottom: 45,
                left: 20,
                right: 20,
                child: Container(
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: TextField(
                    onChanged: _filterPatients,
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: GoogleFonts.instrumentSans(color: Colors.grey, fontSize: 15),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 24),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // --- LIST PASIEN ---
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 30, left: 20, right: 20, bottom: 20),
              itemCount: _filteredPatients.length,
              itemBuilder: (context, index) {
                final patient = _filteredPatients[index];
                return _buildPatientCard(patient);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
            if (index == 2) return;
             switch (index) {
              case 0: Navigator.pushReplacement(context, PageRouteBuilder(pageBuilder: (_,__,___) => const DoctorHomeScreen(), transitionDuration: Duration.zero, reverseTransitionDuration: Duration.zero)); break;
              case 1: Navigator.pushReplacement(context, PageRouteBuilder(pageBuilder: (_,__,___) => const ArticleListScreen(), transitionDuration: Duration.zero, reverseTransitionDuration: Duration.zero)); break;
              case 3: Navigator.pushReplacement(context, PageRouteBuilder(pageBuilder: (_,__,___) => const NotificationScreen(), transitionDuration: Duration.zero, reverseTransitionDuration: Duration.zero)); break;
              case 4: Navigator.pushReplacement(context, PageRouteBuilder(pageBuilder: (_,__,___) => const ProfilDokterScreen(), transitionDuration: Duration.zero, reverseTransitionDuration: Duration.zero)); break;
            }
        },
        items: [
          CustomBottomNavigationBarItem(icon: Icons.home_filled, label: 'Home'),
          CustomBottomNavigationBarItem(icon: Icons.article, label: 'Artikel'),
          CustomBottomNavigationBarItem(icon: Icons.local_hospital, label: 'Konsultasi', customIcon: Image.asset('assets/navbar/tooth.png', width: 20, height: 20)),
          CustomBottomNavigationBarItem(icon: Icons.notifications_none, label: 'Notifikasi'),
          CustomBottomNavigationBarItem(icon: Icons.account_circle, label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                partnerName: patient['name'],
                partnerRole: "Pasien Golden Hour",
                partnerAvatar: patient['avatar'],
                isOnline: true,
              ),
            ),
          );
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(patient['avatar'], width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (ctx, err, st) => Container(width: 60, height: 60, color: Colors.grey[300], child: const Icon(Icons.person, color: Colors.grey))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(patient['name'], style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                      Text(patient['time'], style: GoogleFonts.instrumentSans(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(patient['message'], maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.instrumentSans(fontSize: 14, color: Colors.black87))),
                      if (patient['unreadCount'] > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Color(0xFF4CD964), shape: BoxShape.circle),
                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          child: Center(child: Text(patient['unreadCount'].toString(), style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                        ),
                    ],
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