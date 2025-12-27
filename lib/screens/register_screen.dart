import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dentalink/core/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? selectedGender;
  DateTime? selectedDate;
  bool _isLoading = false;
  final _authService = AuthService();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    // Validasi
    if (_fullNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama lengkap harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor telepon harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password minimal 8 karakter'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfirmasi password tidak sesuai'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gender harus dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal lahir harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Konversi gender ke format API: 'Laki-Laki' -> 'L', 'Perempuan' -> 'P'
    final genderCode = selectedGender == 'Laki-Laki' ? 'L' : 'P';

    // Format birth_date ke YYYY-MM-DD
    final birthDateString = DateFormat('yyyy-MM-dd').format(selectedDate!);

    final result = await _authService.register(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
      gender: genderCode,
      birthDate: birthDateString,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      // Tampilkan pesan sukses DULU
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Registrasi berhasil!'),
          backgroundColor: Colors.green,
        ),
      );

      // Register selalu untuk pasien, jadi selalu navigate ke /main
      Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Registrasi gagal'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2158A1),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // HEADER LOGO
              Row(
                children: [
                  Image.asset('assets/images/logo.png', height: 40),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Graha Dental App",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF515978),
                          fontFamily: "InstrumentSans",
                        ),
                      ),
                      Text(
                        "DentaLink",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Poppins",
                          color: Color(0xFF2158A1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // IMAGE HEADER
              Center(
                child: Image.asset('assets/images/image_37.png', height: 200),
              ),

              const SizedBox(height: 20),

              // TITLE
              const Text(
                "Register ke DentaLink",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Poppins",
                  color: Color(0xFF2158A1),
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                "Buat Akun anda Dibawah ini",
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: "InstrumentSans",
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF515978),
                ),
              ),

              const SizedBox(height: 20),

              // FULL NAME
              buildField("Nama Lengkap", controller: _fullNameController),

              // EMAIL
              buildField(
                "Email",
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              // PHONE
              buildField(
                "Nomor Telepon",
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),

              // PASSWORD
              buildField(
                "Password",
                controller: _passwordController,
                obscure: _obscurePassword,
                toggle: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),

              // PASSWORD MINIMAL
              const Padding(
                padding: EdgeInsets.only(bottom: 14, left: 4),
                child: Text(
                  "Password Minimal 8 Karakter",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF515978),
                    fontFamily: "InstrumentSans",
                  ),
                ),
              ),

              // CONFIRM PASSWORD
              buildField(
                "Konfirmasi Password",
                controller: _confirmPasswordController,
                obscure: _obscureConfirmPassword,
                toggle: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
              ),

              // TANGGAL LAHIR — SESUAI FIGMA
              Container(
                height: 52,
                margin: const EdgeInsets.only(bottom: 14),
                child: Stack(
                  children: [
                    TextField(
                      readOnly: true,
                      controller: TextEditingController(
                        text: selectedDate != null
                            ? DateFormat('dd/MM/yyyy').format(selectedDate!)
                            : 'Tanggal Lahir',
                      ),
                      style: TextStyle(
                        color: selectedDate != null
                            ? Colors.black
                            : const Color(0xFFA0A0A0),
                        fontFamily: "InstrumentSans",
                      ),
                      decoration: InputDecoration(
                        hintText: "Tanggal Lahir",
                        hintStyle: const TextStyle(
                          color: Color(0xFFA0A0A0),
                          fontFamily: "InstrumentSans",
                        ),
                        fillColor: const Color(0xFFF4F4F4),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2158A1),
                          ),
                        ),
                      ),
                      onTap: _selectDate,
                    ),

                    // ICON KALENDER KOTAK BIRU — PERSIS FIGMA
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: _selectDate,
                        child: Container(
                          width: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2158A1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // GENDER — ICON DROPDOWN #4DAFFF
              Container(
                height: 52,
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedGender,
                    isExpanded: true,
                    hint: const Text(
                      "Gender",
                      style: TextStyle(
                        color: Color(0xFFA0A0A0),
                        fontFamily: "InstrumentSans",
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "Laki-Laki",
                        child: Text("Laki-Laki"),
                      ),
                      DropdownMenuItem(
                        value: "Perempuan",
                        child: Text("Perempuan"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedGender = value;
                      });
                    },
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF4DAFFF), // sesuai figma
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // REGISTER BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2158A1), Color(0xFF4AA3FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        offset: Offset(0, 3),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            "Register",
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: "InstrumentSans",
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // LOGIN LINK
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Sudah Punya Akun? ",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "InstrumentSans",
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/login'),
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: "InstrumentSans",
                        color: Color(0xFF2158A1),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // INPUT FIELD REUSABLE
  Widget buildField(
    String label, {
    TextEditingController? controller,
    bool obscure = false,
    VoidCallback? toggle,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color(0xFFA0A0A0),
            fontFamily: "InstrumentSans",
          ),
          floatingLabelStyle: const TextStyle(
            color: Color(0xFF2158A1),
            fontWeight: FontWeight.w600,
            fontFamily: "InstrumentSans",
          ),
          fillColor: const Color(0xFFF4F4F4),
          filled: true,
          suffixIcon: toggle != null
              ? Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    icon: Icon(
                      obscure ? Icons.visibility_off : Icons.visibility,
                      size: 20, // lebih kecil sesuai figma
                      color: const Color(0xFF2158A1),
                    ),
                    onPressed: toggle,
                  ),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2158A1)),
          ),
        ),
      ),
    );
  }
}
