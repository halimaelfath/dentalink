import 'dart:async';

class User {
  final String role;
  final String name;
  final String email;

  User({required this.role, required this.name, required this.email});
}

class AuthService {
  // Simulasi penyimpanan lokal (bisa pakai SharedPreferences nanti)
  static User? _currentUser;

  // Data dummy untuk testing
  static const Map<String, Map<String, String>> _dummyUsers = {
    // Dokter
    'dokter@dentalink.com': {
      'password': 'dokter123',
      'role': 'doctor',
      'name': 'dr. Bagas Sumanto',
    },
    // Pasien
    'pasien@dentalink.com': {
      'password': 'pasien123',
      'role': 'patient',
      'name': 'Tendou Souji',
    },
  };

  // Login dengan validasi data dummy
  Future<bool> login(String email, String password) async {
    // Simulasi delay jaringan
    await Future.delayed(Duration(milliseconds: 500));

    // Validasi dengan data dummy
    if (_dummyUsers.containsKey(email.toLowerCase())) {
      final userData = _dummyUsers[email.toLowerCase()]!;
      if (userData['password'] == password) {
        _currentUser = User(
          role: userData['role']!,
          name: userData['name']!,
          email: email.toLowerCase(),
        );
        return true;
      }
    }
    return false;
  }

  // Ambil user saat ini
  User? getCurrentUser() {
    return _currentUser;
  }

  // Logout
  void logout() {
    _currentUser = null;
  }
}