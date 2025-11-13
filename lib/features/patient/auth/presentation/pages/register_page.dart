import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool showPassword = false;
  bool showConfirmPassword = false;
  String? selectedGender;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 48,
        titleSpacing: -8,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Register',
          style: TextStyle(
            fontFamily: 'Istok Web',
            fontWeight: FontWeight.w400,
            fontSize: 18,
            color: Color(0xFF2158A1),
            height: 1.0,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Register ke DentaLink',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                        color: Color(0xFF2158A1),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Buat Akun anda Dibawah ini',
                      style: TextStyle(
                        fontFamily: 'Istok Web',
                        fontSize: 14,
                        color: Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTextField('Nama Lengkap'),
                    const SizedBox(height: 14),
                    _buildTextField('Email / Phone Number'),
                    const SizedBox(height: 14),
                    _buildPasswordField(
                      'Password',
                      showPassword,
                      () => setState(() => showPassword = !showPassword),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Password Minimal 8 Karakter',
                      style: TextStyle(
                        fontFamily: 'Istok Web',
                        fontSize: 12,
                        color: Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildPasswordField(
                      'Konfirmasi Password',
                      showConfirmPassword,
                      () => setState(
                          () => showConfirmPassword = !showConfirmPassword),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _buildDateField()),
                        const SizedBox(width: 10),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4DAFFF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.date_range,
                            color: Colors.white,
                            size: 34, // 🔹 diperbesar biar match figma
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Format DD/MM/YYYY',
                      style: TextStyle(
                        fontFamily: 'Istok Web',
                        fontSize: 12,
                        color: Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 25),
                    _buildGenderDropdown(),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      bottom: 20), // 🔹 jarak bawah sesuai Figma
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2158A1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () {
                        // Navigate to main page after successful registration
                        Navigator.pushNamed(context, '/main');
                      },
                      child: const Text(
                        'Register',
                        style: TextStyle(
                          fontFamily: 'Istok Web',
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(String hint) {
    return TextField(
      style: const TextStyle(
        fontFamily: 'Istok Web',
        fontSize: 14,
        color: Color(0xFF2158A1),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Istok Web',
          fontSize: 14,
          color: Color(0xFF84BCEA),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 2),
        ),
      ),
    );
  }

  Widget _buildPasswordField(String hint, bool visible, VoidCallback toggle) {
    return TextField(
      obscureText: !visible,
      style: const TextStyle(
        fontFamily: 'Istok Web',
        fontSize: 14,
        color: Color(0xFF2158A1),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Istok Web',
          fontSize: 14,
          color: Color(0xFF84BCEA),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        suffixIcon: IconButton(
          icon: Icon(
            visible ? Icons.visibility_off : Icons.visibility,
            color: const Color(0xFF4DAFFF),
            size: 22,
          ),
          onPressed: toggle,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 2),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return TextField(
      readOnly: true,
      style: const TextStyle(
        fontFamily: 'Istok Web',
        fontSize: 14,
        color: Color(0xFF2158A1),
      ),
      decoration: InputDecoration(
        hintText: 'Tanggal Lahir',
        hintStyle: const TextStyle(
          fontFamily: 'Istok Web',
          fontSize: 14,
          color: Color(0xFF84BCEA),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 2),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: selectedGender,
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        hintText: 'Gender',
        hintStyle: const TextStyle(
          fontFamily: 'Istok Web',
          fontSize: 14,
          color: Color(0xFF84BCEA),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4DAFFF), width: 2),
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down,
          color: Color(0xFF4DAFFF), size: 26),
      style: const TextStyle(
        fontFamily: 'Istok Web',
        fontSize: 14,
        color: Color(0xFF84BCEA),
      ),
      items: const [
        DropdownMenuItem(
          value: 'Laki-laki',
          child: Text(
            'Laki-laki',
            style: TextStyle(
              fontFamily: 'Istok Web',
              fontSize: 14,
              color: Color(0xFF84BCEA),
            ),
          ),
        ),
        DropdownMenuItem(
          value: 'Perempuan',
          child: Text(
            'Perempuan',
            style: TextStyle(
              fontFamily: 'Istok Web',
              fontSize: 14,
              color: Color(0xFF84BCEA),
            ),
          ),
        ),
      ],
      onChanged: (value) => setState(() => selectedGender = value),
    );
  }
}
