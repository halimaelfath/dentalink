import 'package:flutter/material.dart';
import 'package:dentalink/features/auth/screens/login_screen.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'package:dentalink/features/doctor/home_screen.dart';
import 'package:dentalink/features/patient/features/home/presentation/pages/home_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DentaLink',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() async {
    await Future.delayed(Duration(seconds: 1)); // simulasi loading

    final user = AuthService().getCurrentUser();
    if (user != null) {
      if (user.role == 'doctor') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DoctorHomeScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PatientHomeScreen()));
      }
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}