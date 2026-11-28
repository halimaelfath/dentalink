import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:dentalink/core/providers/user_provider.dart';
import 'package:dentalink/core/services/doctor_service.dart';

// ============================================================================
// MARK: - 🎨 KONSTANTA WARNA
// ============================================================================

const Color primaryBlue = Color(0xFF1E88E5);
const Color secondaryBlue = Color(0xFF2158A1);
const Color inputBorderColor = Color(0xFFC0C0C0);
const Color readOnlyFieldColor = Color(0xFFF5F5F5);
const Color readOnlyTextColor = Color(0xFF9E9E9E);
const Color blackTextColor = Colors.black;
const Color gradientStartColor = Color(0xFF0066FF);
const Color gradientEndColor = Color(0xFF66BFFF);

// ============================================================================
// MARK: - 📱 DOCTOR EDIT PROFILE
// ============================================================================

class DoctorEditProfilePage extends StatefulWidget {
  const DoctorEditProfilePage({super.key});

  @override
  State<DoctorEditProfilePage> createState() => _DoctorEditProfilePageState();
}

class _DoctorEditProfilePageState extends State<DoctorEditProfilePage> {
  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _degreeController;
  late TextEditingController _specController;
  late TextEditingController _bioController;

  File? _imageFile;
  File? _signatureFile;
  String? _gender;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Ambil data dari UserProvider (cache memory)
    final doctor = Provider.of<UserProvider>(context, listen: false).doctor;
    final user = doctor?.user;

    _nameController = TextEditingController(text: user?.fullName ?? "");
    _emailController = TextEditingController(text: user?.email ?? "");
    _phoneController = TextEditingController(text: user?.phone ?? "");
    _degreeController = TextEditingController(text: doctor?.degree ?? "");
    _specController = TextEditingController(text: doctor?.specialization ?? "");
    _bioController = TextEditingController(text: doctor?.bio ?? "");

    // Set gender UI
    if (doctor?.gender == 'L') {
      _gender = 'Laki - Laki';
    } else if (doctor?.gender == 'P') {
      _gender = 'Perempuan';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _degreeController.dispose();
    _specController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // ============================================================================
  // ⚙️ LOGIC GAMBAR & API
  // ============================================================================

  Future<void> _pickImage(bool isSignature) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        if (isSignature) {
          _signatureFile = File(picked.path);
        } else {
          _imageFile = File(picked.path);
        }
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);

    String? genderApi;
    if (_gender == 'Laki - Laki') genderApi = 'L';
    if (_gender == 'Perempuan') genderApi = 'P';

    try {
      final result = await DoctorService().updateDoctorProfile(
        fullName: _nameController.text,
        phone: _phoneController.text,
        degree: _degreeController.text,
        specialization: _specController.text,
        bio: _bioController.text,
        gender: genderApi,
        profileImage: _imageFile,
        signatureImage: _signatureFile,
        // Birthdate diabaikan
      );

      if (mounted) {
        setState(() => _isSaving = false);
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Profil berhasil diperbarui!"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? "Gagal update"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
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
                const Text(
                  "Konfirmasi Pengubahan Profile?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Instrument Sans",
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: secondaryBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: Colors.black12),
                          ),
                        ),
                        child: const Text("Batal"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _saveProfile();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: secondaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text("Simpan"),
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
    int maxLines = 1,
  }) {
    final Color fieldColor = isReadOnly ? readOnlyFieldColor : Colors.white;
    final Color contentColor = isReadOnly ? readOnlyTextColor : blackTextColor;

    return Container(
      decoration: BoxDecoration(
        color: fieldColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: inputBorderColor),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(13, 158, 158, 158),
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
        maxLines: maxLines,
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
            color: const Color.fromARGB(13, 158, 158, 158),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _gender,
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
        items: [
          'Laki - Laki',
          'Perempuan',
        ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (value) => setState(() => _gender = value),
      ),
    );
  }

  Widget _buildSignatureUpload() {
    return GestureDetector(
      onTap: () => _pickImage(true),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: inputBorderColor),
        ),
        child: _signatureFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(_signatureFile!, fit: BoxFit.contain),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.upload_file, color: secondaryBlue, size: 35),
                  SizedBox(height: 8),
                  Text(
                    "Upload Tanda Tangan",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    // Logic untuk display gambar (File > Network > Default)
    ImageProvider? imageProvider;
    final doctor = Provider.of<UserProvider>(context, listen: false).doctor;

    if (_imageFile != null) {
      imageProvider = FileImage(_imageFile!);
    } else if (doctor?.user?.profileImage != null) {
      imageProvider = NetworkImage(doctor!.user!.profileImage!);
    }

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: const Color.fromARGB(38, 30, 136, 229),
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? const Icon(Icons.person, size: 60, color: Colors.blueAccent)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _pickImage(false),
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

  // ============================================================================
  // MARK: - 🖼️ BUILD METHOD
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100.0),
        child: Padding(
          padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_back_ios,
                      color: secondaryBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Text(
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
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileAvatar(),
            const SizedBox(height: 45),

            _buildLabel(label: 'Nama Lengkap'),
            _buildInputField(
              controller: _nameController,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Email'),
            _buildInputField(
              controller: _emailController,
              icon: Icons.mail_outline,
              isReadOnly: true,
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
            const SizedBox(height: 15),

            // --- DATA KHUSUS DOKTER ---
            const Divider(height: 40),

            _buildLabel(label: 'Gelar Akademis'),
            _buildInputField(
              controller: _degreeController,
              icon: Icons.school_outlined,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Spesialisasi'),
            _buildInputField(
              controller: _specController,
              icon: Icons.medical_services_outlined,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Bio Singkat'),
            _buildInputField(
              controller: _bioController,
              icon: Icons.info_outline,
              maxLines: 3,
            ),
            const SizedBox(height: 15),

            _buildLabel(label: 'Tanda Tangan'),
            _buildSignatureUpload(),

            const SizedBox(height: 60),

            // --- SAVE BUTTON ---
            SafeArea(
              child: Padding(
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
                          color: const Color.fromARGB(76, 30, 136, 229),
                          spreadRadius: 1,
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _showConfirmationDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
