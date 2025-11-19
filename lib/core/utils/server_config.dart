/// File konfigurasi untuk URL server
class ServerConfig {
  /// Konfigurasi untuk server API
  static const String apiBaseUrl = 'http://127.0.0.1:8000/api';

  /// Konfigurasi untuk server WebSocket
  static const String websocketUrl = 'http://127.0.0.1:6001';

  /// Konfigurasi untuk server WebSocket (production)
  // static const String websocketUrl = 'https://socket.bangisd.my.id';

  /// Token key untuk authentikasi
  static const String tokenKey = 'auth_token';
}