import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/widgets/custom_bottom_navigation_bar.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// --- IMPORT FILE CHAT ---
import 'chat.dart';
import 'history_consultation.dart'; // Import halaman riwayat konsultasi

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
  List<User> _activeSessionPatients = [];  // List pasien dengan session aktif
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

    // Tambahkan listener untuk notifikasi konsultasi baru
    ChatService.addStatusUpdateListener(_handleStatusUpdate);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hideTimer?.cancel();
    _refreshTimer?.cancel(); // Cancel the auto-refresh timer
    ChatService.removeMessageListener(_handleNewMessage); // Remove message listener
    ChatService.removeStatusUpdateListener(_handleStatusUpdate); // Remove status update listener
    super.dispose();
  }

  // Handle new incoming messages via WebSocket
  void _handleNewMessage(Map<String, dynamic> messageData) async {
    print('MENERIMA PESAN BARU: $messageData');

    // Ambil informasi dari pesan
    final senderId = messageData['sender_id'];
    final receiverId = messageData['receiver_id'];
    final messageContent = messageData['message'];
    final timestamp = messageData['timestamp'];

    print('Pesan dari sender ID: $senderId ke receiver ID: $receiverId');

    // Cek apakah pesan ini dari pasien yang belum terdaftar dalam konsultasi aktif
    bool patientExistsInActiveList = _activeSessionPatients.any((patient) => patient.id == senderId);

    if (!patientExistsInActiveList) {
      print('Pasien dengan ID $senderId belum ada di daftar konsultasi aktif. Tidak menambahkan pasien baru untuk menjaga prinsip sesi konsultasi.');

      // Jangan otomatis menambahkan pasien ke daftar aktif - ini melanggar prinsip konsultasi sesi
      // Karena kita ingin sistem sesi konsultasi yang ketat, pasien hanya muncul jika ada konsultasi aktif
      // Tapi kita tetap refresh daftar untuk memastikan data selalu terbaru
    }

    // Refresh daftar pasien untuk memastikan pesan dari pasien baru terlihat
    if (mounted) {
      // Refresh langsung (paling cepat)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Future.delayed(const Duration(milliseconds: 100), () {
            print('Force refresh daftar pasien setelah menerima pesan baru (100ms delay)');
            _loadPatients();
          });
        }
      });

      // Refresh sedikit lebih lambat untuk memberikan waktu DB commit
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          print('Force refresh daftar pasien setelah menerima pesan baru (500ms delay)');
          _loadPatients();
        }
      });

      // Refresh lebih lama sebagai backup
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          print('Force refresh daftar pasien setelah menerima pesan baru (1500ms delay)');
          _loadPatients();
        }
      });
    }
  }

  // Helper function to get auth token
  Future<String> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  // Handle status update notifications (including new consultations)
  void _handleStatusUpdate(Map<String, dynamic> statusData) {
    print('Menerima status update: $statusData');

    // Cek apakah ini adalah notifikasi konsultasi baru atau update konsultasi
    String? action = statusData['action'];
    if (action != null && action == 'consultation_ended') {
      // Ini adalah notifikasi bahwa konsultasi telah diakhiri
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Future.delayed(const Duration(milliseconds: 100), () {
              print('Force refresh daftar pasien karena konsultasi diakhiri');
              _loadPatients();
            });
          }
        });
      }
    } else {
      // Ini bisa berupa update status konsultasi lainnya
      // Refresh daftar pasien untuk memastikan data terbaru
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Future.delayed(const Duration(milliseconds: 100), () {
              print('Force refresh daftar pasien karena notifikasi status');
              _loadPatients();
            });
          }
        });
      }
    }
  }

  Future<void> _loadPatients() async {
    try {
      print('MENJALANKAN _loadPatients() - MENGAMBIL KONSULTASI AKTIF');

      // Ambil daftar konsultasi aktif dari backend
      List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();

      print('Jumlah konsultasi aktif ditemukan: ${activeConsultations.length}');

      // Konversi ke format User untuk keperluan UI
      List<User> activePatients = [];
      for (var consultation in activeConsultations) {
        print('Memproses konsultasi: ${consultation.consultationId}, Status: ${consultation.status}');

        if (consultation.patient?.user != null) {
          print('Pasien ditemukan: ID=${consultation.patient!.user!.id}, Nama=${consultation.patient!.user!.name}');

          // Ensure all required fields are properly set
          User user = User(
            id: consultation.patient!.user!.id,
            name: consultation.patient!.user!.name?.isNotEmpty == true
                ? consultation.patient!.user!.name
                : 'Pasien',
            email: consultation.patient!.user!.email,
            avatar: consultation.patient!.user!.avatar,
            role: consultation.patient!.user!.role,
            isOnline: consultation.patient!.user!.isOnline, // Online status bisa diambil dari API terpisah
          );

          // Only add user if we have both ID and a valid name
          if (user.id != null && user.name != null && user.name!.isNotEmpty) {
            print('Menambahkan pasien ke daftar: ${user.name}');
            activePatients.add(user);
          } else {
            print('Pengguna dilewati karena informasi tidak lengkap - ID: ${user.id}, Nama: ${user.name}');
          }
        } else {
          print('Konsultasi tidak memiliki pasien valid: ${consultation.consultationId}');
        }
      }

      print('TOTAL PASIEN AKTIF YANG AKAN DISIMPAN: ${activePatients.length}');
      for (var patient in activePatients) {
        print('- Pasien: ${patient.name} (ID: ${patient.id})');
      }

      // JANGAN tambahkan pasien berdasarkan pesan terakhir - ini melanggar prinsip konsultasi sesi
      // Kita hanya menampilkan pasien dengan konsultasi aktif, bukan semua pasien yang pernah mengirim pesan
      // Bagian ini dihapus karena akan membuat sesi konsultasi tidak efektif

      print('TOTAL PASIEN AKTIF SETELAH VALIDASI TAMBAHAN: ${activePatients.length}');
      for (var patient in activePatients) {
        print('- Pasien: ${patient.name} (ID: ${patient.id})');
      }

      if (mounted) {
        setState(() {
          _activeSessionPatients = activePatients;
          _allPatients = activePatients;
          _filteredPatients = activePatients;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Gagal memuat daftar pasien: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
        _filteredPatients = _activeSessionPatients;
      } else {
        _filteredPatients = _activeSessionPatients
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
          CustomBottomNavigationBarItem(icon: Icons.local_hospital, label: 'Konsultasi', customIcon: Image.asset('assets/navbar/tooth.png', width: 20, height: 20), showRedDot: true),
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

              // 2. Search Bar dan Riwayat Button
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
                  child: Row(
                    children: [
                      Expanded(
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
                      // Tambahkan tombol untuk melihat riwayat konsultasi
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryConsultationScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(
                            Icons.history,
                            color: Color(0xFF4DAFFF),
                          ),
                        ),
                      ),
                    ],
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
    // Enhanced check for completeness of patient information before allowing navigation
    bool isPatientInfoComplete = patient.id != null && patient.name != null && patient.name!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        onTap: () async {
          if (isPatientInfoComplete) {
            try {
              // Ambil konsultasi aktif untuk mendapatkan birth_date pasien
              List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();

              // Cari konsultasi aktif yang terkait dengan pasien ini
              ConsultationModel.Patient? patientInfo;
              String? patientBirthDate;

              for (var consultation in activeConsultations) {
                if (consultation.patient?.user?.id == patient.id) {
                  patientInfo = consultation.patient;
                  patientBirthDate = consultation.patient?.birthDate;
                  print('DITEMUKAN birth_date untuk pasien ${patient.name}: $patientBirthDate');
                  break;
                }
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    doctorId: patient.id, // Use patient ID as doctorId (for the doctor, this refers to the patient they're chatting with)
                    doctorName: patient.name,
                    partnerName: patient.name, // Pass the patient's name as partnerName
                    partnerRole: patient.role, // Pass the patient's role
                    partnerAvatar: patient.avatar, // Pass the patient's avatar
                    isOnline: patient.isOnline,
                    patientBirthDate: patientInfo?.birthDate, // Pass the patient's birth date if available

                  // Pass the patient's online status
                  ),
                ),
              );
            } catch (e) {
              print('Error getting patient details: $e');

              // Jika gagal mengambil birth_date, tetap buka ChatScreen tanpa birth_date
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    doctorId: patient.id, // Use patient ID as doctorId (for the doctor, this refers to the patient they're chatting with)
                    doctorName: patient.name,
                    partnerName: patient.name, // Pass the patient's name as partnerName
                    partnerRole: patient.role, // Pass the patient's role
                    partnerAvatar: patient.avatar, // Pass the patient's avatar
                    isOnline: patient.isOnline,
                    patientBirthDate: null, // Pass null if birth date is not available

                  // Pass the patient's online status
                  ),
                ),
              );
            }
          } else {
            // Show toast or snackbar about incomplete patient information
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Informasi pasien tidak lengkap - Tidak dapat membuka chat karena data pasien tidak lengkap'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: patient.avatar != null && patient.avatar!.isNotEmpty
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