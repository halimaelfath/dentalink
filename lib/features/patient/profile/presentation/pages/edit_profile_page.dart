import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
// TAMBAHKAN KODE INI
import 'package:dentalink/core/services/patient_service.dart';
import 'package:dentalink/models/patient_model.dart';
import 'package:dentalink/models/user_model.dart';

// ============================================================================
// MARK: - 🎨 KONSTANTA WARNA (COLOR PALETTE)
// ============================================================================

const Color primaryBlue = Color(0xFF1E88E5);
const Color secondaryBlue = Color(0xFF2158A1);
const Color inputBorderColor = Color(0xFFC0C0C0);

// Warna untuk field ReadOnly (Email & Tanggal Lahir)
const Color readOnlyFieldColor = Color(0xFFF5F5F5);
const Color readOnlyTextColor = Color(0xFF9E9E9E);

const Color blackTextColor = Colors.black;

// Warna gradasi tombol Simpan
const Color gradientStartColor = Color(0xFF0066FF);
const Color gradientEndColor = Color(0xFF66BFFF);

// ============================================================================
// MARK: - 📦 MODEL DATA
// ============================================================================

class ProfileData {
  final String namaLengkap;
  ProfileData({required this.namaLengkap});
}

// ============================================================================
// MARK: - 📱 HALAMAN UTAMA (STATEFUL WIDGET)
// ============================================================================

class EditProfilePage extends StatefulWidget {
  final void Function(ProfileData newProfileData)? onProfileUpdated;

  const EditProfilePage({super.key, this.onProfileUpdated});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // --- STATE ---
  // --- STATE BARU (DINAMIS) ---
  File? _profileImageFile;
  User? user;
  PatientModel? patient;
  bool isLoading = true; // Untuk loading saat awal buka
  bool isSaving = false; // Untuk loading saat tombol simpan ditekan

  // Controller diinit kosong dulu, nanti diisi saat _loadData
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _loadData(); // Panggil fungsi ambil data saat halaman dibuka
  }

  // --- LOGIC: LOAD DATA ---
  Future<void> _loadData() async {
    try {
      final result = await PatientService().getPatientProfile();
      if (mounted) {
        setState(() {
          patient = result;
          isLoading = false;

          if (patient != null) {
            // Isi Controller dengan data dari API
            _namaController.text = patient?.user?.fullName ?? '';
            _emailController.text = patient?.user?.email ?? '';
            _phoneController.text =
                patient?.user?.phone ??
                ''; // Pastikan field phoneNumber sesuai User Model
            _dateController.text = _formatDateForDisplay(patient?.birthDate);

            // Logic Gender (API 'L'/'P' -> UI 'Laki - Laki'/'Perempuan')
            String g = patient?.gender?.toLowerCase() ?? '';
            if (g == 'l' || g.contains('laki') || g == 'male') {
              _selectedGender = 'Laki - Laki';
            } else if (g == 'p' ||
                g.contains('perempuan') ||
                g.contains('female')) {
              _selectedGender = 'Perempuan';
            } else {
              // Jika API mengembalikan data tidak terduga, set ke null (atau default yang aman)
              _selectedGender = null;
            }
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Helper kecil untuk format tanggal dari API (YYYY-MM-DD) ke UI (DD Bulan YYYY)
  String _formatDateForDisplay(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return "";
    try {
      DateTime date = DateTime.parse(isoDate);
      const monthNames = [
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
      return "${date.day} ${monthNames[date.month - 1]} ${date.year}";
    } catch (e) {
      return isoDate;
    }
  }

  // --- LIFE CYCLE ---
  @override
  void dispose() {
    _dateController.dispose();
    _namaController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ============================================================================
  // MARK: - ⚙️ IMAGE PICKER & DATE PICKER
  // ============================================================================

  Future<void> _pickImageFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImageFile = File(pickedFile.path); // Simpan file yang dipilih
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    FocusScope.of(context).unfocus();

    DateTime initialDate;
    try {
      final parts = _dateController.text.split(' ');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final year = int.parse(parts[2]);

        final monthMap = {
          'Januari': 1,
          'Februari': 2,
          'Maret': 3,
          'April': 4,
          'Mei': 5,
          'Juni': 6,
          'Juli': 7,
          'Agustus': 8,
          'September': 9,
          'Oktober': 10,
          'November': 11,
          'Desember': 12,
        };

        final month = monthMap[parts[1]];
        initialDate = month != null
            ? DateTime(year, month, day)
            : DateTime.now();
      } else {
        initialDate = DateTime.now();
      }
    } catch (_) {
      initialDate = DateTime.now();
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryBlue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogTheme: DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      const monthNames = [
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

      setState(() {
        _dateController.text =
            "${pickedDate.day} ${monthNames[pickedDate.month - 1]} ${pickedDate.year}";
      });
    }
  }

  // ============================================================================
  // MARK: - ⚙️ LOGIC SIMPAN PROFIL
  // ============================================================================

  Future<void> _saveProfile() async {
    setState(() => isSaving = true);

    // Konversi Gender UI ke Format API (L/P)
    String? genderApi;
    if (_selectedGender == 'Laki - Laki') genderApi = 'L';
    if (_selectedGender == 'Perempuan') genderApi = 'P';

    // Konversi Tanggal UI (2 Oktober 1990) ke API (1990-10-02)
    // Catatan: _dateController.text berisi format display.
    // Sebaiknya simpan DateTime asli di variabel terpisah, tapi untuk cepat kita parse balik:
    String? birthDateApi;
    try {
      // Logic parsing sederhana berdasarkan format "2 Oktober 1990"
      final parts = _dateController.text.split(' ');
      if (parts.length == 3) {
        final day = parts[0].padLeft(2, '0');
        final year = parts[2];
        final monthMap = {
          'Januari': '01',
          'Februari': '02',
          'Maret': '03',
          'April': '04',
          'Mei': '05',
          'Juni': '06',
          'Juli': '07',
          'Agustus': '08',
          'September': '09',
          'Oktober': '10',
          'November': '11',
          'Desember': '12',
        };
        final month = monthMap[parts[1]] ?? '01';
        birthDateApi = "$year-$month-$day";
      }
    } catch (_) {}

    try {
      final response = await PatientService().updatePatientProfile(
        fullName: _namaController.text,
        gender: genderApi,
        birthDate: birthDateApi,
        // Tambahkan parameter lain jika service mendukung, misal phone/address
      );

      if (mounted) {
        setState(() => isSaving = false);

        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Profil berhasil diperbarui!"),
              backgroundColor: Colors.green,
            ),
          );
          // Kembali ke halaman sebelumnya dengan nilai true agar halaman depan refresh
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? "Gagal memperbarui profil"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showConfirmationDialog() {
    FocusScope.of(context).unfocus();

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // --- TEXT TITLE ---
                const Text(
                  "Konfirmasi Pengubahan Profile?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Instrument Sans",
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 25),

                // --- 2 BUTTONS ---
                Row(
                  children: [
                    // Tombol kiri (outlined)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF2158A1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                            side: const BorderSide(
                              color: Colors.black12,
                              width: 1.0,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          "Tidak, kembali",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                            fontFamily: "Instrument Sans",
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Tombol kanan (biru gradient)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Tutup dialog
                          _saveProfile(); // Jalankan fungsi simpan API
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2158A1),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Iya, lanjutkan',
                          style: TextStyle(
                            fontFamily: "Instrument Sans",
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================================
  // MARK: - 🔨 HELPER WIDGETS
  // ============================================================================

  Widget _buildLabel({required String label}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: blackTextColor,
          fontFamily: 'Instrument Sans',
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isReadOnly = false,
    VoidCallback? onTap,
    Color? customFieldColor,
  }) {
    final Color fieldColor =
        customFieldColor ?? (isReadOnly ? readOnlyFieldColor : Colors.white);
    final Color contentColor = isReadOnly ? readOnlyTextColor : blackTextColor;

    return Container(
      decoration: BoxDecoration(
        color: fieldColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: inputBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: isReadOnly,
        onTap: onTap,
        style: TextStyle(
          fontSize: 16,
          color: contentColor,
          fontWeight: FontWeight.w600,
          fontFamily: 'Instrument Sans',
        ),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 15, right: 10),
            child: Icon(icon, color: contentColor, size: 28),
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: inputBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedGender,
        decoration: const InputDecoration(
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 15, right: 10),
            child: Icon(Icons.male_outlined, color: blackTextColor, size: 28),
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
        icon: const Padding(
          padding: EdgeInsets.only(right: 15),
          child: Icon(
            Icons.keyboard_arrow_down,
            color: blackTextColor,
            size: 28,
          ),
        ),
        style: const TextStyle(
          fontSize: 16,
          color: blackTextColor,
          fontWeight: FontWeight.w600,
          fontFamily: 'Instrument Sans',
        ),
        items: [
          'Laki - Laki',
          'Perempuan',
        ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (value) => setState(() => _selectedGender = value),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    final String initials = (patient?.user?.fullName ?? 'U').trim().isNotEmpty
        ? patient!.user!.fullName!.trim()[0].toUpperCase()
        : 'U';

    ImageProvider? imageProvider;

    if (_profileImageFile != null) {
      imageProvider = FileImage(_profileImageFile!);
    } else if (patient?.user?.profileImage != null &&
        patient!.user!.profileImage!.isNotEmpty) {
      imageProvider = NetworkImage(patient!.user!.profileImage!);
    } else {
      imageProvider = null;
    }

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.15),
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  )
                : null,
          ),

          // ✅ Tombol ganti foto
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImageFromGallery,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: secondaryBlue,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // <--- AKHIR PERBAIKAN UTAMA --->

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [gradientStartColor, gradientEndColor],
            ),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.3),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ElevatedButton(
            // Disable tombol jika sedang proses saving
            onPressed: isSaving ? null : _showConfirmationDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.zero,
            ),
            child: const Text(
              'Simpan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================================
  // MARK: - 🖼️ BUILD METHOD
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    // Tampilkan Loading Indicator jika data sedang diambil
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: primaryBlue)),
      );
    }

    // Tampilkan Loading Overlay (opsional/transparan) jika sedang menyimpan
    if (isSaving) {
      // Kita biarkan UI tetap muncul tapi user tahu proses sedang berjalan
      // (Indikator bisa ditambahkan di tombol simpan, tapi karena tidak boleh ubah UI,
      // kita andalkan SnackBar error/success setelah proses selesai).
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: InkWell(
          onTap: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.arrow_back_ios_new, color: secondaryBlue, size: 20),
                SizedBox(width: 13),
                Text(
                  "Edit Profile",
                  style: TextStyle(
                    color: secondaryBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileAvatar(),
            const SizedBox(height: 45),

            _buildLabel(label: 'Nama Lengkap'),
            _buildInputField(
              controller: _namaController,
              icon: Icons.person_outline,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Email'),
            _buildInputField(
              controller: _emailController,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              isReadOnly: true,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Tanggal Lahir'),
            _buildInputField(
              controller: _dateController,
              icon: Icons.calendar_today_outlined,
              keyboardType: TextInputType.datetime,
              onTap: () => _selectDate(context),
              customFieldColor: Colors.white,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Jenis Kelamin'),
            _buildDropdownField(),
            const SizedBox(height: 15),

            _buildLabel(label: 'Nomor Telepon'),
            _buildInputField(
              controller: _phoneController,
              icon: Icons.call_outlined,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 60),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }
}
