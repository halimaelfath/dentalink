import 'dart:async';
import 'package:flutter/foundation.dart';

class NotificationTrackerService extends ChangeNotifier {
  static final NotificationTrackerService _instance = NotificationTrackerService._internal();
  factory NotificationTrackerService() => _instance;
  NotificationTrackerService._internal();

  // Map to track unread messages per user
  final Map<int, int> _unreadCounts = {};
  
  // Track if the consultation tab has unread messages
  bool _hasUnreadConsultations = false;

  // Getter for consultation unread status
  bool get hasUnreadConsultations => _hasUnreadConsultations;

  // Getter for unread counts
  Map<int, int> get unreadCounts => Map.unmodifiable(_unreadCounts);

  // Get unread count for a specific user
  int getUnreadCount(int userId) {
    return _unreadCounts[userId] ?? 0;
  }

  // Add unread message for a user
  void addUnreadMessage(int userId) {
    _unreadCounts[userId] = (_unreadCounts[userId] ?? 0) + 1;
    _updateConsultationUnreadStatus();
    notifyListeners();
  }

  // Mark messages as read for a user
  void markAsRead(int userId) {
    _unreadCounts[userId] = 0;
    _updateConsultationUnreadStatus();
    notifyListeners();
  }

  // Mark all messages as read
  void markAllAsRead() {
    _unreadCounts.clear();
    _hasUnreadConsultations = false;
    notifyListeners();
  }

  // Set specific unread count for a user
  void setUnreadCount(int userId, int count) {
    _unreadCounts[userId] = count;
    _updateConsultationUnreadStatus();
    notifyListeners();
  }

  // Update the overall consultation unread status
  void _updateConsultationUnreadStatus() {
    _hasUnreadConsultations = _unreadCounts.values.any((count) => count > 0);
  }

  // Reset all unread counts
  void reset() {
    _unreadCounts.clear();
    _hasUnreadConsultations = false;
    notifyListeners();
  }
}