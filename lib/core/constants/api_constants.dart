class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // imageUrl
  static const String articleBaseUrl =
      '$baseUrl/images/articles/'; // ubah ip-nya sesuai yang kalian pakai

  // Authentication Endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String logoutEndpoint = '/logout';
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
}
