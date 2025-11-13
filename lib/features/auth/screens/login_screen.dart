import 'package:flutter/material.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'package:dentalink/features/doctor/home_screen.dart';
import 'package:dentalink/features/patient/features/home/presentation/pages/home_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  void _loginAs(String role) async {
    final success = await _authService.login(
      _emailController.text,
      _passwordController.text,
      role: role,
    );
    if (success) {
      final user = _authService.getCurrentUser()!;
      if (user.role == 'doctor') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DoctorHomeScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PatientHomeScreen()));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login gagal')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _loginAs('doctor'),
              child: Text('Login sebagai Dokter'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _loginAs('patient'),
              child: Text('Login sebagai Pasien'),
            ),
          ],
        ),
      ),
    );
  }
}