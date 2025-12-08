import 'package:flutter/material.dart';
import 'package:dentalink/core/services/api_service.dart';
import 'package:dentalink/core/services/auth_service.dart';

class NotificationController extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  List<dynamic> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<dynamic> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Getter untuk jumlah notifikasi yang belum dibaca (opsional, tergantung response API)
  int get unreadCount => _notifications.where((n) => n['read_at'] == null).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = _authService.getAccessToken();
      if (token != null) {
        final response = await _apiService.getNotifications(token);
        
        // Sesuaikan dengan struktur response API Anda
        // Jika response['data'] adalah list notifikasi
        if (response['data'] != null && response['data'] is List) {
          _notifications = response['data'];
        } else if (response is List) {
           // Jika response langsung berupa list
          _notifications = response as List<dynamic>;
        } else {
          // Fallback atau struktur lain
          _notifications = [];
        }
      } else {
        _error = 'Sesi telah berakhir. Silakan login kembali.';
      }
    } catch (e) {
      _error = e.toString();
      if (_error!.contains('ApiException')) {
        _error = _error!.replaceAll('ApiException: ', '');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      final token = _authService.getAccessToken();
      if (token != null) {
        await _apiService.markNotificationAsRead(token, id);
        
        // Update lokal untuk UI yang lebih responsif
        final index = _notifications.indexWhere((n) => n['id'] == id);
        if (index != -1) {
          // Asumsi 'read_at' menandakan sudah dibaca
          _notifications[index]['read_at'] = DateTime.now().toIso8601String();
          notifyListeners();
        }
        
        // Atau reload semua data untuk memastikan sinkronisasi
        // await loadNotifications(); 
      }
    } catch (e) {
      print('Error marking as read: $e');
      // Opsional: set error state jika perlu
    }
  }
}
