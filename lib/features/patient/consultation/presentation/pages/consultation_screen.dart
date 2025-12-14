import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'package:dentalink/core/services/message_service.dart';
import 'package:dentalink/features/patient/confirmation/presentation/pages/confirmation_screen_doctor.dart';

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

  @override
  void initState() {
    super.initState();
    _loadDoctors();
    _searchController.addListener(_filterDoctors);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterDoctors);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    try {
      final doctors = await MessageService.getDoctors();
      setState(() {
        _allDoctors = doctors;
        _displayedDoctors = doctors;
        _isLoading = false;
      });
      _filterDoctors();
    } catch (e) {
      debugPrint('Error loading doctors: $e');
      // Fallback to error state or empty list
      setState(() {
        _allDoctors = [];
        _displayedDoctors = [];
        _isLoading = false;
      });
    }
  }

  void _filterDoctors() {
    final RegExp nonAlphabetic = RegExp(r'[^a-zA-Z]');
    String query = _searchController.text.toLowerCase().replaceAll(
      nonAlphabetic,
      '',
    );

    setState(() {
      _displayedDoctors = _allDoctors.where((doctor) {
        final nameSanitized =
            doctor.name!.toLowerCase().replaceAll(nonAlphabetic, '');
        final specialtySanitized =
            (doctor.specialization ?? '').toLowerCase().replaceAll(
                  nonAlphabetic,
                  '',
                );
        bool matchesSearch =
            nameSanitized.contains(query) || specialtySanitized.contains(query);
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _displayedDoctors.isEmpty
                ? const Center(
                    child: Text(
                      "Tidak ada dokter ditemukan",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      left: listHorizontalPadding,
                      right: listHorizontalPadding,
                      bottom: 16.0,
                    ),
                    itemCount: _displayedDoctors.length,
                    itemBuilder: (context, index) {
                      final doctor = _displayedDoctors[index];
                      return DoctorCard(
                        doctor: doctor,
                        // --- CALL THE POPUP FUNCTION HERE ---
                        onTap: () {
                          showConfirmationDoctorSheet(context, doctor);
                        },
                        // ------------------------------------
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        32,
        MediaQuery.of(context).padding.top + 35,
        32,
        16,
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(50),
          bottomRight: Radius.circular(50),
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
          Padding(
            padding: EdgeInsets.fromLTRB(16.0, MediaQuery.of(context).padding.top + 10, 16.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Konsultasi',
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
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _buildSearchBar()),
                    const SizedBox(width: 12),
                    _buildFilterButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 45.0,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.0),
      ),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Search',
          hintStyle: TextStyle(
            fontFamily: 'InstrumentSans',
            color: Colors.grey,
            fontSize: 14,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 12.0, right: 8.0),
            child: Icon(Icons.search, color: Colors.grey, size: 25),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 10.0),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return Container(
      width: 45.0,
      height: 45.0,
      decoration: const BoxDecoration(
        color: Color(0xFFEAF6FF),
        shape: BoxShape.circle,
      ),
      child: PopupMenuButton<String>(
        offset: const Offset(0, 50),
        icon: const Icon(Icons.filter_list, color: AppColors.darkBlue),
        color: const Color.fromARGB(255, 246, 245, 255),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.darkBlue, width: 1.0),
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
                  content: Text('Dokter sedang offline', style: TextStyle(fontFamily: 'InstrumentSans')),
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
                                      ? [AppColors.darkBlue, AppColors.lightBlue]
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
