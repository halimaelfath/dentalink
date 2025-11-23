import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/api_constants.dart'; 
import 'features/patient/education/presentation/pages/education_layout.dart';
import 'features/patient/education/presentation/pages/edukasi_general.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dentalink - Dev Mode',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Color(0xFFF5F7FA),
      ),
      // Ganti home menjadi Widget khusus Auto Login
      home: DevAutoLogin(),    
    );
  }
}

/// Widget khusus untuk menangani Auto Login Patient ID 1
class DevAutoLogin extends StatefulWidget {
  @override
  _DevAutoLoginState createState() => _DevAutoLoginState();
}

class _DevAutoLoginState extends State<DevAutoLogin> {
  
  @override
  void initState() {
    super.initState();
    _performAutoLogin();
  }

  Future<void> _performAutoLogin() async {
    // Hardcode ID Patient = 1
    final url = Uri.parse('${ApiConstants.baseUrl}/dev/login-patient/1');
    
    print("DEV: Mencoba login otomatis sebagai Patient #1...");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          String token = data['data']['token'];
          
          // 1. SIMPAN TOKEN (Wajib agar fitur Bookmark bisa jalan)
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);

          print("DEV: Login Berhasil! Token tersimpan.");

          // 2. Pindah ke Halaman Utama (Layout)
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => EdukasiLayout(
                  // Default buka tab 'Semua' (index 0)
                  selectedIndex: 0, 
                  body: EdukasiGeneralPage(),
                ),
              ),
            );
          }
        } else {
          _showError("API Success false: ${data['message']}");
        }
      } else {
        _showError("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      _showError("Koneksi Gagal: $e");
    }
  }

  void _showError(String message) {
    print(message);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message), 
          backgroundColor: Colors.red,
          duration: Duration(seconds: 10),
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan Loading Screen saat proses login
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text("Login Otomatis (Dev Mode)...", style: TextStyle(color: Colors.grey)),
            Text("Patient ID: 1", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}