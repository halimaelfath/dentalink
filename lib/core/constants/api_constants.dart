class ApiConstants {
  // Ganti BASE_URL sesuai dengan URL server Anda
  static const String BASE_URL = 'http://127.0.0.1:8000/api';
  static const String baseUrl = BASE_URL; // Untuk kompatibilitas dengan api_service.dart

  // Message endpoints
  static const String MESSAGES_CONTACTS = '${BASE_URL}/messages/contacts';
  static const String MESSAGES_DOCTORS = '${BASE_URL}/messages/doctors';
  static const String MESSAGES_SEARCH = '${BASE_URL}/messages/search';
  static const String MESSAGES_HISTORY = '${BASE_URL}/messages'; // + /{user_id}
  static const String MESSAGES_SEND = '${BASE_URL}/messages';
  static const String MESSAGES_READ = '${BASE_URL}/messages'; // + /{user_id}/read

  // Authentication endpoints
  static const String LOGIN = '${BASE_URL}/login';
  static const String REGISTER = '${BASE_URL}/register';
  static const String LOGOUT = '${BASE_URL}/logout';
  static const String USER = '${BASE_URL}/user';
  static const String loginEndpoint = '/login'; // Untuk kompatibilitas dengan api_service.dart
  static const String registerEndpoint = '/register'; // Untuk kompatibilitas dengan api_service.dart
  static const String logoutEndpoint = '/logout'; // Untuk kompatibilitas dengan api_service.dart

  // Users endpoints
  static const String USERS = '${BASE_URL}/users';
  static const String resepEndpoint = '/prescriptions';

  // Clinic endpoints
  static const String clinicEndpoint = '/clinic';
}