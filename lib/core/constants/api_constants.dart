class ApiConstants {
  // Base URL API
static const String baseUrl = "http://127.0.0.1:8000/api";



  // Authentication Endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String logoutEndpoint = '/logout';

// USER
static const String getUser = '/user';               // return user authenticated
static const String userProfile = '/user/profile';   // GET
static const String updateUserProfile = '/user/profile'; // PUT
static const String changePassword = '/user/change-password';

// PATIENT
static const String patientProfile = '/patient/profile';
static const String updatePatientProfile = '/patient/profile';
}
