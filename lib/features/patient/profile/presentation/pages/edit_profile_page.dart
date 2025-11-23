import 'package:flutter/material.dart';

// =========================================================================
// 🎨 KONSTANTA WARNA (COLOR PALETTE)
// =========================================================================

const Color primaryBlue = Color(0xFF1E88E5);
const Color secondaryBlue = Color(0xFF2158A1);
const Color inputBorderColor = Color(0xFFC0C0C0);

// Warna untuk field ReadOnly (Email & Tanggal Lahir)
const Color readOnlyFieldColor = Color(
  0xFFF5F5F5,
); // Abu-abu muda untuk latar belakang field readOnly default
const Color readOnlyTextColor = Color(
  0xFF9E9E9E,
); // Abu-abu untuk teks/ikon ReadOnly

const Color blackTextColor = Colors.black;

// Warna gradasi kustom untuk tombol Simpan
const Color gradientStartColor = Color(0xFF0066FF);
const Color gradientEndColor = Color(0xFF66BFFF);

// =========================================================================
// 📦 MODEL DATA
// =========================================================================

/// Model data yang akan dikirim kembali (callback) setelah profil diubah.
class ProfileData {
  final String namaLengkap;
  ProfileData({required this.namaLengkap});
}

// =========================================================================
// 📱 HALAMAN UTAMA (STATEFUL WIDGET)
// =========================================================================

/// Halaman untuk mengedit informasi profil pengguna.
class EditProfilePage extends StatefulWidget {
  final void Function(ProfileData newProfileData)? onProfileUpdated;

  const EditProfilePage({super.key, this.onProfileUpdated});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // --- STATE: CONTROLLER DAN NILAI AWAL ---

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

  @override
  void dispose() {
    _dateController.dispose();
    _namaController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // =========================================================================
  // ⚙️ LOGIC TAMBAHAN: DATE PICKER
  // =========================================================================

  /// Menampilkan Date Picker dan memperbarui controller tanggal.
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
        if (month != null) {
          initialDate = DateTime(year, month, day);
        } else {
          initialDate = DateTime.now();
        }
      } else {
        initialDate = DateTime.now();
      }
    } catch (e) {
      initialDate = DateTime.now();
    }

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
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
      setState(() {
        final List<String> monthNames = [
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
        _dateController.text =
            "${pickedDate.day} ${monthNames[pickedDate.month - 1]} ${pickedDate.year}";
      });
    }
  }

  // =========================================================================
  // ⚙️ LOGIC DAN HANDLER
  // =========================================================================

  void _saveProfile() {
    final String newName = _namaController.text;
    final ProfileData newProfileData = ProfileData(namaLengkap: newName);

    widget.onProfileUpdated?.call(newProfileData);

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
                    fontFamily: 'Instrument Sans',
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            192,
                            191,
                            191,
                          ),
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
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Instrument Sans',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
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
                          _saveProfile();
                        },
                        child: const Text(
                          "Iya, lanjutkan",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Instrument Sans',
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

  // =========================================================================
  // 🔨 HELPER WIDGETS (WIDGET PEMBANTU)
  // =========================================================================

  /// Widget untuk menampilkan Label (teks di atas input field).
  Widget _buildLabel({required String label}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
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

  /// Widget untuk Input Field (Text, Email, Phone, Date).
  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isReadOnly = false,
    VoidCallback? onTap,
    Color? customFieldColor,
  }) {
    // Tentukan warna latar belakang
    final Color defaultColor = isReadOnly ? readOnlyFieldColor : Colors.white;
    final Color fieldColor = customFieldColor ?? defaultColor;

    // Tentukan warna teks dan ikon (abu-abu jika readOnly, hitam jika tidak)
    final Color textColor = isReadOnly ? readOnlyTextColor : blackTextColor;
    final Color iconColor = isReadOnly ? readOnlyTextColor : blackTextColor;

    return Container(
      decoration: BoxDecoration(
        color: fieldColor,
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
        readOnly: isReadOnly,
        onTap: onTap,
        style: TextStyle(
          fontSize: 16,
          color: textColor, // Menggunakan textColor
          fontWeight: FontWeight.w600,
          fontFamily: 'Instrument Sans',
        ),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 15, right: 10),
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ), // Menggunakan iconColor
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  /// Widget untuk Dropdown Jenis Kelamin.
  Widget _buildDropdownField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15), // Sudut yang konsisten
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
            child: Icon(Icons.male_outlined, color: blackTextColor, size: 28),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 0),
          border: InputBorder.none,
          isDense: true,
        ),
        icon: const Padding(
          padding: EdgeInsets.only(right: 15.0),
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

  /// Widget untuk bagian Avatar dan Nama di tengah atas.
  Widget _buildProfileAvatar(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 60,
                backgroundImage: NetworkImage(
                  'https://tse2.mm.bing.net/th/id/OIP.i_aE9Z9w4fHYOzJnZPHc1gHaEQ?pid=Api&P=0&h=180',
                ),
                backgroundColor: Colors.grey,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Color(0xFF2158A1),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: Color(0xFF2158A1), width: 3),
                  ),
                  child: const Icon(
                    Icons.photo_camera_outlined,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget untuk Tombol Simpan dengan gradasi menggunakan DecoratedBox.
  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 60.0),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              // Shadow yang lebih halus
              BoxShadow(
                color: primaryBlue.withOpacity(0.3),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [gradientStartColor, gradientEndColor],
            ),
          ),
          child: ElevatedButton(
            onPressed: _showConfirmationDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.zero,
            ),
            child: const Text(
              'Simpan',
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
    );
  }

  // =========================================================================
  // 🖼️ STRUKTUR UI (BUILD METHOD)
  // =========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // Hapus `leading` yang ada
        // leading: Padding( ... ), // <-- BAGIAN INI DIHAPUS

        // Ganti `title` dengan widget yang bisa diklik dan mengandung ikon + teks
        title: InkWell(
          // Menggunakan InkWell agar seluruh area bisa diklik dengan efek ripple
          onTap: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(
            8,
          ), // Tambahkan sedikit border radius agar tidak kaku saat diklik
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 4.0,
            ), // Padding untuk area klik yang nyaman
            child: Row(
              mainAxisSize:
                  MainAxisSize.min, // Agar Row tidak mengambil seluruh lebar
              children: [
                const Icon(
                  Icons.arrow_back_ios_new, // Ikon panah ke kiri
                  color: Color(
                    0xFF2158A1,
                  ), // Menggunakan warna biru yang konsisten
                  size: 20, // Ukuran ikon yang pas
                ),
                const SizedBox(width: 13), // Sedikit jarak antara ikon dan teks
                Text(
                  "Edit Profile",
                  style: TextStyle(
                    color: Color(0xFF2158A1), // Warna teks biru
                    fontSize: 20,
                    fontWeight:
                        FontWeight.w600, // FontWeight yang lebih tebal (bold)
                    fontFamily: 'Poppins', // Tetap gunakan Poppins
                  ),
                ),
              ],
            ),
          ),
        ),
        centerTitle: false, // Penting agar teks mulai dari kiri
        automaticallyImplyLeading:
            false, // Pastikan Flutter tidak menambahkan tombol back default
      ),
      body: Column(
        children: [
          // --- BAGIAN FORM (SCROLLABLE) ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileAvatar(context),
                  const SizedBox(height: 45),

                  _buildLabel(label: 'Nama Lengkap'),
                  _buildInputField(
                    controller: _namaController,
                    icon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                    isReadOnly: false,
                  ),
                  const SizedBox(height: 15),

                  _buildLabel(label: 'Email'),
                  _buildInputField(
                    controller: _emailController,
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    isReadOnly: true, // Latar abu-abu, Teks/Ikon abu-abu
                  ),
                  const SizedBox(height: 15),

                  _buildLabel(label: 'Tanggal Lahir'),
                  _buildInputField(
                    controller: _dateController,
                    icon: Icons.calendar_today_outlined,
                    keyboardType: TextInputType.datetime,
                    isReadOnly: false,
                    onTap: () => _selectDate(context),
                    customFieldColor:
                        Colors.white, // Latar Putih, Teks/Ikon abu-abu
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
                    isReadOnly: false,
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),

          // --- TOMBOL SIMPAN (FIXED DI BAWAH) ---
          _buildSaveButton(),
        ],
      ),
    );
  }
}
