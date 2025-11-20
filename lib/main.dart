import 'package:flutter/material.dart';

// Import screens
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

// Import home pasien (class = PatientHomeScreen)
import 'package:dentalink/features/patient/home/presentation/pages/home_screen.dart';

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
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // Route home pasien (class name benar)
        '/patient_home': (context) => const PatientHomeScreen(),
      },
    );
  }
}
