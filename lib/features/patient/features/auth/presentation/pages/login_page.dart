import 'package:flutter/material.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 48,
        titleSpacing: -5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Login',
          style: TextStyle(
            color: Color(0xFF2158A1), // 🔹 warna tetap 2158A1
            fontFamily: 'Istok Web',
            fontWeight: FontWeight.w400,
            fontSize: 18,
            height: 1.0,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Login ke DentaLink',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                  color: Color(0xFF2158A1), // 🔹 diubah jadi 2158A1
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Silahkan login dengan Akun yang anda Miliki',
                style: TextStyle(
                  fontFamily: 'Istok Web',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF6B6B6B),
                ),
              ),
              const SizedBox(height: 35),
              TextField(
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF84BCEA),
                  fontFamily: 'Istok Web',
                ),
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  hintText: 'Email / Phone Number',
                  hintStyle: const TextStyle(
                    fontFamily: 'Istok Web',
                    fontSize: 14,
                    color: Color(0xFF84BCEA),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFF4DAFFF), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                obscureText: true,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF84BCEA),
                  fontFamily: 'Istok Web',
                ),
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  hintText: 'Password',
                  hintStyle: const TextStyle(
                    fontFamily: 'Istok Web',
                    fontSize: 14,
                    color: Color(0xFF84BCEA),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFF4DAFFF), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFF4DAFFF), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    // Navigate to password reset page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LupaPasswordPage()),
                    );
                  },
                  child: const Text(
                    'Lupa Password?',
                    style: TextStyle(
                      fontFamily: 'Istok Web',
                      fontSize: 13,
                      color: Color(0xFF2158A1),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to main page after successful login
                    Navigator.pushNamed(context, '/main');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2158A1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      fontFamily: 'Istok Web',
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Belum Punya Akun? ',
                      style: TextStyle(
                        fontFamily: 'Istok Web',
                        fontSize: 13,
                        color: Colors.black,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/register');
                      },
                      child: const Text(
                        'Register',
                        style: TextStyle(
                          fontFamily: 'Istok Web',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2158A1),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF2158A1),
                          decorationThickness: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
