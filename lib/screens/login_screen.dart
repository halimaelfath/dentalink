import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                /// LOGO
                Row(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 32,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Graha Dental App",
                          style: TextStyle(
                            color: Color(0xFF515978),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          "DentaLink",
                          style: TextStyle(
                            color: Color(0xFF2158A1),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Center(
                  child: Image.asset(
                    'assets/images/image_37.png',
                    height: 180,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  "Login ke DentaLink",
                  style: TextStyle(
                    color: Color(0xFF2158A1),
                    fontSize: 24,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  "Silahkan login dengan Akun yang anda Miliki",
                  style: TextStyle(
                    color: Color(0xFF515978),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 25),

                /// EMAIL FIELD
                TextField(
                  decoration: InputDecoration(
                    labelText: "Email",
                    labelStyle: const TextStyle(color: Color(0xFFA0A0A0)),
                    hintText: "Email",
                    hintStyle: const TextStyle(color: Color(0xFFA0A0A0)),
                    filled: true,
                    fillColor: const Color(0xFFF0F0F0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// PASSWORD FIELD
                TextField(
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: "Password",
                    labelStyle: const TextStyle(color: Color(0xFFA0A0A0)),
                    hintText: "Password",
                    hintStyle: const TextStyle(color: Color(0xFFA0A0A0)),
                    filled: true,
                    fillColor: const Color(0xFFF0F0F0),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Symbols.visibility
                            : Symbols.visibility_off,
                        color: const Color(0xFF2158A1),
                        fill: 1,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {},
                    child: const Text(
                      "Lupa Password?",
                      style: TextStyle(
                        color: Color(0xFF2158A1),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                /// LOGIN BUTTON
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2158A1),
                        Color(0xFF4AA3FF),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        offset: Offset(0, 4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pushReplacementNamed(
                            context, '/patient_home');
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            "Login",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontFamily: 'InstrumentSans',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Belum Punya Akun?",
                      style: TextStyle(
                        color: Colors.black,
                        fontFamily: 'InstrumentSans',
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/register');
                      },
                      child: const Text(
                        " Register",
                        style: TextStyle(
                          color: Color(0xFF2158A1),
                          fontFamily: 'InstrumentSans',
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
