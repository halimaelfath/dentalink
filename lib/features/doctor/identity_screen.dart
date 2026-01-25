// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:dentalink/core/providers/user_provider.dart';
import 'edit_profile_page.dart';

class DoctorIdentityScreen extends StatefulWidget {
  const DoctorIdentityScreen({super.key});

  @override
  State<DoctorIdentityScreen> createState() => _DoctorIdentityScreenState();
}

class _DoctorIdentityScreenState extends State<DoctorIdentityScreen> {
  final Color primaryBlue = const Color(0xFF0066FF);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.fetchDoctorProfile();
    });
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
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        if (userProvider.isLoading && userProvider.doctor == null) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final doctor = userProvider.doctor;
        final userAccount = doctor?.user;

        final String namaLengkap =
            userAccount?.fullName ?? "Nama tidak tersedia";
        final String email = userAccount?.email ?? "Email tidak tersedia";
        final String jenisKelamin = _formatGender(doctor?.gender);
        final String nomorTelepon =
            userAccount?.phone ?? "Nomor HP belum diisi";

        // Data Khusus Dokter
        final String gelar = doctor?.degree ?? "-";
        final String spesialisasi = doctor?.specialization ?? "-";
        final String bio = doctor?.bio ?? "Belum ada bio singkat";
        final String? avatarUrl = userAccount?.profileImage;
        final String? signatureUrl = doctor?.signatureUrl;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(100.0),
            child: _buildCustomHeader(context),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 10.0,
            ),
            child: Column(
              children: [
                // Avatar & Nama
                _buildProfileAvatar(
                  avatarUrl != null && avatarUrl.isNotEmpty
                      ? NetworkImage(avatarUrl)
                      : null,
                  namaLengkap,
                ),

                // --- Info Cards Data Diri ---
                _buildSectionLabel("Data Diri"),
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

                const SizedBox(height: 25),
                // --- Info Cards Data Medis ---
                _buildSectionLabel("Informasi Medis"),

                _buildInfoCard(
                  icon: Icons.school_outlined,
                  label: 'Gelar',
                  value: gelar,
                ),
                const SizedBox(height: 15),
                _buildInfoCard(
                  icon: Icons.medical_services_outlined,
                  label: 'Spesialisasi',
                  value: spesialisasi,
                ),
                const SizedBox(height: 15),
                _buildInfoCard(
                  icon: Icons.article_outlined, // Icon dokumen/catatan
                  label: 'Bio Singkat',
                  value: bio,
                ),

                const SizedBox(height: 25),
                // --- Tanda Tangan ---
                _buildSectionLabel("Tanda Tangan Digital"),
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: signatureUrl != null && signatureUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.network(
                            signatureUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.broken_image,
                                      color: Colors.grey.shade400,
                                      size: 30,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Gagal memuat",
                                      style: GoogleFonts.instrumentSans(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          ),
                        )
                      : Center(
                          child: Text(
                            "Belum ada tanda tangan",
                            style: GoogleFonts.instrumentSans(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                ),

                const SizedBox(height: 50),

                // Tombol Edit Profile
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(76, 0, 102, 255),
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
                                builder: (context) =>
                                    const DoctorEditProfilePage(),
                              ),
                            ).then((result) {
                              if (!mounted) return;
                              if (result == true) {
                                Provider.of<UserProvider>(
                                  context,
                                  listen: false,
                                ).fetchDoctorProfile();
                              }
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- WIDGET HELPER UI ---

  Widget _buildSectionLabel(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF2158A1),
        ),
      ),
    );
  }

  Widget _buildCustomHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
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
                const SizedBox(width: 10),
                Text(
                  'Detail Akun',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2158A1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(ImageProvider? imageProvider, String? fullName) {
    return Container(
      margin: const EdgeInsets.only(top: 20, bottom: 30),
      child: CircleAvatar(
        radius: 60,
        backgroundColor: const Color(0xFF0066FF),
        backgroundImage: imageProvider,
        child: imageProvider == null
            ? Text(
                getInitials(fullName),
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
        crossAxisAlignment:
            CrossAxisAlignment.start, // Align top jika teks panjang
        children: [
          // Icon disejajarkan sedikit ke bawah agar pas dengan baris pertama teks
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(icon, size: 28, color: Colors.black),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 2), // Spasi kecil
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height:
                        1.3, // Line height agar lebih enak dibaca jika panjang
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
