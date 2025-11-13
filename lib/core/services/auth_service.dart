import 'dart:async';

class User {
  final String role;
  final String name;

  User({required this.role, required this.name});
}

class AuthService {
  // Simulasi penyimpanan lokal (bisa pakai SharedPreferences nanti)
  static User? _currentUser;

  // Login dummy — hanya untuk testing
  Future<bool> login(String email, String password, {required String role}) async {
    // Simulasi delay jaringan
    await Future.delayed(Duration(milliseconds: 500));

    // Validasi dummy: email dan password apa saja boleh
    if (email.isNotEmpty && password.isNotEmpty) {
      _currentUser = User(role: role, name: email.split('@').first);
      return true;
    }
    return false;
  }

  // Ambil user saat ini (dummy)
  User? getCurrentUser() {
    return _currentUser;
  }

  // Logout dummy
  void logout() {
    _currentUser = null;
  }
}