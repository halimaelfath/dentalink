class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000/api';


  // forgot password
  static const String forgotPasswordEndpoint = '/forgot-password';
  static const String resetPasswordEndpoint = '/reset-password';

  // imageUrl
  static const String articleBaseUrl = '$baseUrl/images/articles/';// ubah ip-nya sesuai yang kalian pakai

  // Auth endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String logoutEndpoint = '/logout';
  
  // Artikel endpoints
  static const String articlesEndpoint = '/articles';
  static const String articleDetailEndpoint = '/articles';
  
  // Video endpoints
  static const String videosEndpoint = '/videos';
  
  // Timeout untuk request (dalam detik)
  static const int requestTimeout = 30;
}
 
