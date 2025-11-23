import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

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
                  Image.asset(
                    'assets/images/logo.png',
                    height: 40,
                  ),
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
                  )
                ],
              ),

              const SizedBox(height: 16),

              // IMAGE HEADER
              Center(
                child: Image.asset(
                  'assets/images/image_37.png',
                  height: 200,
                ),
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
              buildField("Nama Lengkap"),

              // EMAIL
              buildField("Email"),

              // PASSWORD
              buildField(
                "Password",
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
                obscure: _obscureConfirmPassword,
                toggle: () {
                  setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                },
              ),

              // TANGGAL LAHIR — SESUAI FIGMA
              Container(
                height: 52,
                margin: const EdgeInsets.only(bottom: 14),
                child: Stack(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Tanggal Lahir",
                        hintStyle: const TextStyle(
                          color: Color(0xFFA0A0A0),
                          fontFamily: "InstrumentSans",
                        ),
                        fillColor: const Color(0xFFF4F4F4),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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

                    // ICON KALENDER KOTAK BIRU — PERSIS FIGMA
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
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
                    onChanged: (value) {},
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
                      colors: [
                        Color(0xFF2158A1),
                        Color(0xFF4AA3FF),
                      ],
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
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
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
  Widget buildField(String label, {bool obscure = false, VoidCallback? toggle}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: TextField(
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(
            color: Color(0xFFA0A0A0),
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
