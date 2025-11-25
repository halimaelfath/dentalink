class ApiConstants {
  static const String baseUrl = 'http://192.168.1.81:8000/api'; //? Ganti dengan IP lokal Anda

  // Auth endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String logoutEndpoint = '/logout';
  static const String forgotPasswordEndpoint = '/forgot-password';
  static const String resetPasswordEndpoint = '/reset-password';
}
