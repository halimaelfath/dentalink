import 'package:flutter/material.dart';
import 'package:dentalink/core/services/api_service.dart';
import 'package:dentalink/core/services/auth_service.dart';

class NotificationController extends ChangeNotifier {
  List<dynamic> notifications = [];
  bool isLoading = false;
  String? error;

  // Menghitung jumlah notifikasi yang belum dibaca (is_read == 0)
  int get unreadCount => notifications.where((n) => n['is_read'] == 0 || n['is_read'] == false).length;

  // Load Notifikasi dari API
  Future<void> loadNotifications() async {
    isLoading = true;
    error = null;
    notifyListeners(); // Update UI jadi loading

    try {
      final token = AuthService().getAccessToken();
      if (token == null) {
        throw Exception("Token tidak ditemukan. Silakan login ulang.");
      }

      // Panggil ApiService yang sudah diperbaiki sebelumnya
      notifications = await ApiService().getNotifications(token);
    } catch (e) {
      error = e.toString();
      notifications = [];
    } finally {
      isLoading = false;
      notifyListeners(); // Update UI data masuk
    }
  }

  // Tandai sudah dibaca
  Future<void> markAsRead(int notificationId) async {
    try {
      final token = AuthService().getAccessToken();
      if (token == null) return;

      // Optimistic Update: Update UI duluan biar cepat
      final index = notifications.indexWhere((n) => n['notification_id'] == notificationId);
      if (index != -1) {
        notifications[index]['is_read'] = 1;
        notifyListeners();
      }

      // Panggil API background
      await ApiService().markNotificationAsRead(token, notificationId);
    } catch (e) {
      debugPrint("Gagal update status read: $e");
      // Jika gagal, load ulang data asli
      loadNotifications();
    }
  }
}
