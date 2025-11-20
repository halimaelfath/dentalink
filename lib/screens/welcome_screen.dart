import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              // LOGO + TEXT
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
                        ),
                      ),
                      Text(
                        "Dentalink",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2158A1),
                        ),
                      ),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 32),

              Center(
                child: Image.asset(
                  'assets/images/image_37.png',
                  height: 260,
                ),
              ),

              const SizedBox(height: 40),

              // JUDUL — POPPINS BOLD
              const Center(
                child: Text(
                  "Dentalink",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: Color(0xFF2158A1),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // DESKRIPSI — INSTRUMENT SANS MEDIUM
              const Center(
                child: Text(
                  "Dentalink melayani konsultasi, booking, artikel, dan "
                  "video edukasi dalam satu aplikasi",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF515978),
                    fontFamily: 'InstrumentSans',
                    fontWeight: FontWeight.w500, // Medium
                  ),
                ),
              ),

              const Spacer(),

              // BUTTON LOGIN (GRADIENT + SHADOW + INSTRUMENT SANS)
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
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'InstrumentSans',
                        fontWeight: FontWeight.normal, // Regular
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // BUTTON REGISTER (ABU2 + SHADOW TIMBUL + INSTRUMENT SANS)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F4),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        offset: const Offset(0, 4),
                        blurRadius: 8, // efek timbul
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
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
                        fontFamily: 'InstrumentSans',
                        fontWeight: FontWeight.normal, // Regular
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
