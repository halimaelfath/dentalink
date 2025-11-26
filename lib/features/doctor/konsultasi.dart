import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/widgets/custom_bottom_navigation_bar.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/models/user.dart';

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

  List<User> _allPatients = [];
  List<User> _filteredPatients = [];
  String _searchQuery = "";
  bool _isLoading = true;
  Timer? _refreshTimer; // Timer for auto-refresh

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _opacityAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _loadPatients();

    // Start auto-refresh timer every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      _loadPatients();
    });

    // Listen for new messages via WebSocket
    ChatService.addMessageListener(_handleNewMessage);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hideTimer?.cancel();
    _refreshTimer?.cancel(); // Cancel the auto-refresh timer
    ChatService.removeMessageListener(_handleNewMessage); // Remove message listener
    super.dispose();
  }

  // Handle new incoming messages via WebSocket
  void _handleNewMessage(Map<String, dynamic> messageData) {
    // Refresh the patient list when a new message arrives
    // This will help show new patients who start chatting
    if (mounted) {
      // Use a small delay to ensure the message is properly processed in the DB first
      Future.delayed(const Duration(milliseconds: 500), () {
        _loadPatients();
      });
    }
  }

  Future<void> _loadPatients() async {
    try {
      List<User> patients = [];

      // Try multiple approaches to get patients
      // 1. First try to get contacts (users who have messaged this doctor)
      patients = await ChatService.getContacts();

      // 2. If contacts are empty, try getting all patients
      if (patients.isEmpty) {
        patients = await ChatService.getAllPatients();
      }

      // 3. If still empty, try alternative method
      if (patients.isEmpty) {
        patients = await ChatService.getAllContactsByMessages();
      }

      setState(() {
        _allPatients = patients;
        _filteredPatients = patients;
        _isLoading = false;
      });
    } catch (e) {
      print('Gagal memuat daftar pasien: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleStatus(bool value) async {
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

    // Update status ke database
    try {
      await ChatService.updateUserOnlineStatus(value);
    } catch (e) {
      print('Gagal mengupdate status online ke database: $e');
      // Jika gagal, kembalikan status ke sebelumnya
      if (mounted) {
        setState(() {
          isConsultationOnline = !value; // Kembalikan status
        });
      }
    }
  }

  void _filterPatients(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredPatients = _allPatients;
      } else {
        _filteredPatients = _allPatients
            .where((patient) => patient.name!
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                        _isLoading = true;
                      });
                      await _loadPatients();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 30, left: 20, right: 20, bottom: 20),
                      itemCount: _filteredPatients.length,
                      itemBuilder: (context, index) {
                        final patient = _filteredPatients[index];
                        return _buildPatientCard(patient);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard(User patient) {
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
                doctorId: patient.id, // Use patient ID as doctorId (for the doctor, this refers to the patient they're chatting with)
                doctorName: patient.name,
              ),
            ),
          );
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: patient.avatar != null
                  ? Image.network(
                      patient.avatar!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, st) => Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[300],
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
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
                        patient.name ?? 'Pasien',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      Text('Baru Saja', style: GoogleFonts.instrumentSans(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Pesan terakhir dari pasien...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.instrumentSans(fontSize: 14, color: Colors.black87),
                        ),
                      ),
                      if (0 > 0) // Replace with actual unread count when available
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CD964),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          child: Center(
                            child: Text(
                              '0', // Replace with actual unread count
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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