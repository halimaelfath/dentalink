import 'package:dentalink/core/services/api_service.dart';
import 'package:dentalink/screens/login_screen.dart';
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class UpdatePasswordPage extends StatefulWidget {
  final String? token;
  final String? email;

  const UpdatePasswordPage({super.key, this.token, this.email});

  @override
  State<UpdatePasswordPage> createState() => _UpdatePasswordPageState();
}

class _UpdatePasswordPageState extends State<UpdatePasswordPage> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset("assets/images/logo.png", height: 35),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Graha Dental App",
                        style: TextStyle(
                          fontFamily: 'instrumentSans',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF2158A1),
                        ),
                      ),
                      Text(
                        "DentaLink",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2158A1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 25),

              /// 🔹 HEADER IMAGE
              Image.asset(
                "assets/images/gigi1.png",
                width: double.infinity,
                fit: BoxFit.cover,
              ),

              const SizedBox(height: 25),

              const Text(
                "Buat Ulang Password",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff2158A1),
                ),
              ),

              const Text(
                "Buat ulang password anda",
                style: TextStyle(
                  fontFamily: 'instrumentSans',
                  fontSize: 15,
                  color: Color(0xff515978),
                ),
              ),

              const SizedBox(height: 30),

              /// 🔹 PASSWORD FIELD
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),

                decoration: BoxDecoration(
                  color: const Color(0xffF2F2F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  style: GoogleFonts.instrumentSans(),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 15,
                    ),
                    border: InputBorder.none,
                    hintText: "Password",
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          hidePassword = !hidePassword;
                        });
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const Text(
                "Password Minimal 8 Karakter",
                style: TextStyle(
                  fontFamily: 'InstrumentSans',
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 10),

              /// 🔹 CONFIRM PASSWORD FIELD
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xffF2F2F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: confirmPasswordController,
                  obscureText: hideConfirmPassword,
                  style: GoogleFonts.instrumentSans(),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 15,
                    ),
                    border: InputBorder.none,
                    hintText: "Konfirmasi Password",
                    suffixIcon: IconButton(
                      icon: Icon(
                        hideConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          hideConfirmPassword = !hideConfirmPassword;
                        });
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              const Spacer(), // Push button to bottom
              /// 🔹 GRADIENT BUTTON (sama seperti halaman Reset Password)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final pass = passwordController.text.trim();
                          final confirm = confirmPasswordController.text.trim();

                          if (pass.isEmpty || confirm.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Password tidak boleh kosong"),
                              ),
                            );
                            return;
                          }

                          if (pass.length < 8) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Password minimal 8 karakter"),
                              ),
                            );
                            return;
                          }

                          if (pass != confirm) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Password tidak sama"),
                              ),
                            );
                            return;
                          }

                          //? Token Password
                          final token = widget.token;
                          final email = widget.email;

                          if (token == null || email == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Link Reset Telah Kadaluarsa"),
                              ),
                            );
                            return;
                          }

                          setState(() => isLoading = true);

                          try {
                            final result = await ApiService().resetPassword(
                              email: email,
                              token: token,
                              password: pass,
                              passwordConfirmation: confirm,
                            );

                            if (!mounted) return;

                            setState(() => isLoading = false);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['message'] ??
                                      "Password berhasil di ubah!",
                                ),
                              ),
                            );

                            //? Navigasi Login
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            setState(() => isLoading = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2F57DA), Color(0xFF64B6FF)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              "Reset Password",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
