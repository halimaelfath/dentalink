import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Import Service dan Model
import 'package:dentalink/core/services/patient_service.dart';
import 'package:dentalink/models/patient_model.dart';

import 'edit_profile_page.dart';

class UserIdentityScreen extends StatefulWidget {
  const UserIdentityScreen({super.key});

  @override
  State<UserIdentityScreen> createState() => _UserIdentityScreenState();
}

class _UserIdentityScreenState extends State<UserIdentityScreen> {
  // State untuk menampung data Pasien
  PatientModel? patient;
  bool loading = true;
  final Color primaryBlue = const Color(0xFF0066FF);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  String getInitials(String? name) {
    if (name == null || name.isEmpty) return "";
    List<String> nameParts = name.trim().split(" ");
    String initials = "";
    if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
      initials += nameParts[0][0].toUpperCase();
    }
    if (nameParts.length > 1 && nameParts[1].isNotEmpty) {
      initials += nameParts[1][0].toUpperCase();
    }
    return initials;
  }

  // --- LOGIC: Load Data menggunakan PatientService ---
  Future<void> _loadUserData() async {
    try {
      final service = PatientService();
      // Mengambil data profil pasien dari API
      final result = await service.getPatientProfile();

      if (mounted) {
        setState(() {
          patient = result;
          loading = false;
        });
      }
    } catch (e) {
      print('Error loading patient data: $e');
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // Helper formatting tanggal
  String _formatDateDisplay(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return "Tanggal tidak tersedia";
    }
    try {
      DateTime date = DateTime.parse(dateString);
      List<String> months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      return "${date.day} ${months[date.month - 1]} ${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  // Helper formatting gender
  String _formatGender(String? gender) {
    if (gender == null) return "Jenis kelamin tidak tersedia";
    String g = gender.toLowerCase();
    if (g == 'l' || g.contains('laki') || g == 'male') return "Laki - Laki";
    if (g == 'p' || g.contains('perempuan') || g == 'female') {
      return "Perempuan";
    }
    return gender;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    @override
    Widget _buildProfileAvatar(ImageProvider? imageProvider) {
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: CircleAvatar(
          radius: 35,
          backgroundColor: const Color(0xFF0066FF),
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Text(
                  getInitials(patient?.user?.fullName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
      );
    }

    // --- MAPPING DATA DINAMIS (FIXED) ---
    final userAccount = patient?.user;

    final String namaLengkap = userAccount?.fullName ?? "Nama tidak tersedia";
    final String email = userAccount?.email ?? "Email tidak tersedia";

    // Data Pasien (dari PatientModel)
    final String tanggalLahir = _formatDateDisplay(patient?.birthDate);
    final String jenisKelamin = _formatGender(patient?.gender);

    // FIX: Menggunakan 'phoneNumber' agar sesuai dengan Model User yang umum digunakan
    final String nomorTelepon = userAccount?.phone ?? "Nomor HP belum diisi";

    // FIX: Logika Avatar
    final avatarUrl = userAccount?.profileImage;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: _buildCustomHeader(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          children: [
            // Avatar & Nama
            _buildProfileAvatar(
              avatarUrl != null && avatarUrl.isNotEmpty
                  ? NetworkImage(avatarUrl)
                  : null,
            ),
            // Info Cards
            _buildInfoCard(
              icon: Icons.person_outline,
              label: 'Nama Lengkap',
              value: namaLengkap,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.mail_outline,
              label: 'Email',
              value: email,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal Lahir',
              value: tanggalLahir,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.male_outlined,
              label: 'Jenis Kelamin',
              value: jenisKelamin,
            ),
            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.call_outlined,
              label: 'Nomor Telepon',
              value: nomorTelepon,
            ),
            const SizedBox(height: 80),

            // Tombol Edit Profile
            SizedBox(
              width: double.infinity,
              height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: primaryBlue.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0066FF), Color(0xFF66BFFF)],
                  ),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditProfilePage(),
                      ),
                    ).then((_) {
                      // Refresh data ketika kembali dari halaman Edit
                      _loadUserData();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER UI (TIDAK DIUBAH) ---
  // --- GANTI KODE _buildCustomHeader YANG LAMA DENGAN INI ---
  Widget _buildCustomHeader(BuildContext context) {
    // Warna Biru Dominan untuk latar belakang tombol back
    return PreferredSize(
      preferredSize: const Size.fromHeight(60.0),
      child: Padding(
        padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // TOMBOL BACK KUSTOM DENGAN TEXT 'KEMBALI'
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 35,
                    height: 29,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: Color(0xFF2158A1),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Detail Akun',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      // Mengubah warna text menjadi biru sesuai request kode baru
                      color: const Color(0xFF2158A1),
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

  Widget _buildProfileAvatar(
    BuildContext context,
    String name,
    String? imageUrl,
  ) {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                ? NetworkImage(imageUrl)
                : null,
            backgroundColor: Colors.grey[200],
            child: (imageUrl == null || imageUrl.isEmpty)
                ? const Icon(Icons.person, size: 60, color: Colors.grey)
                : null,
          ),
          const SizedBox(height: 13),
          Text(
            name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: 'Instrument Sans',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, size: 28, color: Colors.black),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
