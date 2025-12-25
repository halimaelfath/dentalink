import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'package:dentalink/core/services/message_service.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/features/patient/confirmation/presentation/pages/confirmation_screen_doctor.dart';
import 'package:dentalink/features/patient/chat/presentation/pages/chat_screen.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';

class ConsultationScreen extends StatefulWidget {
  const ConsultationScreen({super.key});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  List<User> _allDoctors = [];
  List<User> _displayedDoctors = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String _filterStatus = 'Semua';

  // --- Active Consultations State ---
  List<User> _activeConsultationDoctors = [];
  bool _isLoadingActive = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterDoctors);

    // Pastikan WebSocket terhubung untuk menerima status update real-time
    _initializeWebSocket();

    // Load doctors setelah WebSocket siap
    // Load data based on local session status
    _checkLocalActiveSession();

    // Tambahkan listener untuk status update dari WebSocket
    ChatService.addStatusUpdateListener(_handleStatusUpdate);
  }

  // Initialize WebSocket connection
  Future<void> _initializeWebSocket() async {
    try {
      await ChatService.connectWebSocket();
      debugPrint(
        '✅ [ConsultationScreen] WebSocket connected untuk menerima status update',
      );
    } catch (e) {
      debugPrint('⚠️ [ConsultationScreen] Gagal connect WebSocket: $e');
      // Tetap lanjutkan meskipun WebSocket gagal, data tetap bisa di-load dari API
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterDoctors);
    _searchController.dispose();

    // Hapus listener status update
    ChatService.removeStatusUpdateListener(_handleStatusUpdate);

    super.dispose();
  }

  // Handle status update dari WebSocket
  void _handleStatusUpdate(Map<String, dynamic> statusData) {
    debugPrint('🔄 [ConsultationScreen] Menerima status update: $statusData');

    // Cek apakah ini adalah update status online/offline
    if (statusData.containsKey('user_id') &&
        statusData.containsKey('is_online')) {
      final userId = statusData['user_id'];
      final isOnline = statusData['is_online'] is bool
          ? statusData['is_online'] as bool
          : (statusData['is_online'] == 1 || statusData['is_online'] == true);

      debugPrint(
        '📡 [ConsultationScreen] Update status untuk user ID: $userId, Status: ${isOnline ? "ONLINE" : "OFFLINE"}',
      );

      // Update status dokter di daftar jika ada
      bool found = false;
      setState(() {
        _allDoctors = _allDoctors.map((doctor) {
          if (doctor.id == userId) {
            found = true;
            debugPrint(
              '✅ [ConsultationScreen] Update status dokter ${doctor.name} dari ${doctor.isOnline} ke $isOnline',
            );
            return User(
              id: doctor.id,
              name: doctor.name,
              email: doctor.email,
              avatar: doctor.avatar,
              role: doctor.role,
              specialization: doctor.specialization,
              isOnline: isOnline,
              schedules: doctor.schedules,
              hasActiveConsultation: doctor.hasActiveConsultation,
              consultationId: doctor.consultationId,
              consultationStatus: doctor.consultationStatus,
            );
          }
          return doctor;
        }).toList();

        // Refresh filtered doctors
        _filterDoctors();
      });

      if (!found) {
        debugPrint(
          '⚠️ [ConsultationScreen] Dokter dengan ID $userId tidak ditemukan di daftar, refresh dari server...',
        );
        // Jika dokter tidak ditemukan, refresh dari server
        _loadDoctors();
      }
    }
  }

  Future<void> _checkLocalActiveSession() async {
    try {
      final session =
          await ConsultationSessionService.getActiveConsultationSession();

      // Check if we have a valid session locally
      if (session != null && session['user_id'] != null) {
        debugPrint(
          '✅ [ConsultationScreen] Local Active Session Found: ${session['user_id']}',
        );
        final int doctorId = session['user_id'];

        setState(() {
          _isLoading = true;
        });

        // Fetch doctor details
        final doctor = await ChatService.getDoctorById(doctorId);

        if (doctor != null && mounted) {
          // If we have a doctor, show ONLY this doctor in active section
          setState(() {
            _activeConsultationDoctors = [
              User(
                id: doctor.id,
                name: doctor.name,
                email: doctor.email,
                avatar: doctor.avatar,
                role: doctor.role,
                specialization: doctor.specialization,
                isOnline: doctor.isOnline,
                hasActiveConsultation: true,
                consultationId: session['consultation_id'],
                consultationStatus: 'active', // Assumed active by local session
              ),
            ];
            // Clear other list to hide "Semua Dokter"
            _allDoctors = [];
            _displayedDoctors = [];
            _isLoading = false;
            _isLoadingActive = false;
          });
          return; // Stop here, do not load other doctors
        }
      }

      // If no local session or doctor not found, fallback to normal load
      if (mounted) {
        _loadDoctors();
        _loadActiveConsultations();
      }
    } catch (e) {
      debugPrint('❌ [ConsultationScreen] Error checking local session: $e');
      // Fallback
      if (mounted) {
        _loadDoctors();
        _loadActiveConsultations();
      }
    }
  }

  Future<void> _loadDoctors() async {
    try {
      debugPrint('🔄 [ConsultationScreen] Memulai memuat daftar dokter...');
      debugPrint('   ⏰ Timestamp: ${DateTime.now().toIso8601String()}');

      // Pastikan selalu fetch fresh data dari server (tidak menggunakan cache)
      final doctors = await MessageService.getDoctors();
      debugPrint(
        '✅ [ConsultationScreen] Berhasil memuat ${doctors.length} dokter dari server',
      );

      if (doctors.isEmpty) {
        debugPrint(
          '⚠️ [ConsultationScreen] Daftar dokter kosong - mungkin tidak ada dokter di database atau masalah koneksi',
        );
      } else {
        for (var doctor in doctors) {
          debugPrint(
            '  👨‍⚕️ Dokter: ${doctor.name} (ID: ${doctor.id}, Online: ${doctor.isOnline ?? false})',
          );
        }
      }

      setState(() {
        // Selalu replace dengan data fresh dari server
        _allDoctors = doctors;
        _displayedDoctors = doctors;
        _isLoading = false;
      });
      _filterDoctors();
    } catch (e, stackTrace) {
      debugPrint('❌ [ConsultationScreen] Error loading doctors: $e');
      debugPrint('Stack trace: $stackTrace');
      // Fallback to error state or empty list
      setState(() {
        _allDoctors = [];
        _displayedDoctors = [];
        _isLoading = false;
      });

      // Tampilkan pesan error ke user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat daftar dokter: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _loadActiveConsultations() async {
    try {
      debugPrint('🔄 [ConsultationScreen] Memuat konsultasi aktif...');
      final consultations = await ChatService.getActiveConsultations();

      final List<User> doctors = [];
      for (var consultation in consultations) {
        if (consultation.doctor?.user != null) {
          final u = consultation.doctor!.user!;
          // Create User object from consultation doctor data
          doctors.add(
            User(
              id: u.id,
              name: u.name,
              role: u.role,
              avatar: u.avatar,
              specialization: u.specialization,
              isOnline: u.isOnline,
              hasActiveConsultation: true,
              consultationId: consultation.consultationId,
              consultationStatus: consultation.status,
            ),
          );
        }
      }

      debugPrint(
        '✅ [ConsultationScreen] Ditemukan ${doctors.length} konsultasi aktif',
      );

      if (mounted) {
        setState(() {
          _activeConsultationDoctors = doctors;
          _isLoadingActive = false;
        });
      }
    } catch (e) {
      debugPrint('❌ [ConsultationScreen] Gagal memuat konsultasi aktif: $e');
      if (mounted) {
        setState(() {
          _isLoadingActive = false;
        });
      }
    }
  }

  void _filterDoctors() {
    final RegExp nonAlphabetic = RegExp(r'[^a-zA-Z]');
    String query = _searchController.text.toLowerCase().trim().replaceAll(
      nonAlphabetic,
      '',
    );

    setState(() {
      _displayedDoctors = _allDoctors.where((doctor) {
        final doctorName = doctor.name ?? '';
        final nameSanitized = doctorName.toLowerCase().replaceAll(
          nonAlphabetic,
          '',
        );
        final specialtySanitized = (doctor.specialization ?? '')
            .toLowerCase()
            .replaceAll(nonAlphabetic, '');
        bool matchesSearch =
            query.isEmpty ||
            nameSanitized.contains(query) ||
            specialtySanitized.contains(query);
        bool matchesStatus = true;
        if (_filterStatus == 'Online') {
          matchesStatus = doctor.isOnline == true;
        } else if (_filterStatus == 'Offline') {
          matchesStatus = doctor.isOnline == false;
        }
        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    const double listHorizontalPadding = 16.0;

    return Scaffold(
      appBar: null,
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context),
          const SizedBox(height: 16.0),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                debugPrint('🔄 Pull-to-refresh triggered');
                // Load data based on local session status
                await _checkLocalActiveSession();
              },
              child: ListView(
                padding: const EdgeInsets.only(
                  left: listHorizontalPadding,
                  right: listHorizontalPadding,
                  bottom: 16.0,
                ),
                children: [
                  // --- SECTION: SESI AKTIF (JIKA ADA) ---
                  if (_activeConsultationDoctors.isNotEmpty) ...[
                    Text(
                      'Sesi Aktif',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _activeConsultationDoctors.length,
                      itemBuilder: (context, index) {
                        final doctor = _activeConsultationDoctors[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.darkBlue.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            color: const Color(0xFFF0F9FF), // Light blue tint
                          ),
                          child: DoctorCard(
                            doctor: doctor,
                            onTap: () {
                              // Resume Chat directly
                              _navigateToChat(doctor);
                            },
                          ),
                        );
                      },
                    ),
                    if (_displayedDoctors.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Semua Dokter',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],

                  // --- SECTION: SEMUA DOKTER ---
                  if (_isLoading && _displayedDoctors.isEmpty)
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.3,
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  else if (_displayedDoctors.isEmpty)
                    if (_activeConsultationDoctors.isEmpty)
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.3,
                        child: const Center(
                          child: Text(
                            "Tidak ada dokter ditemukan",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink() // Hide "Tidak ada dokter" if we have active ones
                  else
                    ..._displayedDoctors.map((doctor) {
                      return DoctorCard(
                        doctor: doctor,
                        onTap: () {
                          // Check if this doctor is already in active sessions
                          bool isActive = _activeConsultationDoctors.any(
                            (activeDoc) => activeDoc.id == doctor.id,
                          );

                          if (isActive) {
                            // Resume Chat directly
                            _navigateToChat(doctor);
                          } else {
                            // Start New Consultation (Show Confirmation)
                            showConfirmationDoctorSheet(context, doctor);
                          }
                        },
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Navigasi langsung ke ChatScreen
  void _navigateToChat(User doctor) {
    if (doctor.id != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(
            doctorId: doctor.id,
            doctorName: doctor.name,
            doctorRole: doctor.specialization ?? 'Dokter',
            doctorAvatar: doctor.avatar ?? 'assets/images/ava.jpg',
            isOnline: doctor.isOnline ?? false,
          ),
        ),
      );
    }
  }

  Widget _buildHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = screenWidth * 0.08;
    final topPadding =
        (screenHeight * 0.03).clamp(30.0, 50.0) +
        MediaQuery.of(context).padding.top;
    final bottomPadding = (screenHeight * 0.01).clamp(8.0, 10.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topPadding,
        horizontalPadding,
        bottomPadding,
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        image: DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Konsultasi',
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Pilih dokter untuk konsultasi',
            style: GoogleFonts.instrumentSans(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Row(
              children: [
                Expanded(child: _buildSearchBar()),
                const SizedBox(width: 12),
                _buildFilterButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 37,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: StatefulBuilder(
        builder: (context, setState) {
          return TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {});
              _filterDoctors();
            },
            style: GoogleFonts.instrumentSans(
              textStyle: const TextStyle(fontSize: 14, color: Colors.black),
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 2,
              ),
              hintText: "Search",
              hintStyle: GoogleFonts.instrumentSans(
                textStyle: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 4, right: 2),
                child: Icon(Icons.search, color: Colors.grey[400], size: 20),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      color: Colors.grey[400],
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        _filterDoctors();
                      },
                    )
                  : null,
              border: InputBorder.none,
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterButton() {
    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: PopupMenuButton<String>(
        offset: const Offset(0, 50),
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey[300]!),
        ),
        onSelected: (v) => setState(() {
          _filterStatus = v;
          _filterDoctors();
        }),
        itemBuilder: (context) => [
          _buildPopupItem('Semua', _filterStatus == 'Semua'),
          _buildPopupItem('Online', _filterStatus == 'Online'),
          _buildPopupItem('Offline', _filterStatus == 'Offline'),
        ],
        child: Center(
          child: Icon(Icons.filter_list, color: AppColors.darkBlue, size: 20),
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(String title, bool isSelected) {
    return PopupMenuItem<String>(
      value: title,
      height: 40,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.darkBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(5.0),
              border: Border.all(
                color: isSelected ? AppColors.darkBlue : Colors.grey,
                width: 2.0,
              ),
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 16.0, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'InstrumentSans',
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  final User doctor;
  final VoidCallback onTap;

  const DoctorCard({super.key, required this.doctor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    bool isOnline = doctor.isOnline == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.0),
        child: InkWell(
          onTap: () {
            if (isOnline) {
              onTap(); // Hanya jalankan onTap jika dokter online
            } else {
              // Tampilkan pesan bahwa dokter sedang offline
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Dokter sedang offline',
                    style: TextStyle(fontFamily: 'InstrumentSans'),
                  ),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(16.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
              color: Colors.transparent,
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                          color: const Color(0xFFF0F0F0),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.0),
                          child: Image.asset(
                            doctor.avatar ?? 'assets/images/ava.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => const Icon(Icons.person),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doctor.name ?? 'Dokter',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              doctor.specialization ?? 'Spesialis',
                              style: const TextStyle(
                                fontFamily: 'Istok Web',
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 6.0,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.0),
                                gradient: LinearGradient(
                                  colors: isOnline
                                      ? [
                                          AppColors.darkBlue,
                                          AppColors.lightBlue,
                                        ]
                                      : [AppColors.darkRed, AppColors.lightRed],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Text(
                                isOnline ? 'Online' : 'Offline',
                                style: const TextStyle(
                                  fontFamily: 'InstrumentSans',
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Overlay gelap jika dokter offline
                if (!isOnline)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
