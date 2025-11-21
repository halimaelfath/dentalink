import 'package:dentalink/core/services/api_service.dart';
import 'package:flutter/material.dart';

class LupaPasswordPage extends StatefulWidget {
  const LupaPasswordPage({super.key});
  
  @override
  State<LupaPasswordPage> createState() => _LupaPasswordPageState();
}

class _LupaPasswordPageState extends State<LupaPasswordPage> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBackButton(context),
              const SizedBox(height: 1),
              _buildHeader(context),
              const SizedBox(height: 70),
              _buildEmailForm(context),
              const Spacer(),
              _buildResetButton(context),
            ],
          ),
        ),
      ),
    );
  }

  // Widget untuk tombol kembali
  Widget _buildBackButton(BuildContext context) {
    final Color darkBlueColor = Theme.of(context).primaryColorDark;
    return TextButton(
      onPressed: () => Navigator.of(context).pop(),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.shade100.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: darkBlueColor,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "Login",
            style: TextStyle(
              color: darkBlueColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk judul halaman
  Widget _buildHeader(BuildContext context) {
    final Color darkBlueColor = Theme.of(context).primaryColorDark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Lupa Password",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
            color: darkBlueColor,
          ),
        ),
        const SizedBox(height: 8), // Jarak antara judul dan teks kecil
        Text(
          "Masukkan Email anda untuk menerima Link reset password",
          style: TextStyle(
            fontSize: 14,
            color: darkBlueColor.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  // Widget untuk form input email
  Widget _buildEmailForm(BuildContext context) {
    final Color darkBlueColor = Theme.of(context).primaryColorDark;
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: "Email",
        hintText: "contoh@email.com",
        labelStyle: TextStyle(color: darkBlueColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(color: darkBlueColor, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(color: darkBlueColor, width: 2.0),
        ),
      ),
    );
  }

  // Widget untuk tombol reset password
  Widget _buildResetButton(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 50.0), // Posisi dinaikkan
      child: ElevatedButton(
        onPressed: () async {
          //? Ambil email
          final email = _emailController.text.trim();

          if (email.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Email Tidak Boleh Kosong")),
            );
          }

          //? Validasi
          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
          if (!emailRegex.hasMatch(email)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Format Email Tidak Valid")),
            );
            return;
          }

          //? Pemanggilan API
          try {
            final result = await ApiService().forgotPassword(email);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  result['message'] ??
                      "Link reset password telah dikirim ke email Anda",
                ),
              ),
            );

            //! Navigasi Debugging
            Navigator.of(
              context,
            ).pushReplacementNamed('/reset-password', arguments: email);
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          elevation: 5,
          shadowColor: primaryColor.withValues(alpha: 0.8),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(
            vertical: 20.0,
          ), // Ukuran diperbesar
        ),
        child: const Text(
          "Reset Password",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
