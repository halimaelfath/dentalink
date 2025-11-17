class ApiConstants {
  // TODO: Ganti dengan base URL Laravel backend Anda
  // Contoh: 'http://localhost:8000/api' untuk development
  // atau 'https://your-domain.com/api' untuk production
  static const String baseUrl = 'http://localhost:8000/api';

  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
}
