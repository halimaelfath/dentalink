import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('logo'); // Ganti dengan nama icon Anda
    
    final DarwinInitializationSettings initializationSettingsIOS =
        const DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse payload) async {
        // Handle notification tap
        debugPrint('Notification tapped: ${payload.payload}');
      },
    );
  }

  static Future<void> showChatNotification({
    required String senderName,
    required String messageContent,
    required String chatPartnerId,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'chat_channel', // Channel ID
      'Chat Messages', // Channel name
      channelDescription: 'Notifications for chat messages',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'New chat message',
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _notifications.show(
      0, // ID
      'New message from $senderName',
      messageContent,
      platformChannelSpecifics,
      payload: 'chat:$chatPartnerId',
    );
  }
}