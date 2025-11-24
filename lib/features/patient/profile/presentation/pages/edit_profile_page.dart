import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
// import 'package:google_fonts/google_fonts.dart'; // <--- DIHAPUS (Tidak digunakan dalam TextStyle)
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
  File? _profileImageFile;

  final TextEditingController _namaController = TextEditingController(
    text: "Tendou Souji",
  );
  final TextEditingController _emailController = TextEditingController(
    text: "kabutonouji@gmail.com",
  );
  final TextEditingController _dateController = TextEditingController(
    text: "2 Oktober 1990",
  );
  final TextEditingController _phoneController = TextEditingController(
    text: "0889-5412-074",
  );

  String? _selectedGender = 'Laki - Laki';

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
            dialogBackgroundColor: Colors.white,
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

  void _saveProfile() {
    final newProfile = ProfileData(namaLengkap: _namaController.text);

    widget.onProfileUpdated?.call(newProfile);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profil berhasil diubah!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showConfirmationDialog() {
    FocusScope.of(context).unfocus();

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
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
                          Navigator.pop(context);
                          _saveProfile();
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
            color: Colors.grey.withOpacity(0.05),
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
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedGender,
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

  // <--- PERBAIKAN UTAMA DI SINI: MENGGUNAKAN _profileImageFile DAN GESTUREDETECTOR --->
  Widget _buildProfileAvatar() {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            // Perbaikan: Menampilkan gambar dari File jika sudah dipilih, jika tidak dari Network
            backgroundImage: _profileImageFile != null
                ? FileImage(_profileImageFile!) as ImageProvider
                : const NetworkImage(
                    'https://tse2.mm.bing.net/th/id/OIP.i_aE9Z9w4fHYOzJnZPHc1gHaEQ?pid=Api&P=0&h=180',
                  ),
            backgroundColor: Colors.grey,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            // Perbaikan: Menambahkan GestureDetector untuk memanggil fungsi pick image
            child: GestureDetector(
              onTap: _pickImageFromGallery,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: secondaryBlue,
                  border: Border.all(color: secondaryBlue, width: 3),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.photo_camera_outlined,
                  color: Colors.white,
                  size: 25,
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
                color: primaryBlue.withOpacity(0.3),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _showConfirmationDialog,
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
