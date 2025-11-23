import 'package:dentalink/features/patient/booking/presentation/pages/booking_schedule.dart';
import 'package:flutter/material.dart';

// Import screens
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

// Patient feature screens (needed for named routes used in home_screen)
import 'package:dentalink/features/patient/diagnosis/presentation/pages/diagnosis_screen.dart';
import 'package:dentalink/features/patient/consultation/presentation/pages/consultation_screen.dart';
import 'package:dentalink/features/patient/articles/presentation/pages/artikel_screen.dart';
import 'package:dentalink/features/patient/points/presentation/pages/denta_point_screen.dart';

// Import home pasien (class = PatientHomeScreen)
import 'package:dentalink/features/patient/layouts/navbar.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DentaLink',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'InstrumentSans',
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        // core routes
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // patient/home routes used by the UI
        '/patient_home': (context) => const MainPage(),
        '/diagnosis': (context) => const DiagnosisScreen(),
        '/booking-klinik': (context) => const JadwalBookingScreen(),
        '/consultation': (context) => const ConsultationScreen(),
        '/artikel': (context) => const ArtikelDentaLinkScreen(),
        '/denta-points': (context) => const DentaPointPage(),
      },
    );
  }
}
