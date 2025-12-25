import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'package:dentalink/core/widgets/custom_bottom_navigation_bar.dart';

// Model classes for statistics response
class DoctorStatistics {
  final int totalConsultationsThisMonth;
  final List<PatientStatistics> patients;

  DoctorStatistics({
    required this.totalConsultationsThisMonth,
    required this.patients,
  });

  factory DoctorStatistics.fromJson(Map<String, dynamic> json) {
    var patientsList = json['patients'] as List;
    List<PatientStatistics> patients = patientsList
        .map((patient) => PatientStatistics.fromJson(patient))
        .toList();

    return DoctorStatistics(
      totalConsultationsThisMonth:
          json['total_completed_booking_this_month'] ?? 0,
      patients: patients,
    );
  }
}

class PatientStatistics {
  final int patientId;
  final String name;
  final String gender;
  final int? age;
  final int consultationCount;

  PatientStatistics({
    required this.patientId,
    required this.name,
    required this.gender,
    this.age,
    required this.consultationCount,
  });

  factory PatientStatistics.fromJson(Map<String, dynamic> json) {
    return PatientStatistics(
      patientId: json['patient_id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      gender: json['gender'] ?? '-',
      age: json['age'],
      consultationCount: json['consultation_count'] ?? 0,
    );
  }
}

class StatistikPasienPage extends StatefulWidget {
  const StatistikPasienPage({
    super.key,
    this.includeBottomNav = true,
    this.onBackPressed,
  });

  final bool includeBottomNav;
  final VoidCallback? onBackPressed;

  @override
  State<StatistikPasienPage> createState() => _StatistikPasienPageState();
}

class _StatistikPasienPageState extends State<StatistikPasienPage> {
  int _selectedIndex = 1;
  bool _isLoading = true;
  String? _errorMessage;
  DoctorStatistics? _statistics;

  // --- VARIABLES UNTUK CUSTOM POPUP FILTER ---
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isMenuOpen = false;
  String _selectedFilter = 'Filter A-Z';

  final List<String> _filterOptions = [
    'Filter A-Z',
    'Filter Z-A',
    'Filter Pasien Terbaru',
    'Filter Pasien Terlama',
    'Filter Umur Tua-Muda',
    'Filter Umur Muda-Tua',
  ];

  @override
  void initState() {
    super.initState();
    _fetchStatistics();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Auto-refresh setiap kali screen dikunjungi
    _fetchStatistics();
  }

  Future<void> _fetchStatistics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.BASE_URL}${ApiConstants.doctorStatisticsEndpoint}',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          setState(() {
            _statistics = DoctorStatistics.fromJson(jsonResponse['data']);
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage =
                jsonResponse['message'] ?? 'Failed to load statistics';
            _isLoading = false;
          });
        }
      } else if (response.statusCode == 404) {
        setState(() {
          _errorMessage = 'Doctor not found';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to connect to server: $e';
        _isLoading = false;
      });
    }
  }

  Future<String> _getToken() async {
    await AuthService().loadAuthData();
    final token = AuthService().getAccessToken() ?? '';
    return token;
  }

  int get _maleCount {
    if (_statistics == null) return 0;
    return _statistics!.patients
        .where(
          (p) =>
              p.gender.toLowerCase() == 'l' ||
              p.gender.toLowerCase() == 'laki-laki' ||
              p.gender.toLowerCase() == 'male' ||
              p.gender.toLowerCase() == 'm',
        )
        .length;
  }

  int get _femaleCount {
    if (_statistics == null) return 0;
    return _statistics!.patients
        .where(
          (p) =>
              p.gender.toLowerCase() == 'p' ||
              p.gender.toLowerCase() == 'perempuan' ||
              p.gender.toLowerCase() == 'female' ||
              p.gender.toLowerCase() == 'f',
        )
        .length;
  }

  List<PatientStatistics> get _filteredPatients {
    if (_statistics == null) return [];

    var patients = List<PatientStatistics>.from(_statistics!.patients);

    switch (_selectedFilter) {
      case 'Filter A-Z':
        patients.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Filter Z-A':
        patients.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'Filter Pasien Terbaru':
        patients.sort((a, b) => b.patientId.compareTo(a.patientId));
        break;
      case 'Filter Pasien Terlama':
        patients.sort((a, b) => a.patientId.compareTo(b.patientId));
        break;
      case 'Filter Umur Tua-Muda':
        patients.sort((a, b) {
          if (a.age == null) return 1;
          if (b.age == null) return -1;
          return b.age!.compareTo(a.age!);
        });
        break;
      case 'Filter Umur Muda-Tua':
        patients.sort((a, b) {
          if (a.age == null) return 1;
          if (b.age == null) return -1;
          return a.age!.compareTo(b.age!);
        });
        break;
    }

    return patients;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) {
      setState(() {
        _isMenuOpen = false;
      });
    }
  }

  void _toggleFilterMenu() {
    if (_isMenuOpen) {
      _removeOverlay();
    } else {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
      setState(() {
        _isMenuOpen = true;
      });
    }
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeOverlay,
              behavior: HitTestBehavior.translucent,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: 250,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(-205, 55),
              child: Material(
                elevation: 5.0,
                borderRadius: BorderRadius.circular(12),
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF357ABD),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _filterOptions.map((option) {
                      return RadioListTile<String>(
                        title: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                        value: option,
                        // ignore: deprecated_member_use
                        groupValue: _selectedFilter,
                        activeColor: const Color(0xFF357ABD),
                        dense: true,
                        visualDensity: const VisualDensity(
                          horizontal: VisualDensity.minimumDensity,
                          vertical: VisualDensity.minimumDensity,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                        ),
                        // ignore: deprecated_member_use
                        onChanged: (value) {
                          setState(() {
                            _selectedFilter = value!;
                          });
                          _removeOverlay();
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // ================= HEADER SECTION =================
          Container(
            height: 190,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              image: const DecorationImage(
                image: AssetImage('assets/images/Gradient_Dot.png'),
                fit: BoxFit.cover,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 30, 25, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistik Pasien',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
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
                            child: const TextField(
                              decoration: InputDecoration(
                                hintText: 'Search',
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: Colors.grey,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        CompositedTransformTarget(
                          link: _layerLink,
                          child: GestureDetector(
                            onTap: _toggleFilterMenu,
                            child: Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: _isMenuOpen
                                    ? const Color(0xFFD4E9FD)
                                    : const Color(0xFFE3F2FD),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                                border: _isMenuOpen
                                    ? Border.all(
                                        color: const Color(0xFF357ABD),
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: const Icon(
                                Icons.tune,
                                color: Color(0xFF357ABD),
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ================= CONTENT SECTION =================
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 60, color: Colors.red[400]),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _fetchStatistics,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: Column(
                children: [
                  // ================= CARDS SECTION =================
                  Padding(
                    padding: const EdgeInsets.fromLTRB(25, 20, 25, 25),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // KARTU KIRI (TOTAL)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: const Color(0xFF2158A1),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withValues(alpha: 0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.person_outline,
                                        color: Color(0xFF2158A1),
                                        size: 25,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: const Text(
                                          'Pasien Konsultasi Bulan ini',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF2158A1),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  const Divider(),
                                  const Spacer(),
                                  Text(
                                    '${_statistics?.totalConsultationsThisMonth ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 42,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2158A1),
                                    ),
                                  ),
                                  const Text(
                                    'Orang',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // KARTU KANAN (GENDER)
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: _buildGenderCard(
                                    title: 'Jumlah Pasien Laki-laki',
                                    count: _maleCount.toString(),
                                    icon: Icons.male,
                                    color: const Color(0xFF4A90E2),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: _buildGenderCard(
                                    title: 'Jumlah Pasien Perempuan',
                                    count: _femaleCount.toString(),
                                    icon: Icons.female,
                                    color: const Color(0xFFE91E63),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ================= TABLE SECTION =================
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: RefreshIndicator(
                        onRefresh: _fetchStatistics,
                        color: const Color(0xFF357ABD),
                        child: Column(
                          children: [
                            // Table Header
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue[400]!,
                                    Colors.blue[800]!,
                                  ],
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                ),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  topRight: Radius.circular(15),
                                ),
                              ),
                              child: Table(
                                columnWidths: const {
                                  0: FlexColumnWidth(0.7),
                                  1: FlexColumnWidth(1.5),
                                  2: FlexColumnWidth(1.4),
                                  3: FlexColumnWidth(1.0),
                                },
                                children: [
                                  TableRow(
                                    children: [
                                      _buildHeaderCell('No'),
                                      _buildHeaderCell('Nama'),
                                      _buildHeaderCell('Jenis Kelamin'),
                                      _buildHeaderCell('Umur'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Table Body
                            Expanded(
                              child: _filteredPatients.isEmpty
                                  ? ListView(
                                      children: [
                                        Center(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 50,
                                            ),
                                            child: Text(
                                              'Tidak ada data pasien',
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: 16,
                                                color: Colors.grey[600],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : SingleChildScrollView(
                                      child: Table(
                                        border: TableBorder(
                                          horizontalInside: BorderSide(
                                            color: Colors.grey.withValues(
                                              alpha: 0.1,
                                            ),
                                            width: 1,
                                          ),
                                        ),
                                        columnWidths: const {
                                          0: FlexColumnWidth(0.7),
                                          1: FlexColumnWidth(1.5),
                                          2: FlexColumnWidth(1.4),
                                          3: FlexColumnWidth(1.0),
                                        },
                                        children: _buildTableRows(),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: widget.includeBottomNav
          ? CustomBottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
              items: [
                CustomBottomNavigationBarItem(
                  icon: Icons.home_outlined,
                  label: 'Home',
                ),
                CustomBottomNavigationBarItem(
                  icon: Icons.show_chart,
                  label: 'Statistik',
                ),
                CustomBottomNavigationBarItem(
                  icon: Icons.chat_bubble_outline,
                  label: 'Konsultasi',
                ),
                CustomBottomNavigationBarItem(
                  icon: Icons.person_outline,
                  label: 'Profil',
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildGenderCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black54, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          fontFamily: 'Poppins',
        ),
        textAlign: text == 'Nama' ? TextAlign.left : TextAlign.center,
      ),
    );
  }

  List<TableRow> _buildTableRows() {
    final patients = _filteredPatients;

    return patients.asMap().entries.map((entry) {
      final index = entry.key + 1;
      final patient = entry.value;
      final isEven = index % 2 == 0;

      return TableRow(
        decoration: BoxDecoration(
          color: isEven ? Colors.white : const Color(0xFFF5F7FA),
        ),
        children: [
          _buildTableCell('$index', isCenter: true),
          _buildTableCell(patient.name, isBold: true),
          _buildTableCell(
            patient.gender.toLowerCase() == 'l' ||
                    patient.gender.toLowerCase() == 'laki-laki' ||
                    patient.gender.toLowerCase() == 'male' ||
                    patient.gender.toLowerCase() == 'm'
                ? 'Laki-laki'
                : (patient.gender.toLowerCase() == 'p' ||
                          patient.gender.toLowerCase() == 'perempuan' ||
                          patient.gender.toLowerCase() == 'female' ||
                          patient.gender.toLowerCase() == 'f'
                      ? 'Perempuan'
                      : patient.gender),
            isCenter: true,
          ),
          _buildTableCell(
            patient.age != null ? '${patient.age} Tahun' : '-',
            isCenter: true,
          ),
        ],
      );
    }).toList();
  }

  Widget _buildTableCell(
    String text, {
    bool isCenter = false,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: Colors.black87,
          fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
          fontFamily: 'Poppins',
        ),
        textAlign: isCenter ? TextAlign.center : TextAlign.left,
      ),
    );
  }
}
