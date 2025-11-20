import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna utama dan elemen UI dari gambar (Biru Dominan)
const Color primaryBlue = Color(0xFF1E88E5); // Biru Tombol Simpan/Judul
const Color secondaryBlue = Color(
  0xFF2158A1,
); // Warna yang mendekati biru gelap di teks/ikon
const Color inputBorderColor = Color(0xFFC0C0C0); // Border abu-abu/putih tipis
// Warna latar belakang untuk field yang tidak bisa diedit
const Color readOnlyFieldColor = Color(0xFFF5F5F5);
// Warna teks untuk field yang tidak bisa diedit
const Color readOnlyTextColor = Color(0xFF9E9E9E);

// Interface/Data yang akan dikirim setelah perubahan
class ProfileData {
  final String namaLengkap;
  // Anda bisa tambahkan field lain seperti:
  // final String email;
  // final String tanggalLahir;
  // final String jenisKelamin;
  // final String nomorTelepon;

  ProfileData({required this.namaLengkap});
}

// Tambahkan parameter 'onProfileUpdated'
class EditProfilePage extends StatefulWidget {
  // Callback yang akan dipanggil saat profil berhasil disimpan
  final void Function(ProfileData newProfileData)? onProfileUpdated;

  const EditProfilePage({super.key, this.onProfileUpdated});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // Data dummy yang akan diisi ke controller saat inisialisasi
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
  String? _selectedGender = 'Laki - Laki'; // Nilai awal

  @override
  void dispose() {
    _dateController.dispose();
    _namaController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // --- LOGIC SIMPAN DAN CALLBACK ---
  void _saveProfile() {
    // 1. Dapatkan data terbaru dari controller
    final String newName = _namaController.text;
    // ... data lain

    // 2. Buat objek data profil baru
    final ProfileData newProfileData = ProfileData(namaLengkap: newName);

    // 3. Panggil callback untuk memberitahu parent widget (screen lain)
    widget.onProfileUpdated?.call(newProfileData);

    // 4. Tampilkan Snackbar sukses
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profil berhasil diubah!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // --- LOGIC POP-UP KONFIRMASI ---
  void _showConfirmationDialog() {
    FocusScope.of(context).unfocus();
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Konfirmasi Pengubahan Profil?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    // Tombol "Tidak, kembali"
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Tidak, kembali",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Tombol "Iya, lanjutkan"
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _saveProfile(); // Panggil fungsi simpan yang baru
                        },
                        child: const Text(
                          "Iya, lanjutkan",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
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

  // --- WIDGET BUILDER ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // *** BAGIAN YANG DIMODIFIKASI: leading ganti dengan kustom back button ***
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: GestureDetector(
            onTap: () {
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 29,
                  height: 29,
                  decoration: BoxDecoration(
                    color: const Color(0xFF84BCEA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 5),
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 14.5,
                    ),
                  ),
                ),
                // Tidak perlu teks 'Kembali' di AppBar leading
                // karena AppBar sudah memiliki layout untuk leading.
                // Jika ingin teks, gunakan `Row` di `flexibleSpace` atau `title`.
              ],
            ),
          ),
        ),
        // *** AKHIR BAGIAN MODIFIKASI ***
        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: Colors.blueAccent,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- AVATAR DAN NAMA ---
                  _buildProfileAvatar(context),
                  const SizedBox(height: 30),

                  // --- INPUT FIELD: Nama Lengkap (Dapat Diedit) ---
                  _buildLabel(label: 'Nama Lengkap'),
                  _buildInputField(
                    controller: _namaController,
                    icon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                    isReadOnly: false, // Dapat diedit
                  ),
                  const SizedBox(height: 15),

                  // --- INPUT FIELD: Email (TIDAK DAPAT DIEDIT) ---
                  _buildLabel(label: 'Email'),
                  _buildInputField(
                    controller: _emailController,
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    isReadOnly: true, // Tidak dapat diedit (Read-Only)
                  ),
                  const SizedBox(height: 15),

                  // --- INPUT FIELD: Tanggal Lahir (Dapat Diedit) ---
                  _buildLabel(label: 'Tanggal Lahir'),
                  _buildInputField(
                    controller: _dateController,
                    icon: Icons.calendar_today_outlined,
                    keyboardType: TextInputType.datetime,
                    isReadOnly:
                        false, // Dapat diedit (Walaupun biasanya dihubungkan dengan DatePicker)
                  ),
                  const SizedBox(height: 15),

                  // --- INPUT FIELD: Jenis Kelamin (Dropdown) ---
                  _buildLabel(label: 'Jenis Kelamin'),
                  _buildDropdownField(),
                  const SizedBox(height: 15),

                  // --- INPUT FIELD: Nomor Telepon (Dapat Diedit) ---
                  _buildLabel(label: 'Nomor Telepon'),
                  _buildInputField(
                    controller: _phoneController,
                    icon: Icons.call_outlined,
                    keyboardType: TextInputType.phone,
                    isReadOnly: false, // Dapat diedit
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // --- TOMBOL SIMPAN ---
          Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              right: 20.0,
              bottom: 20.0,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _showConfirmationDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                  shadowColor: Colors.blue.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Simpan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Instrument Sans',
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER WIDGETS ---

  // Widget untuk Label di atas Input Field
  Widget _buildLabel({required String label}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.black,
          fontFamily: 'Instrument Sans',
        ),
      ),
    );
  }

  // Widget untuk Input Field (Text/Email/Phone)
  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isReadOnly = false, // Parameter baru
    VoidCallback? onTap,
  }) {
    // Menyesuaikan warna dan dekorasi berdasarkan status readOnly
    final Color fieldColor = isReadOnly ? readOnlyFieldColor : Colors.white;
    final Color textColor = isReadOnly ? readOnlyTextColor : Colors.black;
    final Color iconColor = isReadOnly ? readOnlyTextColor : Colors.black;

    return Container(
      decoration: BoxDecoration(
        color: fieldColor, // Warna latar belakang field
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: inputBorderColor, width: 1),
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
        readOnly: isReadOnly, // Terapkan read-only
        onTap: onTap,
        style: TextStyle(
          fontSize: 16,
          color: textColor, // Warna teks field
          fontWeight: FontWeight.w600,
          fontFamily: 'Instrument Sans',
        ),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 15, right: 10),
            child: Icon(icon, color: iconColor, size: 28), // Warna ikon field
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  // Widget untuk Dropdown Jenis Kelamin
  Widget _buildDropdownField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: inputBorderColor, width: 1),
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
            child: Icon(Icons.male_outlined, color: Colors.black, size: 28),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 0),
          border: InputBorder.none,
          isDense: true,
        ),
        icon: const Padding(
          padding: EdgeInsets.only(right: 15.0),
          child: Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 28),
        ),
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black,
          fontWeight: FontWeight.w600,
          fontFamily: 'Instrument Sans',
        ),
        items: <String>['Laki - Laki', 'Perempuan']
            .map(
              (String value) =>
                  DropdownMenuItem<String>(value: value, child: Text(value)),
            )
            .toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedGender = newValue;
          });
        },
      ),
    );
  }

  // Widget untuk bagian Avatar dan Nama
  Widget _buildProfileAvatar(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(
                  'https://picsum.photos/seed/a042581f/200',
                ),
                backgroundColor: Colors.grey,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.photo_camera_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- CONTOH PENGGUNAAN (Simulasi di Parent Screen) ---
// Diasumsikan ini adalah bagian dari ProfileScreen.dart atau IdentityScreen.dart

/*
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _currentUserName = "Tendou Souji";

  void _handleProfileUpdate(ProfileData newProfileData) {
    setState(() {
      _currentUserName = newProfileData.namaLengkap;
      // Lakukan pembaruan UI di sini (Misal: Text widget di ProfileScreen)
    });
    print("Profil di ProfileScreen/IdentityScreen telah diupdate menjadi: ${newProfileData.namaLengkap}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Nama Saya: $_currentUserName', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigasi ke EditProfilePage dan pasang callback
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfilePage(
                      onProfileUpdated: _handleProfileUpdate,
                    ),
                  ),
                );
              },
              child: const Text('Edit Profil'),
            ),
          ],
        ),
      ),
    );
  }
}
*/
