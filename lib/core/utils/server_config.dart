import 'package:flutter_dotenv/flutter_dotenv.dart';

/// File konfigurasi untuk URL server
class ServerConfig {
  /// Konfigurasi untuk server API
  static String apiBaseUrl =
      dotenv.env['BASE_URL'] ?? 'http://127.0.0.1:8000/api';

  /// Konfigurasi untuk server WebSocket
  static String websocketUrl =
      dotenv.env['WEBSOCKET_URL'] ?? 'http://127.0.0.1:5000';

  /// Konfigurasi untuk server WebSocket (production)
  // static const String websocketUrl = 'https://socket.bangisd.my.id';

  /// Token key untuk authentikasi
  static const String tokenKey = 'auth_token';
}
