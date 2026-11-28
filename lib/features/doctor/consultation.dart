import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as consultation_model;

// --- IMPORT FILE CHAT ---
import 'chat.dart';
import 'history_consultation.dart';

class Konsultasi extends StatefulWidget {
  const Konsultasi({super.key});

  @override
  State<Konsultasi> createState() => _KonsultasiState();
}

class _KonsultasiState extends State<Konsultasi>
    with SingleTickerProviderStateMixin {
  bool isConsultationOnline = true;
  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  Timer? _hideTimer;
  bool _showNotification = false;

  List<User> _filteredPatients = [];
  List<User> _activeSessionPatients = []; // List pasien dengan session aktif
  bool _isLoading = true;
  Timer? _refreshTimer; // Timer for auto-refresh
  bool _isLoadingPatients = false; // Flag untuk mencegah concurrent loading

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _opacityAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _loadPatients();

    // Start auto-refresh timer every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      // Hanya refresh jika widget masih mounted dan tidak sedang loading
      if (mounted && !_isLoadingPatients) {
        _loadPatients();
      }
    });

    // Listen for new messages via WebSocket
    ChatService.addMessageListener(_handleNewMessage);

    // Tambahkan listener untuk notifikasi konsultasi baru
    ChatService.addStatusUpdateListener(_handleStatusUpdate);

    // Load initial online status
    _loadOnlineStatus();
  }

  Future<void> _loadOnlineStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_data');
      if (userJson != null) {
        final userData = json.decode(userJson);
        final userId = userData['id'] ?? userData['user_id'];

        if (userId != null) {
          // Get fresh doctor data
          final doctor = await ChatService.getDoctorById(userId);
          if (doctor != null && mounted) {
            setState(() {
              isConsultationOnline = doctor.isOnline ?? false;
            });
            debugPrint('Initialized online status: $isConsultationOnline');
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading online status: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hideTimer?.cancel();
    _refreshTimer?.cancel(); // Cancel the auto-refresh timer
    ChatService.removeMessageListener(
      _handleNewMessage,
    ); // Remove message listener
    ChatService.removeStatusUpdateListener(
      _handleStatusUpdate,
    ); // Remove status update listener
    super.dispose();
  }

  // Handle new incoming messages via WebSocket
  void _handleNewMessage(Map<String, dynamic> messageData) async {
    debugPrint('MENERIMA PESAN BARU: $messageData');

    // Ambil informasi dari pesan
    final senderId = messageData['sender_id'];
    final receiverId = messageData['receiver_id'];

    debugPrint('Pesan dari sender ID: $senderId ke receiver ID: $receiverId');

    // Cek apakah pesan ini dari pasien yang belum terdaftar dalam konsultasi aktif
    bool patientExistsInActiveList = _activeSessionPatients.any(
      (patient) => patient.id == senderId,
    );

    if (!patientExistsInActiveList) {
      debugPrint(
        'Pasien dengan ID $senderId belum ada di daftar konsultasi aktif. Tidak menambahkan pasien baru untuk menjaga prinsip sesi konsultasi.',
      );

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
            debugPrint(
              'Force refresh daftar pasien setelah menerima pesan baru (100ms delay)',
            );
            _loadPatients();
          });
        }
      });

      // Refresh sedikit lebih lambat untuk memberikan waktu DB commit
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          debugPrint(
            'Force refresh daftar pasien setelah menerima pesan baru (500ms delay)',
          );
          _loadPatients();
        }
      });

      // Refresh lebih lama sebagai backup
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          debugPrint(
            'Force refresh daftar pasien setelah menerima pesan baru (1500ms delay)',
          );
          _loadPatients();
        }
      });
    }
  }

  // Handle status update notifications (including new consultations)
  void _handleStatusUpdate(Map<String, dynamic> statusData) {
    debugPrint('Menerima status update: $statusData');

    // Cek apakah ini adalah notifikasi konsultasi baru atau update konsultasi
    String? action = statusData['action'];
    if (action != null && action == 'consultation_ended') {
      // Ini adalah notifikasi bahwa konsultasi telah diakhiri
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Future.delayed(const Duration(milliseconds: 100), () {
              debugPrint(
                'Force refresh daftar pasien karena konsultasi diakhiri',
              );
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
              debugPrint(
                'Force refresh daftar pasien karena notifikasi status',
              );
              _loadPatients();
            });
          }
        });
      }
    }
  }

  Future<void> _loadPatients() async {
    // Mencegah concurrent loading
    if (_isLoadingPatients) {
      debugPrint('⚠️ [Konsultasi] _loadPatients() sudah berjalan, skip...');
      return;
    }

    if (!mounted) {
      debugPrint('⚠️ [Konsultasi] Widget tidak mounted, skip _loadPatients()');
      return;
    }

    try {
      _isLoadingPatients = true;
      // debugPrint(
      //   '🔄 [Konsultasi] MENJALANKAN _loadPatients() - MENGAMBIL KONSULTASI AKTIF',
      // );
      // debugPrint('   ⏰ Timestamp: ${DateTime.now().toIso8601String()}');

      // Ambil daftar konsultasi aktif dari backend
      List<consultation_model.Consultation> activeConsultations =
          await ChatService.getActiveConsultations();

      // debugPrint(
      //   '✅ [Konsultasi] Jumlah konsultasi aktif ditemukan: ${activeConsultations.length}',
      // );

      // Konversi ke format User untuk keperluan UI
      List<User> activePatients = [];
      for (var consultation in activeConsultations) {
        // debugPrint(
        //   'Processing consultation ID: ${consultation.consultationId}, Status: ${consultation.status}',
        // );

        User? patientUser;

        // Skenario 1: Struktur Ideal (consultation -> patient -> user)
        if (consultation.patient?.user != null) {
          // debugPrint('   -> Data Pasien Lengkap ditemukan via patient.user');
          patientUser = consultation.patient!.user!;
        }
        // Skenario 2: User data null, tapi ada data patient
        else if (consultation.patient != null) {
          // debugPrint(
          //   '   -> ⚠️ User object null di dalam patient, mencoba recover dari data patient',
          // );
          // Coba cari data user_id
          int? userId = consultation.patient!.userId;
          if (userId != null) {
            patientUser = User(
              id: userId,
              name: 'Pasien #$userId', // Fallback name
              email: 'No Email',
              role: 'patient',
              isOnline: false,
            );
          } else {
            // debugPrint('   -> ❌ Patient object ada tapi userId null');
          }
        } else {
          // debugPrint('   -> ❌ Patient object NULL');
        }

        // Jika user berhasil diekstrak
        if (patientUser != null && patientUser.id != null) {
          // Pastikan nama tidak kosong
          String displayName =
              (patientUser.name == null || patientUser.name!.trim().isEmpty)
              ? 'Pasien #${patientUser.id}'
              : patientUser.name!;

          // Buat objek User final yang bersih dan aman
          User finalUser = User(
            id: patientUser.id,
            name: displayName,
            email: patientUser.email ?? '-',
            avatar: patientUser.avatar,
            role: patientUser.role ?? 'patient',
            isOnline: patientUser.isOnline ?? false,
          );

          // Avoid duplicates
          if (!activePatients.any((p) => p.id == finalUser.id)) {
            activePatients.add(finalUser);
            // debugPrint(
            //   '   -> ✅ Menambahkan pasien ke daftar: $displayName (ID: ${finalUser.id})',
            // );
          } else {
            // debugPrint('   -> ⚠️ Pasien sudah ada di list, skip duplikat');
          }
        } else {
          // debugPrint(
          //   '   -> ❌ Konsultasi dilewati karena data pasien tidak valid/kosong',
          // );
        }
      }

      // debugPrint(
      //   'TOTAL PASIEN AKTIF YANG AKAN DISIMPAN: ${activePatients.length}',
      // );
      // for (var patient in activePatients) {
      //   debugPrint('- Pasien: ${patient.name} (ID: ${patient.id})');
      // }

      // JANGAN tambahkan pasien berdasarkan pesan terakhir - ini melanggar prinsip konsultasi sesi
      // Kita hanya menampilkan pasien dengan konsultasi aktif, bukan semua pasien yang pernah mengirim pesan
      // Bagian ini dihapus karena akan membuat sesi konsultasi tidak efektif

      // debugPrint(
      //   'TOTAL PASIEN AKTIF SETELAH VALIDASI TAMBAHAN: ${activePatients.length}',
      // );
      // for (var patient in activePatients) {
      //   debugPrint('- Pasien: ${patient.name} (ID: ${patient.id})');
      // }

      if (mounted) {
        setState(() {
          _activeSessionPatients = activePatients;
          _filteredPatients = activePatients;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ [Konsultasi] Gagal memuat daftar pasien: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } finally {
      _isLoadingPatients = false;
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
        _animationController.reverse().then(
          (_) => setState(() => _showNotification = false),
        );
      }
    });

    // Update status ke database
    try {
      await ChatService.updateUserOnlineStatus(value);
    } catch (e) {
      debugPrint('Gagal mengupdate status online ke database: $e');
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
      if (query.isEmpty) {
        _filteredPatients = _activeSessionPatients;
      } else {
        _filteredPatients = _activeSessionPatients
            .where(
              (patient) =>
                  patient.name!.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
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
          // --- HEADER AREA ---
          Container(
            width: double.infinity,
            height: 190, // Disamakan dengan statistik
            margin: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              image: DecorationImage(
                image: AssetImage('assets/images/Gradient_Dot.png'),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  // MAIN CONTENT (Title & Search to match Statistics)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(25, 24, 25, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- JUDUL & TOGGLE ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Konsultasi',
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Toggle Switch
                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: isConsultationOnline,
                                onChanged: _toggleStatus,
                                thumbColor:
                                    WidgetStateProperty.resolveWith<Color?>(
                                      (states) =>
                                          states.contains(WidgetState.selected)
                                          ? const Color(0xFF4DAFFF)
                                          : Colors.red,
                                    ),
                                trackColor:
                                    WidgetStateProperty.resolveWith<Color?>(
                                      (states) =>
                                          states.contains(WidgetState.selected)
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.9),
                                    ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // --- SEARCH BAR ---
                        Container(
                          height: 45,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  onChanged: _filterPatients,
                                  decoration: InputDecoration(
                                    hintText: 'Search',
                                    hintStyle: GoogleFonts.instrumentSans(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      color: Colors.grey,
                                      size: 24,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                  ),
                                ),
                              ),
                              // Tambahkan tombol untuk melihat riwayat konsultasi
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const HistoryConsultationScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Icon(
                                    Icons.history,
                                    color: Color(0xFF4DAFFF),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- NOTIFIKASI STATUS (Floating Overlay) ---
                  // Tampil di bagian atas tengah tanpa menggeser layout lainnya
                  if (_showNotification)
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0),
                        child: FadeTransition(
                          opacity: _opacityAnimation,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Status Konsultasi ',
                                    style: GoogleFonts.instrumentSans(
                                      color: const Color(0xFF2158A1),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  TextSpan(
                                    text: isConsultationOnline
                                        ? 'ONLINE'
                                        : 'OFFLINE',
                                    style: GoogleFonts.instrumentSans(
                                      color: isConsultationOnline
                                          ? const Color(0xFF4DAFFF)
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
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

          // --- LIST PASIEN ---
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      if (mounted && !_isLoadingPatients) {
                        setState(() {
                          _isLoading = true;
                        });
                        await _loadPatients();
                      }
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.only(
                        top: 30,
                        left: 20,
                        right: 20,
                        bottom: 20,
                      ),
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
    bool isPatientInfoComplete =
        patient.id != null && patient.name != null && patient.name!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          if (isPatientInfoComplete) {
            try {
              // Ambil konsultasi aktif untuk mendapatkan birth_date pasien
              List<consultation_model.Consultation> activeConsultations =
                  await ChatService.getActiveConsultations();

              // Cari konsultasi aktif yang terkait dengan pasien ini
              consultation_model.Patient? patientInfo;
              String? patientBirthDate;

              for (var consultation in activeConsultations) {
                if (consultation.patient?.user?.id == patient.id) {
                  patientInfo = consultation.patient;
                  patientBirthDate = consultation.patient?.birthDate;
                  debugPrint(
                    'DITEMUKAN birth_date untuk pasien ${patient.name}: $patientBirthDate',
                  );
                  break;
                }
              }

              if (mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      doctorId: patient
                          .id, // Use patient ID as doctorId (for the doctor, this refers to the patient they're chatting with)
                      doctorName: patient.name,
                      partnerName: patient
                          .name, // Pass the patient's name as partnerName
                      partnerRole: patient.role, // Pass the patient's role
                      partnerAvatar:
                          patient.avatar, // Pass the patient's avatar
                      isOnline: patient.isOnline,
                      patientBirthDate: patientInfo
                          ?.birthDate, // Pass the patient's birth date if available
                      // Pass the patient's online status
                    ),
                  ),
                );
              }
            } catch (e) {
              debugPrint('Error getting patient details: $e');

              // Jika gagal mengambil birth_date, tetap buka ChatScreen tanpa birth_date
              if (mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      doctorId: patient
                          .id, // Use patient ID as doctorId (for the doctor, this refers to the patient they're chatting with)
                      doctorName: patient.name,
                      partnerName: patient
                          .name, // Pass the patient's name as partnerName
                      partnerRole: patient.role, // Pass the patient's role
                      partnerAvatar:
                          patient.avatar, // Pass the patient's avatar
                      isOnline: patient.isOnline,
                      patientBirthDate:
                          null, // Pass null if birth date is not available
                      // Pass the patient's online status
                    ),
                  ),
                );
              }
            }
          } else {
            // Show toast or snackbar about incomplete patient information
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Informasi pasien tidak lengkap - Tidak dapat membuka chat karena data pasien tidak lengkap',
                ),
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
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'Baru Saja',
                        style: GoogleFonts.instrumentSans(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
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
                          style: GoogleFonts.instrumentSans(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (0 >
                          0) // Replace with actual unread count when available
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CD964),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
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
