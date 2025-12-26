// ignore_for_file: constant_identifier_names
class ApiConstants {
  static const String BASE_URL = 'http://127.0.0.1:8000/api';

  /// Kompatibilitas dengan kode lama yang memakai `baseUrl`
  static const String baseUrl = BASE_URL;

  // imageUrl
  static const String articleBaseUrl =
      '$baseUrl/images/articles/'; // ubah ip-nya sesuai yang kalian pakai

  // ===== Auth (lama, path only - dipakai ApiService) =====
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String logoutEndpoint = '/logout';

  // Forgot password endpoints
  static const String forgotPasswordEndpoint = '/forgot-password';
  static const String resetPasswordEndpoint = '/reset-password';

  // Clinic endpoints
  static const String clinicsEndpoint = '/clinics';

  // Doctor schedule endpoints
  static const String doctorSchedulesBaseEndpoint = '/doctor-schedules';
  static const String doctorSchedulesByClinicEndpoint =
      '/doctor-schedules/clinic';
  static const String doctorSchedulesByDateEndpoint =
      '/doctor-schedules/by-date';

  // Service endpoints
  static const String servicesEndpoint = '/services';

  // Booking endpoints
  static const String bookingsEndpoint = '/bookings';
  static const String myBookingsEndpoint = '/bookings/my';
  static String bookingDetailEndpoint(int id) => '/bookings/$id';
  static String cancelBookingEndpoint(int id) => '/bookings/$id/cancel';
  static String submitRatingEndpoint(int id) => '/bookings/$id/rating';

  // Resep endpoints
  static const String resepEndpoint = '/prescriptions';

  // Artikel endpoints
  static const String articlesEndpoint = '/articles';
  static const String articleDetailEndpoint = '/articles';

  // Video endpoints
  static const String videosEndpoint = '/videos';

  // Timeout untuk request (dalam detik)
  static const int requestTimeout = 30;

  // ===== Chat / Message endpoints (full URL style) =====
  static const String MESSAGES_CONTACTS = '$BASE_URL/messages/contacts';
  static const String MESSAGES_DOCTORS = '$BASE_URL/messages/doctors';
  static const String MESSAGES_SEARCH = '$BASE_URL/messages/search';
  static const String MESSAGES_HISTORY = '$BASE_URL/messages'; // + /{user_id}
  static const String MESSAGES_SEND = '$BASE_URL/messages';
  static const String MESSAGES_READ = '$BASE_URL/messages'; // + /{user_id}/read

  // Authentication endpoints (full URL style, jika diperlukan)
  static const String LOGIN = '$BASE_URL/login';
  static const String REGISTER = '$BASE_URL/register';
  static const String LOGOUT = '$BASE_URL/logout';
  static const String USER = '$BASE_URL/user';

  // Users endpoints
  static const String USERS = '$BASE_URL/users';

  // Voucher endpoints
  static const String vouchersEndpoint = '/vouchers';
  static const String patientvouchersEndpoint = '/patient/vouchers';
  static const String patientpointsEndpoint = '/patient/points';

  // USER
  static const String getUser = '/user'; // return user authenticated
  static const String userProfile = '/user/profile'; // GET
  static const String updateUserProfile = '/user/profile'; // PUT
  static const String changePassword = '/user/change-password';

  // PATIENT
  static const String patientProfile = '/patient/profile';
  static const String updatePatientProfile = '/patient/profile';

  // Notification endpoints
  static const String notificationsEndpoint = '/notifications';

  // Doctor booking endpoints
  static const String doctorBookingEndpoint = '/doctor/bookings';
  static const String doctorBookingTodayEndpoint = '/doctor/bookings/today';
  static String doctorBookingDetailEndpoint(int id) => '/doctor/bookings/$id';

  // Clinic endpoints
  static const String clinicEndpoint = '/clinic';
}
